import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';

import '../utils/text_fit.dart';

/// Solid borders and parcel numbers for the offline cadastre. Each extra
/// part is a separate polygon. Replace the list when the data changes.
///
/// Colours are drawn in the order they first appear in [polygons], so where
/// two parcels share a border the later colour covers the earlier one whole.
class ParcelOutlineLayer extends StatefulWidget {
  const ParcelOutlineLayer({super.key, required this.polygons});

  final List<Polygon> polygons;

  @override
  State<ParcelOutlineLayer> createState() => _ParcelOutlineLayerState();
}

class _ParcelOutlineLayerState extends State<ParcelOutlineLayer> {
  _Outlines? _outlines;

  @override
  void dispose() {
    _outlines?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final textScale = mapMarkerScale(context);
    var outlines = _outlines;
    if (outlines == null ||
        !identical(outlines.polygons, widget.polygons) ||
        outlines.crs != camera.crs ||
        outlines.textScale != textScale) {
      outlines?.dispose();
      outlines = _Outlines(widget.polygons, camera, textScale);
      _outlines = outlines;
    }
    return MobileLayerTransformer(
      child: CustomPaint(
        size: camera.size,
        painter: _OutlinePainter(
          outlines,
          camera,
          MediaQuery.devicePixelRatioOf(context),
        ),
      ),
    );
  }
}

class _Outlines {
  // At load zoom, a pan exposes only a narrow strip of extra geometry.
  static const _cell = 128.0;

  /// The simplification PolygonLayer uses by default, in physical pixels
  /// along each axis. Without it the GPU gets every tiny bend of a border.
  static const _tolerance = 0.3 * math.sqrt2;

  final List<Polygon> polygons;
  final Crs crs;
  final double zoom;

  /// Parcel numbers follow the system text size ([mapMarkerScale]).
  final double textScale;
  final List<_Chunk> chunks = [];

  _Outlines(this.polygons, MapCamera camera, this.textScale)
    : crs = camera.crs,
      zoom = camera.zoom {
    final scale = crs.scale(zoom);
    final batches = <(Offset, Color, double, StrokeCap, StrokeJoin), _Chunk>{};
    final colorOrder = <Color, int>{};
    for (final polygon in polygons) {
      if (polygon.points.length < 2 || polygon.borderStrokeWidth <= 0) continue;
      final box = polygon.boundingBox;
      final bounds = Rect.fromPoints(
        camera.projectAtZoom(box.northWest),
        camera.projectAtZoom(box.southEast),
      );
      // Subtract the cell origin before Path rounds coordinates to float32.
      final origin = Offset(
        (bounds.center.dx / _cell).floor() * _cell,
        (bounds.center.dy / _cell).floor() * _cell,
      );
      final key = (
        origin,
        polygon.borderColor,
        polygon.borderStrokeWidth,
        polygon.strokeCap,
        polygon.strokeJoin,
      );
      final chunk = batches[key] ??= _Chunk(
        origin,
        polygon,
        bounds,
        colorOrder.putIfAbsent(polygon.borderColor, () => colorOrder.length),
      );
      chunk.bounds = chunk.bounds.expandToInclude(bounds);
      final ring = <Offset>[];
      for (final point in polygon.points) {
        final (x, y) = crs.latLngToXY(point, scale);
        ring.add(Offset(x - origin.dx, y - origin.dy));
      }
      chunk.rings.add(ring);
      if (polygon.label != null) {
        chunk.labels.add(
          _Label(
            polygon,
            bounds,
            camera.projectAtZoom(polygon.labelPosition),
            textScale,
          ),
        );
      }
    }
    chunks.addAll(batches.values);
    chunks.sort((a, b) => a.order.compareTo(b.order));
  }

  /// Simplification tolerance at [cameraZoom], in pixels at [zoom]. It steps
  /// at whole zooms, so paths are reused while panning and pinching.
  double toleranceAt(double cameraZoom, double devicePixelRatio) =>
      _tolerance *
      devicePixelRatio *
      crs.scale(zoom) /
      crs.scale(cameraZoom.floorToDouble());

  void dispose() {
    for (final chunk in chunks) {
      chunk.dispose();
      for (final label in chunk.labels) {
        label.painter?.dispose();
      }
    }
    chunks.clear();
  }
}

class _Chunk {
  final Offset origin;
  final Paint paint;
  final double width;
  final rings = <List<Offset>>[];
  final _paths = <double, Path>{};
  final labels = <_Label>[];
  double minLabelScale = 0;
  Rect bounds;
  final int order;

  _Chunk(this.origin, Polygon polygon, this.bounds, this.order)
    : width = polygon.borderStrokeWidth,
      paint = Paint()
        ..style = PaintingStyle.stroke
        ..color = polygon.borderColor
        ..strokeCap = polygon.strokeCap
        ..strokeJoin = polygon.strokeJoin;

  /// The rings simplified to [tolerance], built when first on screen.
  Path pathAt(double tolerance) => _paths[tolerance] ??= _build(tolerance);

