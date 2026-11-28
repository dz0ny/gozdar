import 'package:latlong2/latlong.dart';

/// Whether [p] lies inside [polygon] (even-odd rule).
bool polygonContains(List<LatLng> polygon, LatLng p) {
  if (polygon.length < 3) return false;
  var inside = false;
  var j = polygon.length - 1;
  for (var i = 0; i < polygon.length; i++) {
    final xi = polygon[i].longitude, yi = polygon[i].latitude;
    final xj = polygon[j].longitude, yj = polygon[j].latitude;
    if ((yi > p.latitude) != (yj > p.latitude) &&
        p.longitude < (xj - xi) * (p.latitude - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
    j = i;
  }
  return inside;
}

/// A point inside [polygon], to act on the parcel as if pressed there.
/// [hint] (the register's reference point) wins when it is inside; a
/// centroid can fall outside an L-shaped parcel, so otherwise the middle
/// of the widest span on a few horizontal lines is used.
LatLng? interiorPoint(List<LatLng> polygon, {LatLng? hint}) {
  if (polygon.length < 3) return null;
  if (hint != null && polygonContains(polygon, hint)) return hint;

  var minLat = polygon.first.latitude, maxLat = minLat;
  for (final p in polygon) {
    if (p.latitude < minLat) minLat = p.latitude;
    if (p.latitude > maxLat) maxLat = p.latitude;
  }
  if (maxLat <= minLat) return null;

  LatLng? best;
  var bestWidth = 0.0;
  for (final f in const [0.5, 0.3, 0.7, 0.15, 0.85]) {
    final lat = minLat + (maxLat - minLat) * f;
    final xs = <double>[];
    var j = polygon.length - 1;
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i], b = polygon[j];
      if ((a.latitude > lat) != (b.latitude > lat)) {
        xs.add(
          a.longitude +
              (lat - a.latitude) *
                  (b.longitude - a.longitude) /
                  (b.latitude - a.latitude),
        );
      }
      j = i;
    }
    xs.sort();
    for (var k = 0; k + 1 < xs.length; k += 2) {
      final width = xs[k + 1] - xs[k];
      if (width > bestWidth) {
        bestWidth = width;
        best = LatLng(lat, (xs[k] + xs[k + 1]) / 2);
      }
    }
  }
  return best;
}
