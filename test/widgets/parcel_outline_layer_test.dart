import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/widgets/parcel_outline_layer.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';

const _center = LatLng(46, 14);
const _crs = Epsg3857();
const _red = Color(0xFFD50000);
const _blue = Color(0xFF1565C0);

// Specify the fixtures in logical pixels at zoom 17.
LatLng _point(double x, double y) =>
    _crs.offsetToLatLng(_crs.latLngToOffset(_center, 17) + Offset(x, y), 17);

Polygon _parcel(
  double left,
  double top,
  double right,
  double bottom, {
  Color color = _red,
  String? label,
  bool closed = false,
  bool rotate = false,
}) => Polygon(
  points: [
    _point(left, top),
    _point(right, top),
    _point(right, bottom),
    _point(left, bottom),
    if (closed) _point(left, top),
  ],
  borderColor: color,
  borderStrokeWidth: 2.5,
  label: label,
  rotateLabel: rotate,
  labelStyle: TextStyle(
    color: color == _red ? const Color(0xFFB71C1C) : color,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    shadows: const [
      Shadow(color: Colors.white, offset: Offset(1, 1)),
      Shadow(color: Colors.white, offset: Offset(-1, 1)),
      Shadow(color: Colors.white, offset: Offset(1, -1)),
      Shadow(color: Colors.white, offset: Offset(-1, -1)),
    ],
  ),
);

Widget _map(MapController controller, List<Widget> layers) => MaterialApp(
  home: Center(
    child: SizedBox(
      width: 320,
      height: 240,
      child: FlutterMap(
        mapController: controller,
        options: const MapOptions(initialCenter: _center, initialZoom: 17),
        children: [Stack(fit: StackFit.expand, children: layers)],
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester, Key key) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }))!;
}

List<Invocation> _draws(WidgetTester tester, Type layer) {
  final finder = find.descendant(
    of: find.byType(layer),
    matching: find.byType(CustomPaint),
  );
  final canvas = TestRecordingCanvas();
  final painter = tester.widget<CustomPaint>(finder).painter!;
  painter.paint(canvas, tester.getSize(finder));
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawPath ||
          call.invocation.memberName == #drawParagraph)
        call.invocation,
  ];
}

