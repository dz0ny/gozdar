import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/map_layer.dart';

/// A real map tile of [layers] (bottom first) over one fixed spot, so a
/// layer can be picked by how it looks instead of by its name.
class LayerPreview extends StatelessWidget {
  final List<MapLayer> layers;
  final String? workerUrl;
  final double size;

  /// Where the preview shows; a spot west of Ljubljana when null.
  final LatLng? center;
  final BorderRadius borderRadius;

  /// Shown when no layer can be drawn (no worker, a layer without tiles).
  final IconData fallbackIcon;

  const LayerPreview({
    super.key,
    required this.layers,
    required this.workerUrl,
    this.size = 64,
    this.center,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.fallbackIcon = Icons.map_outlined,
  });

  /// Forest, parcels, roads and a stream west of Ljubljana: every
  /// Slovenian layer has something to show here.
  static const _defaultCenter = LatLng(46.0617, 14.4569);

  static const _headers = {'User-Agent': 'dev.dz0ny.gozdar'};

  /// The tile URL of [layer] at zoom [z] over the preview spot, or null
  /// when the layer has no XYZ tiles to show.
  static String? tileUrl(
    MapLayer layer,
    String? workerUrl,
    int z, {
    LatLng center = _defaultCenter,
  }) {
    // The map draws the cadastre from the local database; never fetch it.
    if (MapLayer.localOnly.contains(layer.type)) return null;
    final template = layer.resolveUrlTemplate(workerUrl);
    if (template == null) return null;
    final n = 1 << z;
    final x = ((center.longitude + 180) / 360 * n).floor();
    final lat = center.latitude * math.pi / 180;
    final y =
        ((1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2 * n)
            .floor();
    // Direct WMS layers (Croatian) ask by bounding box.
    if (template.contains('{bbox')) {
      return MapLayer.fillTileBbox(template, z, x, y);
    }
    if (!template.contains('{x}')) return null;
    return template
        .replaceAll('{z}', '$z')
        .replaceAll('{x}', '$x')
        .replaceAll('{y}', '$y')
        .replaceAll('{s}', 'a')
        .replaceAll('{r}', '');
  }

  /// One zoom for all [layers], so the tiles line up: the closest any of
  /// them starts at, but at least 15 where parcel lines are readable.
  static int zoomFor(List<MapLayer> layers) {
    var z = 15.0;
    for (final l in layers) {
      z = math.max(z, l.firstTileZoom);
    }
    return z.clamp(0, 17).toInt();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final z = zoomFor(layers);
    final tiles = [
      for (final l in layers)
        if (tileUrl(l, workerUrl, z, center: center ?? _defaultCenter)
            case final url?)
          (url: url, headers: {..._headers, ...l.httpHeaders}),
    ];
    final cacheSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.square(
        dimension: size,
        child: ColoredBox(
          color: colorScheme.surfaceContainer,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Icon(
                  fallbackIcon,
                  color: colorScheme.onSurfaceVariant,
                  size: size * 0.4,
                ),
              ),
              for (final tile in tiles)
                Image.network(
                  tile.url,
                  headers: tile.headers,
                  fit: BoxFit.cover,
                  cacheWidth: cacheSize,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
