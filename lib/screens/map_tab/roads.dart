part of '../map_tab.dart';

/// Public roads: the road under a long-press, or one found by its number,
/// highlighted on the map while its details are open.
extension _Roads on MapTabState {
  /// The road nearest [point]. The search radius follows the zoom, about
  /// 24 screen pixels.
  Future<void> _showRoadAt(LatLng point) async {
    final camera = _mapController.camera;
    final metresPerPixel =
        156543.03 *
        math.cos(point.latitude * math.pi / 180) /
        math.pow(2, camera.zoom);
    final tolerance = (metresPerPixel * 24).clamp(8.0, 150.0);
    await _lookUpRoad(() async {
      final section = await RoadService.instance.at(
        point,
        toleranceM: tolerance,
      );
      if (section == null) return null;
      final number = section.number;
      // The whole road, not only the section under the finger. Forest
      // roads come whole already, and their numbers aren't public ones.
      final road = number == null || section.isForest
          ? null
          : await RoadService.instance.byNumber(number);
      return road ?? Road([section]);
    }, notFound: L10n.current.roadNoneHere);
  }

  /// Road [number] from the search, framed on the map.
  Future<void> _showRoadNumber(String number) => _lookUpRoad(
    () => RoadService.instance.byNumber(number),
    notFound: L10n.current.roadNotFound(number),
    fit: true,
  );

  Future<void> _lookUpRoad(
    Future<Road?> Function() find, {
    required String notFound,
    bool fit = false,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(L10n.current.roadSearching)));
    Road? road;
    try {
      road = await find();
    } catch (e) {
      debugPrint('Road lookup failed: $e');
      if (!mounted) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(L10n.current.roadLookupFailed)));
      return;
    }
    if (!mounted) return;
    messenger.clearSnackBars();
    if (road == null) {
      messenger.showSnackBar(SnackBar(content: Text(notFound)));
      return;
    }
    final lines = road.lines.where((l) => l.length >= 2).toList();
    _setState(() => _highlightedRoad = lines);
    if (fit && lines.isNotEmpty) {
      _mapController.fitCamera(
        CameraFit.coordinates(
          coordinates: [for (final l in lines) ...l],
          padding: const EdgeInsets.fromLTRB(48, 96, 48, 320),
          maxZoom: 17,
        ),
      );
    }
    await RoadDetailsSheet.show(context, road);
    // A newer lookup may own the highlight by now.
    if (mounted && identical(_highlightedRoad, lines)) {
      _setState(() => _highlightedRoad = const []);
    }
  }
}