void main() {
  late MapController controller;

  setUp(() => controller = MapController());
  tearDown(() => controller.dispose());

  testWidgets('matches PolygonLayer across pans, zooms and rotations', (
    tester,
  ) async {
    final polygons = [
      _parcel(-106, -45, 0, 40, label: '41', closed: true),
      _parcel(0, -45, 96, 40, color: _blue, label: '7/2', rotate: true),
      // A detached extra part has the same border and no number.
      _parcel(20, -74, 48, -57, color: _blue),
      Polygon(
        points: [_point(-90, 60), _point(-55, 85), _point(-20, 54)],
        borderColor: _red,
        borderStrokeWidth: 2.5,
        strokeCap: StrokeCap.butt,
      ),
      _parcel(192, 10, 196, 15, label: '4'),
    ];
    const reference = ValueKey('reference');
    const actual = ValueKey('actual');
    await tester.pumpWidget(
      _map(controller, [
        RepaintBoundary(
          key: reference,
          child: PolygonLayer(polygons: polygons, drawLabelsLast: true),
        ),
        RepaintBoundary(
          key: actual,
          child: ParcelOutlineLayer(polygons: polygons),
        ),
      ]),
    );

    for (final (zoom, angle, center) in [
      (15.0, 0.0, _center),
      (16.75, 33.0, _point(-15, 20)),
      (17.0, 0.0, _center),
      (17.35, 83.0, _point(18, 3)),
      (18.0, 0.0, _point(-40, -10)),
      (19.5, 147.0, _point(0, 37)),
      (22.0, 21.0, _point(194, 12)),
    ]) {
      controller.moveAndRotate(center, zoom, angle);
      await tester.pump();
      final expected = await _pixels(tester, reference);
      final result = await _pixels(tester, actual);
      // Normalize by painted pixels so a mostly empty frame is still strict.
      var ink = 0;
      var error = 0;
      for (var i = 0; i < expected.length; i++) {
        if (i % 4 == 3) ink += expected[i];
        error += (expected[i] - result[i]).abs();
      }
      expect(ink, greaterThan(0));
      expect(error / (4 * ink), lessThan(0.02), reason: 'z$zoom at $angle°');
    }
  });

  testWidgets('drops the same tiny bends as PolygonLayer', (tester) async {
    // 60 wobbly parcels of 80 points: too fine to see at this zoom.
    final polygons = [
      for (var i = 0; i < 60; i++)
        Polygon(
          points: [
            for (var k = 0; k < 80; k++)
              _point(
                (i % 10 - 5) * 30 +
                    13 * math.cos(k * math.pi / 40) +
                    k % 2 * .4,
                (i ~/ 10 - 3) * 30 + 13 * math.sin(k * math.pi / 40),
              ),
          ],
          borderColor: _red,
          borderStrokeWidth: 2.5,
        ),
    ];
    await tester.pumpWidget(
      _map(controller, [
        RepaintBoundary(
          key: const ValueKey('reference'),
          child: PolygonLayer(polygons: polygons),
        ),
        RepaintBoundary(
          key: const ValueKey('actual'),
          child: ParcelOutlineLayer(polygons: polygons),
        ),
      ]),
    );
    for (final zoom in [16.0, 17.4, 19.0]) {
      controller.move(_center, zoom);
      await tester.pump();
      final expected = await _pixels(tester, const ValueKey('reference'));
      final result = await _pixels(tester, const ValueKey('actual'));
      var ink = 0;
      var error = 0;
      for (var i = 0; i < expected.length; i++) {
        if (i % 4 == 3) ink += expected[i];
        error += (expected[i] - result[i]).abs();
      }
      expect(error / (4 * ink), lessThan(0.03), reason: 'z$zoom');
    }
    controller.move(_center, 16);
    await tester.pump();
    final path =
        _draws(tester, ParcelOutlineLayer).first.positionalArguments.first
            as Path;
    // A full ring is about 85 px round; one with every wobble is far longer.
    final ring = path.computeMetrics().first;
    expect(ring.length, lessThan(90));
  });

  testWidgets('the later colour covers a shared border whole', (tester) async {
    const key = ValueKey('borders');
    final polygons = [
      _parcel(-40, -20, 0, 20),
      _parcel(0, -20, 40, 20, color: _blue),
      _parcel(-20, -50, 20, -30),
    ];
    await tester.pumpWidget(
      _map(controller, [
        RepaintBoundary(
          key: key,
          child: ParcelOutlineLayer(polygons: polygons),
        ),
      ]),
    );
    final pixels = await _pixels(tester, key);
    final center = (120 * 320 + 160) * 4;
    expect(pixels[center], lessThan(60));
    expect(pixels[center + 2], greaterThan(180));
  });

  testWidgets(
    'reuses one batched path per whole zoom across pans and pinches',
    (tester) async {
      final polygons = [
        for (var i = 0; i < 10; i++) _parcel(i * 2.0, 0, i * 2.0 + 1, 10),
        _parcel(500, 0, 510, 10),
      ];
      await tester.pumpWidget(
        _map(controller, [ParcelOutlineLayer(polygons: polygons)]),
      );
      Path path() =>
          _draws(tester, ParcelOutlineLayer).single.positionalArguments.first
              as Path;
      final first = path();
      expect(first.computeMetrics(), hasLength(10));
      Path? closer;
      for (final zoom in [17.0, 17.99, 18.01, 18.5, 17.5]) {
        controller.move(_point(zoom, 5), zoom);
        await tester.pump();
        expect(path(), same(zoom < 18 ? first : closer ??= path()));
      }
      controller.move(_point(505, 5), 17);
      await tester.pump();
      expect(path(), isNot(same(first)));
    },
  );

  testWidgets('only fitting labels paint, after borders, and reuse layout', (
    tester,
  ) async {
    final polygons = [
      _parcel(-40, -25, 40, 25, label: '123'),
      _parcel(-2, -40, 2, 40, color: _blue),
      _parcel(900, 0, 1040, 100, label: '9'),
    ];
    await tester.pumpWidget(
      _map(controller, [
        PolygonLayer(polygons: polygons, drawLabelsLast: true),
        ParcelOutlineLayer(polygons: polygons),
      ]),
    );
    Object? paragraph;
    for (final zoom in [15.0, 16.0, 17.0, 17.2, 16.0]) {
      controller.move(_center, zoom);
      await tester.pump();
      final draws = _draws(tester, ParcelOutlineLayer);
      int labels(List<Invocation> calls) =>
          calls.where((c) => c.memberName == #drawParagraph).length;
      expect(labels(draws), labels(_draws(tester, PolygonLayer)));
      expect(labels(draws), zoom < 17 ? 0 : 1);
      if (zoom >= 17) {
        expect(draws.last.memberName, #drawParagraph);
        final current = draws.last.positionalArguments.first;
        paragraph ??= current;
        expect(current, same(paragraph));
      }
    }
  });

  testWidgets('replacement and removal repaint with a stationary camera', (
    tester,
  ) async {
    const key = ValueKey('layer');
    Future<Uint8List> render(List<Polygon> polygons) async {
      await tester.pumpWidget(
        _map(controller, [
          RepaintBoundary(
            key: key,
            child: ParcelOutlineLayer(polygons: polygons),
          ),
        ]),
      );
      return _pixels(tester, key);
    }

    final empty = await render(const []);
    expect(empty.every((byte) => byte == 0), isTrue);
    final red = await render([_parcel(-50, -30, 50, 30, label: '7')]);
    final draws = _draws(tester, ParcelOutlineLayer);
    final path = draws.first.positionalArguments.first as Path;
    final label = draws.last.positionalArguments.first as ui.Paragraph;
    final blue = await render([_parcel(0, -30, 50, 30, color: _blue)]);
    expect(path.computeMetrics(), isEmpty);
    expect(label.debugDisposed, isTrue);
    expect(red[(120 * 320 + 110) * 4], greaterThan(180));
    expect(blue[(120 * 320 + 110) * 4 + 3], 0);
    expect(blue[(120 * 320 + 160) * 4 + 2], greaterThan(180));
    expect(await render([Polygon(points: const [])]), orderedEquals(empty));
  });

  testWidgets('tap and long press reach the layer below', (tester) async {
    var taps = 0;
    var holds = 0;
    await tester.pumpWidget(
      _map(controller, [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          onLongPress: () => holds++,
        ),
        ParcelOutlineLayer(polygons: [_parcel(-50, -30, 50, 30)]),
      ]),
    );
    final center = tester.getCenter(find.byType(ParcelOutlineLayer));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPressAt(center);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(holds, 1);
  });
}
