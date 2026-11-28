import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/utils/polygon_point.dart';
import 'package:latlong2/latlong.dart';

void main() {
  // An L: the centroid of its corners lies in the missing corner.
  const lShape = [
    LatLng(0, 0),
    LatLng(0, 10),
    LatLng(2, 10),
    LatLng(2, 2),
    LatLng(10, 2),
    LatLng(10, 0),
  ];

  test('uses the hint when it is inside', () {
    const hint = LatLng(1, 5);
    expect(interiorPoint(lShape, hint: hint), hint);
  });

  test('finds a point inside an L when the hint is outside', () {
    final p = interiorPoint(lShape, hint: const LatLng(6, 6))!;
    expect(polygonContains(lShape, p), isTrue);
  });

  test('no point for a degenerate polygon', () {
    expect(interiorPoint(const [LatLng(0, 0), LatLng(1, 1)]), isNull);
  });
}
