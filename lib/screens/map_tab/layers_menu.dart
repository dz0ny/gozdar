part of '../map_tab.dart';

/// Layers and the long-press menu.
extension _LayersMenu on MapTabState {
  /// Switch base layer while preserving current position
  void _switchBaseLayer(MapLayer newLayer) {
    ref.read(mapNotifierProvider.notifier).setBaseLayer(newLayer);
    // Base maps are not drawn below zoom 7 (as before).
    _zoomInFor(newLayer, atLeast: 7);
    unawaited(_syncOrthoPartner());
  }

  /// The map shows Croatia, so modes and the selector use Croatian layers.
  bool get _croatianUi =>
      _isCroatiaAt(_mapController.camera.center) ??
      context.l10n.localeName == 'hr';

  /// Whether [point] is in Croatia (false: Slovenia or elsewhere); null
  /// until the region boundaries are loaded.
  bool? _isCroatiaAt(LatLng point) {
    final regions = RegionLocator.instance;
    if (!regions.isLoaded) return null;
    final region = regions.regionForPoint(point);
    if (region != null) return !region.isSlovenian;
    return MapLayer.isCroatianPoint(point, inSlovenia: false);
  }

  /// When the view crosses the border, swaps a base map that draws nothing
  /// in the new country for that country's one. Only on the crossing, so a
  /// base picked by hand afterwards stays.
  Future<void> _syncBaseToCountry(LatLng center) async {
    await RegionLocator.instance.ensureLoaded();
    if (!mounted) return;
    final croatia = _isCroatiaAt(center);
    if (croatia == null || croatia == _viewInCroatia) return;
    _viewInCroatia = croatia;
    final notifier = ref.read(mapNotifierProvider.notifier);
    final other = MapLayer.counterpartIn(
      notifier.currentBaseLayer,
      croatia: croatia,
    );
    if (other != null) notifier.setBaseLayer(other);
  }

  /// Draws the other country's orthophoto only while that country is in
  /// view, so the map does not load two base maps on top of each other.
  Future<void> _syncOrthoPartner() async {
    await RegionLocator.instance.ensureLoaded();
    if (!mounted || !_mapReady) return;
    final inView = orthoPartnerInView(
      ref.read(mapNotifierProvider.notifier).currentBaseLayer,
      _mapController.camera.visibleBounds,
      RegionLocator.instance,
    );
    if (inView == _orthoPartnerInView) return;
    _setState(() => _orthoPartnerInView = inView);
  }

  /// Shows [mode] and returns the layers it shows now.
  ModeLayers _switchMode(MapMode mode) {
    final notifier = ref.read(mapNotifierProvider.notifier);
    notifier.switchMode(mode, croatian: _croatianUi);
    return _afterModeChange();
  }

  /// Puts the current mode back to its default layers.
  ModeLayers _resetMode() {
    ref.read(mapNotifierProvider.notifier).resetMode(croatian: _croatianUi);
    return _afterModeChange();
  }

  ModeLayers _afterModeChange() {
    final notifier = ref.read(mapNotifierProvider.notifier);
    _zoomInFor(notifier.currentBaseLayer, atLeast: 7);
    unawaited(_syncOrthoPartner());
    // The cadastre may have turned on or off without a map event.
    _invalidateOfflineQueryCache();
    _refreshOfflineParcels();
    return (
      base: notifier.currentBaseLayer.type,
      overlays: {...notifier.activeOverlays},
    );
  }

  /// Zooms in to the first zoom at which [layer] draws, so picking a layer
  /// that has no tiles at the current zoom does not leave the map empty.
  void _zoomInFor(MapLayer layer, {double atLeast = 0}) {
    final camera = _mapController.camera;
    final target = math.max(layer.firstTileZoom, atLeast);
    if (camera.zoom >= target) return;
    _camera.moveTo(camera.center, target, reduced: Motion.reduced(context));
  }

