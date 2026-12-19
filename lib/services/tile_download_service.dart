import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/map_layer.dart';
import 'offline_tile_cache_service.dart';
import 'tile_math_service.dart';

sealed class TileDownloadEvent {}

class TileDownloadStarted extends TileDownloadEvent {
  final int totalTiles;

  TileDownloadStarted(this.totalTiles);
}

class TileDownloaded extends TileDownloadEvent {
  final double north;
  final double south;
  final double east;
  final double west;

  TileDownloaded({
    required this.north,
    required this.south,
    required this.east,
    required this.west,
  });
}

class TileFailed extends TileDownloadEvent {
  final TileCoord coord;
  final String error;

  TileFailed(this.coord, this.error);
}

class TileBatchSkipped extends TileDownloadEvent {
  final int count;

  TileBatchSkipped(this.count);
}

class TileDownloadComplete extends TileDownloadEvent {
  final int downloaded;
  final int skipped;
  final int failed;
  final int total;

  TileDownloadComplete({
    required this.downloaded,
    required this.skipped,
    required this.failed,
    required this.total,
  });
}

class TileDownloadCancelled extends TileDownloadEvent {}

class TileDownloadService {
  /// The URL the map requests for tile z/x/y of [urlTemplate].
  ///
  /// flutter_map's built-in cache is keyed by this URL, so any tile written
  /// there must use exactly this form to be displayed offline.
  static String tileUrl(String urlTemplate, int z, int x, int y) {
    const subdomains = ['a', 'b', 'c'];
    return MapLayer.fillTileBbox(
      urlTemplate
          .replaceAll('{s}', subdomains[(x + y) % 3])
          .replaceAll('{z}', '$z')
          .replaceAll('{x}', '$x')
          .replaceAll('{y}', '$y'),
      z,
      x,
      y,
    );
  }

  /// Stores [bytes] in the cache the map reads from, as a long-lived tile.
  static Future<void> putMapTile(String url, Uint8List bytes) async {
    try {
      await BuiltInMapCachingProvider.getOrCreateInstance().putTile(
        url: url,
        metadata: CachedMapTileMetadata(
          staleAt: DateTime.now().add(const Duration(days: 365)),
          lastModified: null,
          etag: null,
        ),
        bytes: bytes,
      );
    } catch (_) {
      // Built-in cache unavailable (e.g. web) — offline store copy still kept.
    }
  }

  final OfflineTileCacheService _cache = OfflineTileCacheService.instance;
  final http.Client _httpClient = http.Client();

  bool _cancelled = false;

  void cancel() {
    _cancelled = true;
  }

  Stream<TileDownloadEvent> downloadTiles({
    required List<List<LatLng>> polygons,
    required int minZoom,
    required int maxZoom,
    required String urlTemplate,
    String? displayName,
    int maxConcurrency = 6,
    int rateLimit = 30,
  }) {
    final controller = StreamController<TileDownloadEvent>();

    _runDownload(
      controller: controller,
      polygons: polygons,
      minZoom: minZoom,
      maxZoom: maxZoom,
      urlTemplate: urlTemplate,
      displayName: displayName,
      maxConcurrency: maxConcurrency,
      rateLimit: rateLimit,
    );

    return controller.stream;
  }

