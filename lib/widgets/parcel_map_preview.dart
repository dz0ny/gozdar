import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/map_layer.dart';
import '../services/drone_mosaic_service.dart';
import '../services/region_locator.dart';
import 'map_layer_renderer.dart';
import '../l10n/l10n.dart';

/// Non-interactive embedded map preview of a parcel, using the same base layer
/// and overlays currently enabled on the main map. The parcel polygon is drawn
/// on top and the camera is fit to its bounds. Tapping opens the full map.
class ParcelMapPreview extends StatelessWidget {
  /// Parcel outline (WGS84) to draw and fit the camera to.
  final List<LatLng> polygon;

  /// Base layer currently selected on the main map.
  final MapLayer baseLayer;

  /// Overlays currently active on the main map.
  final Set<MapLayerType> activeOverlays;

  /// Worker proxy URL for Slovenian (WMS-proxied) layers.
  final String? workerUrl;

  /// Outline color for the parcel polygon (e.g. forest-type color).
  final Color outlineColor;

  /// Width-to-height ratio of the preview. Defaults to 1.0 (square — full
  /// content width). Ignored when [fill] is true.
  final double aspectRatio;
  final VoidCallback? onTap;

  /// When true the map is pan/zoomable (drag + pinch + double-tap) instead of
  /// a static snapshot. Use for full-screen sheets where the user explores the
  /// parcel surroundings.
  final bool interactive;

  /// When true the map expands to fill its parent's constraints instead of
  /// being sized by [aspectRatio]. Use inside an Expanded/sized container.
  final bool fill;

  /// Optional drone mosaic. It draws above the base layer.
  final DroneMosaic? mosaic;

  const ParcelMapPreview({
    super.key,
    required this.polygon,
    required this.baseLayer,
    required this.activeOverlays,
    required this.workerUrl,
    required this.outlineColor,
    this.aspectRatio = 1.0,
    this.onTap,
    this.interactive = false,
    this.fill = false,
    this.mosaic,
  });

  @visibleForTesting
  static ResizeImage previewImage(FileImage image, Size size, double scale) =>
      ResizeImage(
        image,
        width: (size.width * scale).ceil(),
        height: (size.height * scale).ceil(),
        policy: ResizeImagePolicy.fit,
      );

  /// Build base + overlay tile layers, falling back to ESRI World Imagery if
  /// the current base layer can't resolve (e.g. a Slovenian layer with no
  /// worker URL configured) so the preview never crashes.
  List<TileLayer> _tileLayers(LatLngBounds bounds) {
    final resolvableBase = baseLayer.resolveUrlTemplate(workerUrl) != null
        ? baseLayer
        : MapLayer.esriWorldImagery;
    // Kataster comes from local data (the parcel outline is drawn on top), so
    // never fetch the WMS kataster proxy here — matching the main map.
    final renderer = MapLayerRenderer(
      baseLayer: resolvableBase,
      activeOverlays: activeOverlays,
      workerUrl: workerUrl,
      drawOrthoPartner:
          interactive ||
          orthoPartnerInView(resolvableBase, bounds, RegionLocator.instance),
      excludeOverlays: MapLayer.localOnly,
    );
    return renderer.getAllTileLayers();
  }

  @override
  Widget build(BuildContext context) {
    final bounds = LatLngBounds.fromPoints(polygon);

    final map = Stack(
      fit: StackFit.expand,
      children: [
        FlutterMap(
          options: MapOptions(
            crs: const Epsg3857(),
            initialCameraFit: CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.all(32),
              maxZoom: 18,
            ),
            minZoom: 7.0,
            maxZoom: MapLayer.appMaxZoom,
            // Static preview unless [interactive] — interaction otherwise
            // happens on the full map.
            interactionOptions: InteractionOptions(
              flags: interactive
                  ? (InteractiveFlag.drag |
                        InteractiveFlag.flingAnimation |
                        InteractiveFlag.pinchMove |
                        InteractiveFlag.pinchZoom |
                        InteractiveFlag.doubleTapZoom)
                  : InteractiveFlag.none,
            ),
          ),
          children: [
            ..._tileLayers(bounds),
            if (mosaic != null)
              LayoutBuilder(
                builder: (context, constraints) {
                  final image = FileImage(mosaic!.image);
                  final mosaicBounds = LatLngBounds(
                    mosaic!.southWest,
                    mosaic!.northEast,
                  );
                  return OverlayImageLayer(
                    overlayImages: [
                      OverlayImage(
                        bounds: mosaicBounds,
                        imageProvider: interactive
                            ? image
                            : previewImage(
                                image,
                                constraints.biggest,
                                MediaQuery.devicePixelRatioOf(context),
                              ),
                      ),
                    ],
                  );
                },
              ),
            PolygonLayer(
              polygons: [
                Polygon(
                  points: polygon,
                  color: outlineColor.withValues(alpha: 0.25),
                  borderColor: outlineColor,
                  borderStrokeWidth: 3,
                ),
              ],
            ),
          ],
        ),
        // Tap target to open the full map.
        if (onTap != null)
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(onTap: onTap),
            ),
          ),
        // "Open on map" affordance (only when tappable).
        if (onTap != null)
          Positioned(
            right: 8,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.open_in_full,
                      size: 14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.l10n.parcelMapPreviewLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: map,
    );

    if (fill) return clipped;
    return AspectRatio(aspectRatio: aspectRatio, child: clipped);
  }
}