  /// Show layer selection bottom sheet
  Future<void> _showLayerSelector() async {
    final mapProvider = ref.read(mapNotifierProvider.notifier);
    final vlakeSettings = ref.read(vlakeSettingsProvider);
    await RegionLocator.instance.ensureLoaded();
    if (!mounted) return;
    await MapLayerSelector.show(
      context: context,
      currentBaseLayer: mapProvider.currentBaseLayer,
      activeOverlays: mapProvider.activeOverlays,
      workerUrl: mapProvider.workerUrl,
      center: _mapController.camera.center,
      croatianView: _croatianUi,
      onBaseLayerChanged: (layer) {
        _switchBaseLayer(layer);
      },
      mode: mapProvider.mode,
      onModeChanged: _switchMode,
      onResetMode: _resetMode,
      onOverlayToggled: (type) {
        mapProvider.toggleOverlay(type);
        if (mapProvider.activeOverlays.contains(type)) {
          _zoomInFor(MapLayer.allLayers.firstWhere((l) => l.type == type));
        }
        // Toggling the kataster layer doesn't fire a map event — sync the
        // offline overlay so it appears/disappears immediately.
        if (type == MapLayerType.kataster ||
            type == MapLayerType.katasterNazivi) {
          _invalidateOfflineQueryCache();
          _refreshOfflineParcels();
        }
      },
      onImportFile: _importGeoFile,
      onDownloadTiles: showTileDownloadDialog,
      vlakeAvailable: vlakeSettings.enabled,
      vlakeVisible: vlakeSettings.visible,
      onVlakeToggled: (visible) {
        ref.read(vlakeSettingsProvider.notifier).setVisible(visible);
        // Populate/clear the cached polylines immediately (data may already be
        // loaded); otherwise nothing rebuilds them until the next pan.
        _refreshVlake();
      },
      auctionsVisible: AuctionService.instance.visible,
      onAuctionsToggled: (visible) async {
        await AuctionService.instance.setVisible(visible);
        // The tint follows through _onAuctionsChanged once the list loads.
        if (visible) unawaited(AuctionService.instance.ensureLoaded());
      },
      publicParcelsAvailable: ParcelLookupService.instance.isAvailable,
      onPublicParcelsChanged: () {
        // A category toggle changes which parcels are tinted. When the
        // on/off-any state flipped, _refreshOfflineParcels re-queries to
        // (re)build _publicParcelCategory; otherwise it short-circuits and the
        // recolour below rebuilds the cached tints from existing category data.
        _refreshOfflineParcels();
        _recolourOfflinePolygons();
      },
    );
  }

  /// Format a parcel area (m²) concisely — hectares once it's large enough.
  String _formatArea(double m2) => Fmt.area(m2);

