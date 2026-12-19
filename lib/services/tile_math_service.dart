import 'dart:math';

import 'package:latlong2/latlong.dart';

class TileCoord {
  final int x;
  final int y;
  final int z;

  const TileCoord(this.x, this.y, this.z);

  @override
  bool operator ==(Object other) {
    return other is TileCoord && other.x == x && other.y == y && other.z == z;
  }

  @override
  int get hashCode => Object.hash(x, y, z);
}

class TileBounds {
  final double north;
  final double south;
  final double east;
  final double west;

  const TileBounds({
    required this.north,
    required this.south,
    required this.east,
    required this.west,
  });
}

class TileMathService {
  const TileMathService._();

  static (int x, int y) latLonToTile(double lat, double lon, int zoom) {
    final latRad = lat * pi / 180;
    final n = pow(2, zoom).toDouble();
    final x = (n * ((lon + 180) / 360)).floor();
    final y = (n * (1 - (log(tan(latRad) + 1 / cos(latRad)) / pi)) / 2).floor();
    return (x, y);
  }

  static TileBounds tileBounds(int x, int y, int z) {
    final n = pow(2.0, z).toDouble();
    final lonDeg = x / n * 360.0 - 180.0;
    final latRad = atan(sinh(pi * (1 - 2 * y / n)));
    final latDeg = latRad * 180.0 / pi;
    final lon2Deg = (x + 1) / n * 360.0 - 180.0;
    final lat2Rad = atan(sinh(pi * (1 - 2 * (y + 1) / n)));
    final lat2Deg = lat2Rad * 180.0 / pi;

    return TileBounds(
      north: latDeg,
      south: lat2Deg,
      east: lon2Deg,
      west: lonDeg,
    );
  }

  static double sinh(double x) => (exp(x) - exp(-x)) / 2;

  static bool polygonContains(List<LatLng> poly, LatLng point) {
    var inside = false;
    for (int i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      if ((poly[i].latitude > point.latitude) !=
              (poly[j].latitude > point.latitude) &&
          (point.longitude <
              (poly[j].longitude - poly[i].longitude) *
                      (point.latitude - poly[i].latitude) /
                      (poly[j].latitude - poly[i].latitude) +
                  poly[i].longitude)) {
        inside = !inside;
      }
    }
    return inside;
  }

  static bool boundsContains(TileBounds bounds, LatLng point) {
    return point.latitude <= bounds.north &&
        point.latitude >= bounds.south &&
        point.longitude >= bounds.west &&
        point.longitude <= bounds.east;
  }

  static bool polygonIntersects(List<LatLng> poly, TileBounds bounds) {
    for (final point in poly) {
      if (boundsContains(bounds, point)) return true;
    }

    final corners = [
      LatLng(bounds.north, bounds.west),
      LatLng(bounds.north, bounds.east),
      LatLng(bounds.south, bounds.west),
      LatLng(bounds.south, bounds.east),
    ];

    for (final corner in corners) {
      if (polygonContains(poly, corner)) return true;
    }

    final tileEdges = [
      (corners[0], corners[1]),
      (corners[1], corners[3]),
      (corners[3], corners[2]),
      (corners[2], corners[0]),
    ];

    for (int i = 0; i < poly.length; i++) {
      final p1 = poly[i];
      final p2 = poly[(i + 1) % poly.length];
      for (final edge in tileEdges) {
        if (_lineIntersects(p1, p2, edge.$1, edge.$2)) return true;
      }
    }

    return false;
  }

  static bool _lineIntersects(LatLng p1, LatLng q1, LatLng p2, LatLng q2) {
    final o1 = _orientation(p1, q1, p2);
    final o2 = _orientation(p1, q1, q2);
    final o3 = _orientation(p2, q2, p1);
    final o4 = _orientation(p2, q2, q1);

    if (o1 != o2 && o3 != o4) return true;
    if (o1 == 0 && _onSegment(p1, p2, q1)) return true;
    if (o2 == 0 && _onSegment(p1, q2, q1)) return true;
    if (o3 == 0 && _onSegment(p2, p1, q2)) return true;
    if (o4 == 0 && _onSegment(p2, q1, q2)) return true;

    return false;
  }

  static int _orientation(LatLng p, LatLng q, LatLng r) {
    final value =
        (q.longitude - p.longitude) * (r.latitude - q.latitude) -
        (q.latitude - p.latitude) * (r.longitude - q.longitude);
    if (value == 0) return 0;
    return value > 0 ? 1 : 2;
  }

  static bool _onSegment(LatLng p, LatLng q, LatLng r) {
    return q.latitude <= max(p.latitude, r.latitude) &&
        q.latitude >= min(p.latitude, r.latitude) &&
        q.longitude <= max(p.longitude, r.longitude) &&
        q.longitude >= min(p.longitude, r.longitude);
  }

  static bool isRectangle(List<List<LatLng>> polygons) {
    if (polygons.length != 1 || polygons.single.length != 4) return false;
    final p = polygons.single;
    return p[0].latitude == p[1].latitude &&
        p[1].longitude == p[2].longitude &&
        p[2].latitude == p[3].latitude &&
        p[3].longitude == p[0].longitude;
  }

  static Iterable<TileCoord> getTilesForPolygons(
    List<List<LatLng>> polygons,
    int minZoom,
    int maxZoom,
  ) sync* {
    final rectangle = isRectangle(polygons);
    final previous = <TileRange>[];
    for (final range in tileRanges(polygons, minZoom, maxZoom)) {
      for (var x = range.left; x <= range.right; x++) {
        for (var y = range.top; y <= range.bottom; y++) {
          if (!rectangle) {
            final bounds = tileBounds(x, y, range.z);
            if (!polygonIntersects(range.poly, bounds)) continue;
            if (previous.any(
              (r) =>
                  r.contains(x, y, range.z) &&
                  polygonIntersects(r.poly, bounds),
            )) {
              continue;
            }
          }
          yield TileCoord(x, y, range.z);
        }
      }
      if (polygons.length > 1) previous.add(range);
    }
  }

  static Iterable<TileRange> tileRanges(
    List<List<LatLng>> polygons,
    int minZoom,
    int maxZoom,
  ) sync* {
    for (final poly in polygons) {
      if (poly.length < 3) continue;

      var minLat = 90.0;
      var minLon = 180.0;
      var maxLat = -90.0;
      var maxLon = -180.0;

      for (final point in poly) {
        if (point.latitude < minLat) minLat = point.latitude;
        if (point.latitude > maxLat) maxLat = point.latitude;
        if (point.longitude < minLon) minLon = point.longitude;
        if (point.longitude > maxLon) maxLon = point.longitude;
      }

      for (int z = minZoom; z <= maxZoom; z++) {
        final (tlx, tly) = latLonToTile(maxLat, minLon, z);
        final (brx, bry) = latLonToTile(minLat, maxLon, z);

        yield TileRange(poly, z, tlx, tly, brx, bry);
      }
    }
  }

  static int estimateTileCount(
    List<List<LatLng>> polygons,
    int minZoom,
    int maxZoom,
  ) {
    var count = 0;
    for (final range in tileRanges(polygons, minZoom, maxZoom)) {
      count += (range.right - range.left + 1) * (range.bottom - range.top + 1);
    }
    return count;
  }
}

class TileRange {
  final List<LatLng> poly;
  final int z, left, top, right, bottom;

  const TileRange(
    this.poly,
    this.z,
    this.left,
    this.top,
    this.right,
    this.bottom,
  );

  bool contains(int x, int y, int zoom) =>
      z == zoom && x >= left && x <= right && y >= top && y <= bottom;
}
