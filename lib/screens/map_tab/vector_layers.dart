part of '../map_tab.dart';

/// flutter_map drops its projection caches on every widget update. Keep the
/// layer itself, with a stable key in case a sibling is toggled.
class MapVectorLayers {
  PolygonLayer? fills;
  PolygonLayer? outlines;
  PolylineLayer? vlake;

  void setOffline(List<Polygon> tints, List<Polygon> borders) {
    fills = tints.isEmpty
        ? null
        : PolygonLayer(key: const ValueKey('fills'), polygons: tints);
    outlines = borders.isEmpty
        ? null
        : PolygonLayer(
            key: const ValueKey('outlines'),
            polygons: borders,
            drawLabelsLast: true,
          );
  }

  void setVlake(List<Polyline> lines) {
    vlake = lines.isEmpty
        ? null
        : PolylineLayer(key: const ValueKey('vlake'), polylines: lines);
  }

  List<Parcel>? _savedSource;
  PolygonLayer? _saved;

  bool _sameSavedGeometry(List<Parcel> parcels) {
    // Freezed returns fresh views whose == compares the backing lists.
    if (_savedSource != parcels) return false;
    final previous = _saved?.polygons;
    if (previous == null) return parcels.isEmpty;
    if (previous.length != parcels.length) return false;
    // Editing a Parcel replaces its read-only ring.
    for (var i = 0; i < parcels.length; i++) {
      if (!identical(previous[i].points, parcels[i].polygon)) return false;
    }
    return true;
  }

  PolygonLayer? saved(List<Parcel> parcels) {
    if (_sameSavedGeometry(parcels)) return _saved;
    _savedSource = parcels;
    return _saved = parcels.isEmpty
        ? null
        : PolygonLayer(
            key: const ValueKey('saved'),
            polygons: [
              for (final p in parcels)
                Polygon(
                  points: p.polygon,
                  color: Colors.green.withValues(alpha: 0.2),
                  borderColor: Colors.green,
                  borderStrokeWidth: 2.0,
                ),
            ],
          );
  }

  List<CadastralParcel>? _auctionSource;
  PolygonLayer? _auctions;

  PolygonLayer? auctions(List<CadastralParcel> parcels) {
    // AuctionService replaces the whole list when it refreshes outlines.
    if (identical(_auctionSource, parcels)) return _auctions;
    _auctionSource = parcels;
    return _auctions = parcels.isEmpty
        ? null
        : PolygonLayer(
            key: const ValueKey('auctions'),
            polygons: [
              for (final p in parcels)
                Polygon(
                  points: p.polygon,
                  color: _auctionGold.withValues(alpha: 0.35),
                  borderColor: _auctionGold,
                  borderStrokeWidth: 3.0,
                ),
            ],
          );
  }

  /// Keep the intervening markers in their original paint and hit-test order.
  static Widget group(List<Widget> children) => RepaintBoundary(
    key: const ValueKey('vectors'),
    child: Stack(fit: StackFit.expand, children: children),
  );
}