  Path _build(double tolerance) {
    final path = Path();
    for (final ring in rings) {
      final points = _simplify(ring, tolerance);
      // Like PolygonLayer: back to the start with a line, with end caps.
      if (points.last != points.first) points.add(points.first);
      path.addPolygon(points, false);
    }
    return path;
  }

  void dispose() {
    for (final path in _paths.values) {
      path.reset();
    }
    _paths.clear();
  }
}

/// Douglas-Peucker, as in flutter_map (which does not export its own). Always
/// a new list.
List<Offset> _simplify(List<Offset> points, double tolerance) {
  if (points.length <= 4) return [...points];
  final out = [points.first];
  void step(int first, int last) {
    final start = points[first];
    final line = points[last] - start;
    var worst = tolerance * tolerance;
    var index = -1;
    for (var i = first + 1; i < last; i++) {
      final p = points[i] - start;
      final t = line == Offset.zero
          ? 0.0
          : ((p.dx * line.dx + p.dy * line.dy) / line.distanceSquared).clamp(
              0.0,
              1.0,
            );
      final distance = (p - line * t).distanceSquared;
      if (distance > worst) {
        worst = distance;
        index = i;
      }
    }
    if (index < 0) return;
    step(first, index);
    out.add(points[index]);
    step(index, last);
  }

  step(0, points.length - 1);
  return out..add(points.last);
}

class _OutlinePainter extends CustomPainter {
  final _Outlines outlines;
  final MapCamera camera;
  final double devicePixelRatio;

  _OutlinePainter(this.outlines, this.camera, this.devicePixelRatio);

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_OutlinePainter oldDelegate) =>
      outlines != oldDelegate.outlines ||
      camera != oldDelegate.camera ||
      devicePixelRatio != oldDelegate.devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = camera.getZoomScale(camera.zoom, outlines.zoom);
    final origin = camera.pixelOrigin;
    final view = (origin / scale) & (size / scale);
    final tolerance = outlines.toleranceAt(camera.zoom, devicePixelRatio);
    final labelled = <_Chunk>[];
    for (final chunk in outlines.chunks) {
      if (!view.overlaps(chunk.bounds)) continue;
      final offset = chunk.origin * scale - origin;
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.scale(scale);
      chunk.paint.strokeWidth = chunk.width / scale;
      canvas.drawPath(chunk.pathAt(tolerance), chunk.paint);
      canvas.restore();
      if (chunk.labels.isNotEmpty && scale > chunk.minLabelScale) {
        labelled.add(chunk);
      }
    }

    // Text stays in logical pixels and must cover even the last border.
    if (labelled.isEmpty) return;
    final angle = camera.rotationRad;
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final screen = camera.nonRotatedSize;
    final side = math.max(size.width, size.height);
    final labelView = angle == 0 ? size : Size.square(side);
    for (final chunk in labelled) {
      // Remember the first scale at which any number could fit.
      var minScale = double.infinity;
      for (final label in chunk.labels) {
        if (scale > label.minScale && view.overlaps(label.bounds)) {
          final center = label.position * scale - origin;
          final dx = center.dx - size.width / 2;
          final dy = center.dy - size.height / 2;
          // Allow for partly visible numbers at the rotated screen edges.
          if ((dx * cos - dy * sin).abs() <= screen.width / 2 + label.margin &&
              (dx * sin + dy * cos).abs() <= screen.height / 2 + label.margin) {
            label.paint(canvas, center, labelView, angle, scale);
          }
        }
        minScale = math.min(minScale, label.minScale);
      }
      chunk.minLabelScale = minScale;
    }
  }
}

class _Label {
  final Polygon polygon;
  final Rect bounds;
  final Offset position;
  final double margin;
  final double textScale;
  double minScale;
  TextPainter? painter;

  _Label(this.polygon, this.bounds, this.position, this.textScale)
    : minScale = 20 / bounds.width,
      margin =
          (polygon.labelStyle.fontSize ?? 14.0) *
          textScale *
          (polygon.label!.length + 1);

  void paint(
    Canvas canvas,
    Offset center,
    Size view,
    double angle,
    double scale,
  ) {
    var text = painter;
    if (text == null) {
      text = TextPainter(
        text: TextSpan(text: polygon.label, style: polygon.labelStyle),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.linear(textScale),
      )..layout();
      painter = text;
      minScale = (text.width + 20) / bounds.width;
      if (scale <= minScale) return;
    }
    // Match PolygonLayer's conservative square when the map is rotated.
    final side = math.max(text.width, text.height);
    final w = (angle == 0 ? text.width : side) / 2;
    final h = (angle == 0 ? text.height : side) / 2;
    if (center.dx + w < 0 || center.dx - w > view.width) return;
    if (center.dy + h < 0 || center.dy - h > view.height) return;
    if (polygon.rotateLabel) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(-angle);
      canvas.translate(-center.dx, -center.dy);
    }
    text.paint(canvas, center - text.size.center(Offset.zero));
    if (polygon.rotateLabel) canvas.restore();
  }
}
