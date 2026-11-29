part of '../map_tab.dart';

/// Sečnja marking.
extension _Secnja on MapTabState {
  /// Starts marking where the user stands, or at the map centre without GPS.
  Future<void> _startSecnjaAtGps() async {
    final here = await _gpsPosition();
    if (!mounted) return;
    await _startSecnjaMarking(
      here ?? _mapController.camera.center,
      minZoom: MapTabState.secnjaZoom,
    );
  }

  /// Enters the sečnja marking mode with the crosshair on [position].
  /// [minZoom] zooms in that far when the map is further out.
  Future<void> _startSecnjaMarking(LatLng position, {double? minZoom}) async {
    final zoom = _mapController.camera.zoom;
    _camera.moveTo(
      position,
      minZoom != null && zoom < minZoom ? minZoom : zoom,
      reduced: Motion.reduced(context),
    );
    final species = await SpeciesService().getSpecies();
    final remembered = await _secnjaPrefs.getSpecies();
    if (!mounted) return;
    _setState(() {
      _secnjaMarking = true;
      _secnjaSession.clear();
      _secnjaSpeciesList = species;
      _secnjaSpecies = species.contains(remembered) ? remembered : null;
    });
    await _refreshSecnjaHeader();
  }

  /// Updates the panel header for the parcel under the crosshair.
  Future<void> _refreshSecnjaHeader() async {
    if (!_secnjaMarking) return;
    final db = DatabaseService();
    final center = _mapController.camera.center;
    final parcelId = await db.parcelIdAt(center);
    final marks = parcelId == null
        ? const <MapLocation>[]
        : await db.getSecnjaByParcel(parcelId);
    final count = parcelId == null
        ? await db.countSecnjaWithoutParcel()
        : marks.length;
    final parcel = parcelId == null ? null : await db.getParcel(parcelId);
    if (!mounted || !_secnjaMarking) return;
    // Not a saved parcel: name the cadastral one under the crosshair (the
    // first mark imports it), so the header never reads "outside".
    final cadastral = parcel == null ? await _secnjaCadastralAt(center) : null;
    if (!mounted || !_secnjaMarking) return;
    if (_mapController.camera.center != center) return; // moved meanwhile
    final ko =
        parcel?.cadastralMunicipality ?? cadastral?.cadastralMunicipality;
    _setState(() {
      _secnjaCount = count;
      _secnjaParcelId = parcel?.id;
      _secnjaMarks = marks.reversed.toList();
      _secnjaTitle = parcel != null
          ? L10n.current.secnjaMarkingTitle(parcel.parcelNumber ?? parcel.name)
          : cadastral != null
          ? L10n.current.secnjaMarkingTitle(cadastral.parcelNumber)
          : L10n.current.secnjaOutsideParcel;
      _secnjaPlace = ko == null
          ? null
          : _koLine(
              ko,
              OwnerLookupService.instance.koName(ko) ??
                  KoLocator.instance.bySifko(ko)?.name,
            );
    });
  }

  /// Cadastral parcel at [point]: the offline kataster first, else online.
  Future<CadastralParcel?> _secnjaCadastralAt(LatLng point) async {
    try {
      await KoLocator.instance.ensureLoaded();
      return await ref
          .read(mapNotifierProvider.notifier)
          .queryParcelAtLocation(point);
    } catch (_) {
      return null; // No kataster and no network: the header says so.
    }
  }

