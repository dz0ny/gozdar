part of '../map_tab.dart';

/// Adding one saved point with the crosshair, like sečnja marking.
extension _PointPlacing on MapTabState {
  int get _nextPointNumber =>
      ref
          .read(mapNotifierProvider.notifier)
          .locations
          .where((l) => !l.isSecnja)
          .length +
      1;

  void _startPointPlacing() => _setState(() => _pointPlacing = true);

  void _cancelPointPlacing() => _setState(() => _pointPlacing = false);

  /// Saves the point under the crosshair and leaves the mode.
  Future<void> _savePointAtCrosshair(String name) async {
    final at = _mapController.camera.center;
    _setState(() => _pointPlacing = false);
    await _addLocation(name, at.latitude, at.longitude);
  }

  Widget _buildPointPlacingPanel() {
    return Positioned.fill(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: PointPlacingPanel(
          defaultName: L10n.current.pointDefaultName(_nextPointNumber),
          onSave: (name) => unawaited(_savePointAtCrosshair(name)),
          onLocate: _centerOnGpsLocation,
          onCancel: _cancelPointPlacing,
        ),
      ),
    );
  }
}
