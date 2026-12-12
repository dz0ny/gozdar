import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';

import '../l10n/l10n.dart';
import '../models/map_layer.dart';

/// Floating action buttons for map controls (zoom, GPS, layers)
class MapControls extends StatelessWidget {
  /// Width from the right edge of the map that the button column occupies,
  /// including the floating-action-button slot margin. Overlays at the top
  /// of the map must stay left of this.
  static const double reservedRightInset = 80;

  final MapController mapController;
  final MapLayer currentBaseLayer;
  final int locationsCount;
  final VoidCallback onLayerSelectorPressed;

  final VoidCallback onGpsPressed;

  final VoidCallback? onLocationsPressed;
  final VoidCallback onSearchPressed;

  /// Hide the bottom-anchored controls (GPS + saved locations) so they don't
  /// overlap the measurement panel docked at the bottom of the map.
  final bool hideBottomControls;

  const MapControls({
    super.key,
    required this.mapController,
    required this.currentBaseLayer,
    required this.locationsCount,
    required this.onLayerSelectorPressed,
    required this.onGpsPressed,
    required this.onSearchPressed,
    this.onLocationsPressed,
    this.hideBottomControls = false,
  });

  void _zoomBy(double delta) {
    final camera = mapController.camera;
    mapController.move(camera.center, camera.zoom + delta);
  }

  @override
  Widget build(BuildContext context) {
    final hasLocations = onLocationsPressed != null;
    return Stack(
      children: [
        // Top right: layers and search (zoom is pinch-only)
        Positioned(
          top: 80,
          right: 4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'map_layers',
                mini: true,
                onPressed: onLayerSelectorPressed,
                tooltip: context.l10n.mapwSelectLayer,
                child: const Icon(Icons.layers),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                heroTag: 'map_search',
                mini: true,
                onPressed: onSearchPressed,
                tooltip: context.l10n.mapwSearchParcelByKo,
                child: const Icon(Icons.search),
              ),
              // Debug builds only: the simulator can't pinch from the
              // keyboard, so zoom with buttons there.
              if (kDebugMode) ...[
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'map_debug_zoom_in',
                  onPressed: () => _zoomBy(1),
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'map_debug_zoom_out',
                  onPressed: () => _zoomBy(-1),
                  child: const Icon(Icons.remove),
                ),
              ],
            ],
          ),
        ),
        // Bottom right: GPS (hidden while measuring to avoid overlap)
        if (!hideBottomControls)
          Positioned(
            bottom: 8,
            right: 4,
            child: FloatingActionButton(
              heroTag: 'map_gps',
              onPressed: onGpsPressed,
              tooltip: context.l10n.mapwCenterOnGps,
              child: const Icon(Icons.my_location),
            ),
          ),
        // Bottom left: saved locations, always there: adding a point starts here
        if (!hideBottomControls && hasLocations)
          Positioned(
            bottom: 8,
            left: 4,
            child: FloatingActionButton(
              heroTag: 'map_locations',
              onPressed: onLocationsPressed,
              tooltip: context.l10n.mapwSavedLocations,
              child: Badge(
                isLabelVisible: locationsCount > 0,
                label: Text('$locationsCount'),
                backgroundColor: Theme.of(context).colorScheme.tertiary,
                textColor: Theme.of(context).colorScheme.onTertiary,
                child: const Icon(Icons.location_on),
              ),
            ),
          ),
      ],
    );
  }
}