  /// Show the long-press action menu as a modal bottom sheet for the given map
  /// location.
  Future<void> _showLongPressMenu(LatLng position) async {
    final mapProvider = ref.read(mapNotifierProvider.notifier);
    Parcel? parcelAtPosition;
    try {
      parcelAtPosition = mapProvider.parcels.firstWhere(
        (parcel) => parcel.containsPoint(position),
      );
    } catch (_) {
      parcelAtPosition = null;
    }

    // The offline kataster parcel under the press, for the per-parcel mejniki
    // toggle (boundary points come from its polygon).
    final offlineParcelAtPosition = ParcelLookupService.instance.parcelAt(
      position,
    );
    final mejnikiKey = offlineParcelAtPosition == null
        ? null
        : _parcelKey(
            offlineParcelAtPosition.cadastralMunicipality,
            offlineParcelAtPosition.parcelNumber,
          );

    // Highlight the long-pressed parcel pink while the sheet is open.
    _setState(() => _selectedParcel = offlineParcelAtPosition);

    // Concise info about the parcel under the press (from the offline DBs), shown
    // as a compact header in the sheet.
    String? parcelTitle;
    String? parcelSubtitle;
    String? parcelKo;
    OwnerInfo? parcelOwnerInfo;
    String? parcelOwner;
    String? parcelAddress;
    Future<OwnerInfo?>? parcelOwnerLookup;
    Future<ParcelValuation?>? parcelValuationLookup;
    (int, String)? parcelRef;
    PublicOwnerCategory? parcelPublicCategory;
    if (offlineParcelAtPosition != null) {
      final p = offlineParcelAtPosition;
      final ownerSvc = OwnerLookupService.instance;
      await KoLocator.instance.ensureLoaded();
      if (!mounted) return;
      final koName =
          ownerSvc.koName(p.cadastralMunicipality) ??
          KoLocator.instance.bySifko(p.cadastralMunicipality)?.name;
      final ownerInfo = ownerSvc.lookup(
        p.cadastralMunicipality,
        p.parcelNumber,
      );
      parcelOwner = ownerInfo == null ? null : ownerSummary(ownerInfo.owners);
      parcelAddress = ownerInfo?.address;
      // Croatian holders come from the DGU cadastre (cached on disk).
      if (ownerInfo == null &&
          HrOwnerService.isCroatianKo(p.cadastralMunicipality)) {
        parcelOwnerLookup = HrOwnerService.instance.lookup(
          p.cadastralMunicipality,
          p.parcelNumber,
          parcelId: p.id,
        );
      }
      // Slovenian value from the GURS register (cached on disk).
      if (SiValuationService.covers(p.cadastralMunicipality)) {
        parcelValuationLookup = SiValuationService.instance.lookup(
          p.cadastralMunicipality,
          p.parcelNumber,
        );
        parcelRef = (p.cadastralMunicipality, p.parcelNumber);
      }
      parcelPublicCategory = ownerSvc.publicCategory(
        p.cadastralMunicipality,
        p.parcelNumber,
      );
      parcelTitle = L10n.current.mapTabParcelShort(p.parcelNumber);
      parcelKo = _koLine(p.cadastralMunicipality, koName);
      parcelOwnerInfo = ownerInfo;
      parcelSubtitle = p.area > 0 ? _formatArea(p.area) : null;
    }

    final secnjaCount = parcelAtPosition == null || parcelAtPosition.id == 0
        ? 0
        : (await DatabaseService().getSecnjaByParcel(parcelAtPosition.id))
              .length;
    if (!mounted) return;

    await MapLongPressMenu.show(
      context,
      mapPosition: position,
      existingParcel: parcelAtPosition,
      parcelSecnjaCount: secnjaCount,
      onAddSecnja: () => _startSecnjaMarking(position),
      onImportParcel: () => _importParcelAt(position),
      onViewParcel: parcelAtPosition != null
          ? () => _navigateToParcelDetail(parcelAtPosition!)
          : null,
      parcelTitle: parcelTitle,
      parcelSubtitle: parcelSubtitle,
      parcelKo: parcelKo,
      parcelOwnerInfo: parcelOwnerInfo,
      parcelOwner: parcelOwner,
      parcelAddress: parcelAddress,
      parcelOwnerLookup: parcelOwnerLookup,
      parcelValuationLookup: parcelValuationLookup,
      parcelRef: parcelRef,
      parcelPublicCategory: parcelPublicCategory,
      // Public roads (GURS) and forest roads (ZGS), Slovenia only; offered
      // while one of the two road layers is shown.
      onRoad:
          _isCroatiaAt(position) == true ||
              !(mapProvider.activeOverlays.contains(MapLayerType.glavneCeste) ||
                  mapProvider.activeOverlays.contains(MapLayerType.gozdneCeste))
          ? null
          : () => unawaited(
              _showRoadAt(position).catchError((Object e, StackTrace s) {
                debugPrint('Road lookup failed: ${e.runtimeType}\n$s');
              }),
            ),
      onMeasureDistance: () =>
          _startMeasurement(_MeasurementTool.distance, backTo: position),
      onMeasureArea: () =>
          _startMeasurement(_MeasurementTool.area, backTo: position),
      onNavigate: () {
        // Navigate straight to the pressed point; name it after the parcel
        // under the press when there is one.
        final name =
            parcelAtPosition?.name ??
            (offlineParcelAtPosition != null
                ? L10n.current.mapTabParcelShort(
                    offlineParcelAtPosition.parcelNumber,
                  )
                : L10n.current.mapTabSelectedPoint);
        NavigateToSheet.show(
          context,
          destination: position,
          name: name,
          onInAppNavigation: () {
            setNavigationTarget(
              NavigationTarget(location: position, name: name),
              zoomIn: false,
            );
            showCompassForTarget();
          },
          onBack: () => _showLongPressMenu(position),
        );
      },
      // Show Mejniki whenever the offline kataster is loaded (a permanent
      // toolbar item like Info); it acts on the parcel under the press.
      mejnikiAvailable: ParcelLookupService.instance.isAvailable,
      showMejniki: mejnikiKey != null && _mejnikiKeys.contains(mejnikiKey),
      onToggleMejniki: (v) {
        if (mejnikiKey == null) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(content: Text(L10n.current.mapTabMejnikiHint)),
            );
          return;
        }
        _setState(() {
          if (v) {
            _mejnikiKeys.add(mejnikiKey);
          } else {
            _mejnikiKeys.remove(mejnikiKey);
          }
        });
      },
    );

    // Sheet dismissed — drop the pink highlight, but only if a newer long-press
    // hasn't already replaced the selection. (Opening a new sheet closes this
    // one, which completes the await above *after* the new sheet set its own
    // selection; without this guard we'd wipe the new highlight.)
    if (mounted && identical(_selectedParcel, offlineParcelAtPosition)) {
      _setState(() => _selectedParcel = null);
    }
  }
}