  Future<void> _runDownload({
    required StreamController<TileDownloadEvent> controller,
    required List<List<LatLng>> polygons,
    required int minZoom,
    required int maxZoom,
    required String urlTemplate,
    String? displayName,
    required int maxConcurrency,
    required int rateLimit,
  }) async {
    _cancelled = false;

    final styleHash = _cache.styleHashFromUrl(urlTemplate);
    final region = DownloadRegion(
      polygons: polygons
          .map(
            (polygon) => polygon
                .map((point) => [point.latitude, point.longitude])
                .toList(),
          )
          .toList(),
      minZoom: minZoom,
      maxZoom: maxZoom,
    );
    await _cache.saveStyleMeta(
      styleHash,
      displayName: displayName ?? urlTemplate,
      urlTemplate: urlTemplate,
      region: region,
    );

    final allTiles = TileMathService.getTilesForPolygons(
      polygons,
      minZoom,
      maxZoom,
    );
    final manifest = await _cache.loadManifest(styleHash);
    bool cached(TileCoord tile) =>
        manifest.contains('${tile.z}/${tile.x}/${tile.y}');

    final int total;
    final int skipped;
    if (TileMathService.isRectangle(polygons)) {
      total = TileMathService.estimateTileCount(polygons, minZoom, maxZoom);
      final ranges = {
        for (final r in TileMathService.tileRanges(polygons, minZoom, maxZoom))
          r.z: r,
      };
      skipped = manifest.where((key) {
        final parts = key.split('/');
        final range = ranges[int.parse(parts[0])];
        return range != null &&
            range.contains(int.parse(parts[1]), int.parse(parts[2]), range.z);
      }).length;
    } else {
      // Arbitrary polygons can overlap or omit tiles inside their bounds.
      var count = 0;
      var hits = 0;
      for (final tile in allTiles) {
        count++;
        if (manifest.isNotEmpty && cached(tile)) hits++;
      }
      total = count;
      skipped = hits;
    }
    controller.add(TileDownloadStarted(total));

    if (skipped > 0) {
      controller.add(TileBatchSkipped(skipped));
    }

    if (skipped == total) {
      controller.add(
        TileDownloadComplete(
          downloaded: 0,
          skipped: skipped,
          failed: 0,
          total: total,
        ),
      );
      await controller.close();
      return;
    }

    var downloaded = 0;
    var failed = 0;

    final semaphore = _Semaphore(maxConcurrency);
    final rateLimiter = _RateLimiter(rateLimit);
    final futures = <Future<void>>{};

    for (final tile in allTiles) {
      if (_cancelled) break;
      if (skipped > 0 && cached(tile)) continue;

      await rateLimiter.wait();
      if (_cancelled) break;

      await semaphore.acquire();
      if (_cancelled) {
        semaphore.release();
        break;
      }

      late final Future<void> future;
      future = _downloadSingleTile(tile, urlTemplate, styleHash).then((event) {
        if (!controller.isClosed) {
          controller.add(event);
          if (event is TileDownloaded) {
            downloaded++;
          } else if (event is TileFailed) {
            failed++;
          }
        }
        futures.remove(future);
        semaphore.release();
      });
      futures.add(future);
    }

    await Future.wait(futures);

    if (_cancelled) {
      controller.add(TileDownloadCancelled());
    } else {
      controller.add(
        TileDownloadComplete(
          downloaded: downloaded,
          skipped: skipped,
          failed: failed,
          total: total,
        ),
      );
    }

    await controller.close();
  }

  Future<TileDownloadEvent> _downloadSingleTile(
    TileCoord tile,
    String urlTemplate,
    String styleHash,
  ) async {
    final bounds = TileMathService.tileBounds(tile.x, tile.y, tile.z);
    final url = tileUrl(urlTemplate, tile.z, tile.x, tile.y);

    const maxRetries = 3;
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      if (_cancelled) {
        return TileFailed(tile, 'Cancelled');
      }

      try {
        final response = await _httpClient.get(
          Uri.parse(url),
          headers: {
            'User-Agent': 'Gozdar/1.0',
            ...MapLayer.httpHeadersForUrl(url),
          },
        );

        if (response.statusCode != 200) {
          if (attempt < maxRetries - 1) {
            await Future.delayed(Duration(seconds: 1 << attempt));
            continue;
          }
          return TileFailed(tile, 'HTTP ${response.statusCode}');
        }

        // Warm flutter_map's built-in cache with the exact tile URL so the map
        // serves it offline later (this is the serving path now). Keep the
        // offline store copy for the download-manager stats/delete UI.
        await putMapTile(url, response.bodyBytes);
        await _cache.putTile(
          styleHash,
          tile.z,
          tile.x,
          tile.y,
          response.bodyBytes,
          contentType: response.headers['content-type'],
          sourceUrl: url,
        );
        return TileDownloaded(
          north: bounds.north,
          south: bounds.south,
          east: bounds.east,
          west: bounds.west,
        );
      } catch (e) {
        if (attempt < maxRetries - 1) {
          await Future.delayed(Duration(seconds: 1 << attempt));
          continue;
        }
        return TileFailed(tile, e.toString());
      }
    }

    return TileFailed(tile, 'Max retries exceeded');
  }

  void dispose() {
    _cancelled = true;
    _httpClient.close();
  }
}

class _Semaphore {
  final int maxCount;
  int _currentCount = 0;
  final _waitQueue = <Completer<void>>[];

  _Semaphore(this.maxCount);

  Future<void> acquire() async {
    if (_currentCount < maxCount) {
      _currentCount++;
      return;
    }
    final completer = Completer<void>();
    _waitQueue.add(completer);
    await completer.future;
  }

  void release() {
    if (_waitQueue.isNotEmpty) {
      _waitQueue.removeAt(0).complete();
    } else {
      _currentCount--;
    }
  }
}

class _RateLimiter {
  final int maxPerSecond;
  final _timestamps = <DateTime>[];

  _RateLimiter(this.maxPerSecond);

  Future<void> wait() async {
    final now = DateTime.now();
    _timestamps.removeWhere(
      (timestamp) => now.difference(timestamp) > const Duration(seconds: 1),
    );

    if (_timestamps.length >= maxPerSecond) {
      final oldest = _timestamps.first;
      final waitTime = const Duration(seconds: 1) - now.difference(oldest);
      if (waitTime > Duration.zero) {
        await Future.delayed(waitTime);
      }
      _timestamps.removeAt(0);
    }

    _timestamps.add(DateTime.now());
  }
}
