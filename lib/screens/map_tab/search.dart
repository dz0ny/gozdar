part of '../map_tab.dart';

/// Parcel and address search results.
extension _Search on MapTabState {
  /// A house number from the search: show the parcel under it, from the
  /// offline cadastre when a region is loaded, else from the ZGS service.
  /// Without a parcel the map only moves to the house.
  Future<void> _handleAddressFound(AddressHit hit) async {
    _setState(() => _searchedPoint = null);
    await _showParcelUnder(
      hit.point,
      onNoParcel: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.current.parcelSearchAddressNoParcel(hit.title)),
        ),
      ),
    );
  }

  /// Coordinates from the search: a pin on the exact point, plus the parcel
  /// under it where there is one.
  Future<void> _handlePointFound(LatLng point) async {
    _setState(() => _searchedPoint = point);
    await _showParcelUnder(point);
  }

  Future<void> _showParcelUnder(
    LatLng point, {
    VoidCallback? onNoParcel,
  }) async {
    final lookup = ++_addressLookup;
    _camera.moveTo(point, 18, reduced: Motion.reduced(context));
    var parcel = ParcelLookupService.instance.parcelAt(point);
    if (parcel == null) {
      // The offline cadastre has no parcel here. The network can be slow.
      _setState(() => _addressQuery = lookup);
      try {
        parcel = await CadastralService().queryParcelAtLocation(point);
      } finally {
        // A newer lookup has its own pill, or none.
        if (mounted && _addressQuery == lookup) {
          _setState(() => _addressQuery = null);
        }
      }
    } else if (_addressQuery != null) {
      // An older lookup still waits. Its answer is dropped below.
      _setState(() => _addressQuery = null);
    }
    // A newer address search owns the map now.
    if (!mounted || lookup != _addressLookup) return;
    if (parcel == null || parcel.polygon.isEmpty) {
      onNoParcel?.call();
      return;
    }
    await _handleParcelFound(
      WfsParcel(
        localId: parcel.id,
        label: parcel.parcelNumber,
        nationalCadastralReference:
            '${parcel.cadastralMunicipality} ${parcel.parcelNumber}',
        area: parcel.area,
        polygon: parcel.polygon,
        referencePoint: point,
      ),
    );
  }

  /// A parcel from the search opens the same sheet as a long press inside
  /// it. The blue outline marks it while the sheet is open, for parcels the
  /// offline cadastre does not have (those get the long press's own one).
  Future<void> _handleParcelFound(WfsParcel parcel) async {
    final searchedPoint = _searchedPoint;
    if (parcel.polygon.isNotEmpty) {
      _camera.fitBounds(
        LatLngBounds.fromPoints(parcel.polygon),
        padding: const EdgeInsets.all(50),
        maxZoom: 17,
        reduced: Motion.reduced(context),
      );
    }

    final inside = interiorPoint(parcel.polygon, hint: parcel.referencePoint);
    if (inside == null) return;
    final outline = ParcelLookupService.instance.parcelAt(inside) == null;
    if (outline) _setState(() => _searchedParcel = parcel);
    try {
      await _showLongPressMenu(inside);
    } finally {
      // A newer search may already have replaced this parcel.
      if (outline && mounted && identical(_searchedParcel, parcel)) {
        _setState(() => _searchedParcel = null);
      }
      if (searchedPoint != null &&
          mounted &&
          identical(_searchedPoint, searchedPoint)) {
        _setState(() => _searchedPoint = null);
      }
    }
  }

  /// The row for My parcels, named like the Forest tab names imports.
  Future<Parcel> _parcelFromWfs(WfsParcel wfsParcel) async {
    final koInt = int.tryParse(wfsParcel.koNumber);
    // Croatian holders are only fetched live, so keep them with the parcel.
    final hrOwner = HrOwnerService.isCroatianKo(koInt)
        ? await HrOwnerService.instance.lookup(koInt!, wfsParcel.parcelNumber)
        : null;
    return Parcel(
      name: await KoLocator.defaultParcelName(
        koInt,
        wfsParcel.parcelNumber,
        fallbackKo: wfsParcel.koNumber,
      ),
      polygon: wfsParcel.polygon,
      cadastralMunicipality: koInt,
      parcelNumber: wfsParcel.parcelNumber,
      owner: hrOwner?.displayOwners,
      createdAt: DateTime.now(),
    );
  }

  /// Quick add from the search sheet: save without moving the map or
  /// closing the sheet. False when the parcel was already saved.
  Future<bool> _quickAddParcel(WfsParcel wfsParcel) async {
    final db = DatabaseService();
    final existing = await db.findParcelByKoAndNumber(
      int.tryParse(wfsParcel.koNumber),
      wfsParcel.parcelNumber,
    );
    if (existing != null) return false;
    await db.insertParcel(await _parcelFromWfs(wfsParcel));
    return true;
  }
}