  /// Marks the tree under the crosshair.
  Future<void> _markSecnjaAtCrosshair() async {
    Haptics.confirm();
    final MapLocation mark;
    try {
      mark = await markSecnjaAt(
        _mapController.camera.center,
        species: _secnjaSpecies,
        l10n: L10n.current,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.current.mapTabSecnjaMarkError(e))),
        );
      }
      return;
    }
    _secnjaSession.add(mark);
    if (!mounted) return;
    await _refreshSecnjaHeader();
    if (mark.parcelId == null) unawaited(_importSecnjaParcel(mark));
  }

  /// A mark outside every saved parcel imports the cadastral parcel under it,
  /// so the trees can be shared. Marking does not wait for it.
  Future<void> _importSecnjaParcel(MapLocation mark) async {
    if (_importingSecnjaParcel) return;
    _importingSecnjaParcel = true;
    final mapProvider = ref.read(mapNotifierProvider.notifier);
    try {
      CadastralParcel? imported;
      final parcelId = await importSecnjaParcelAt(
        LatLng(mark.latitude, mark.longitude),
        query: mapProvider.queryParcelAtLocation,
        import: (parcel) async {
          imported = parcel;
          return mapProvider.importCadastralParcel(parcel);
        },
      );
      final parcel = imported;
      if (parcelId == null || parcel == null || !mounted) return;
      _downloadTilesForParcel(parcel.polygon);
      // Končaj opens the parcel of these marks for Deli sekaču.
      for (final m in _secnjaSession) {
        m.parcelId ??= await DatabaseService().parcelIdAt(
          LatLng(m.latitude, m.longitude),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            L10n.current.mapTabParcelImported(
              parcel.cadastralMunicipality,
              parcel.parcelNumber,
            ),
          ),
        ),
      );
      await _refreshSecnjaHeader();
    } catch (_) {
      // The mark stays without a parcel. The owner can import it by hand.
    } finally {
      _importingSecnjaParcel = false;
    }
  }

  /// Removes the last mark of this session.
  Future<void> _undoSecnjaMark() async {
    if (_secnjaSession.isEmpty) return;
    final last = _secnjaSession.removeLast();
    await DatabaseService().deleteLocation(last.id);
    if (!mounted) return;
    await _refreshSecnjaHeader();
  }

  Future<void> _selectSecnjaSpecies(String? species) async {
    _setState(() => _secnjaSpecies = species);
    await _secnjaPrefs.setSpecies(species);
  }

  Future<void> _addSecnjaSpecies() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => const SpeciesManagementSheet(),
    );
    final species = await SpeciesService().getSpecies();
    if (!mounted) return;
    _setState(() {
      _secnjaSpeciesList = species;
      if (!species.contains(_secnjaSpecies)) _secnjaSpecies = null;
    });
  }

  /// Leaves the marking mode and offers to share the last marked parcel.
  Future<void> _finishSecnjaMarking() async {
    final marked = _secnjaSession.length;
    final parcelId = _secnjaSession.reversed
        .map((m) => m.parcelId)
        .firstWhere((id) => id != null, orElse: () => null);
    _setState(() {
      _secnjaMarking = false;
      _secnjaSession.clear();
    });
    if (marked == 0) return;
    final parcel = parcelId == null
        ? null
        : await DatabaseService().getParcel(parcelId);
    if (!mounted) return;
    if (parcel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.current.secnjaMarkedSnack(marked))),
      );
      return;
    }
    final choice = await SecnjaFinishSheet.show(
      context,
      marked: marked,
      parcelLabel: parcel.parcelNumber ?? parcel.name,
    );
    if (!mounted) return;
    switch (choice) {
      case SecnjaFinishChoice.share:
        await runSecnjaShare(context, parcel);
      case SecnjaFinishChoice.openParcel:
        await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (context) =>
                ParcelDetailScreen(parcel: parcel, showSecnja: true),
          ),
        );
      case null:
        break;
    }
  }

  /// Deli sekaču from the marking panel: leaves marking and sends the
  /// parcel under the crosshair to the logger.
  Future<void> _shareSecnjaNow() async {
    final parcelId = _secnjaParcelId;
    if (parcelId == null) return;
    final parcel = await DatabaseService().getParcel(parcelId);
    if (parcel == null || !mounted) return;
    _setState(() {
      _secnjaMarking = false;
      _secnjaSession.clear();
    });
    await runSecnjaShare(context, parcel);
  }

  /// Moves the crosshair onto a tree from the panel's list.
  void _showSecnjaMark(MapLocation mark) {
    _camera.moveTo(
      LatLng(mark.latitude, mark.longitude),
      _mapController.camera.zoom,
      reduced: Motion.reduced(context),
    );
  }

  /// Deletes a tree from the panel's list.
  Future<void> _deleteSecnjaMark(MapLocation mark) async {
    await DatabaseService().deleteLocation(mark.id);
    _secnjaSession.removeWhere((m) => m.id == mark.id);
    if (!mounted) return;
    await _refreshSecnjaHeader();
  }

  Widget _buildSecnjaPanel() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SecnjaMarkingPanel(
        title: _secnjaTitle,
        place: _secnjaPlace,
        count: _secnjaCount,
        species: _secnjaSpeciesList,
        selectedSpecies: _secnjaSpecies,
        onSpeciesSelected: _selectSecnjaSpecies,
        onAddSpecies: _addSecnjaSpecies,
        onUndo: _secnjaSession.isEmpty ? null : _undoSecnjaMark,
        onMark: _markSecnjaAtCrosshair,
        onLocate: _centerOnGpsLocation,
        onFinish: () => unawaited(_finishSecnjaMarking()),
        marks: _secnjaMarks,
        onShowMark: _showSecnjaMark,
        onDeleteMark: (m) => unawaited(_deleteSecnjaMark(m)),
        onShare: _secnjaParcelId != null && _secnjaCount > 0
            ? () => unawaited(_shareSecnjaNow())
            : null,
      ),
    );
  }
}
