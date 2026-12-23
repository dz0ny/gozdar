import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart';
import 'package:http/retry.dart';
import 'package:flutter/painting.dart';
import 'package:latlong2/latlong.dart';

import '../models/map_layer.dart';
import '../utils/ortho_edge_image.dart';
import 'cache_settings.dart';
import 'offline_tile_cache_service.dart';
import 'tile_download_service.dart';
import 'tile_math_service.dart';

/// Keep counters exact while limiting progress repaints to four per second.
class TileProgressNotifier extends ValueNotifier<TileDownloadVisualState> {
  TileProgressNotifier() : super(const TileDownloadVisualState());

  Timer? _timer;
  bool _pending = false;

  @override
  void notifyListeners() {
    if (!value.isDownloading) {
      _timer?.cancel();
      _timer = null;
      _pending = false;
    } else if (_timer != null) {
      _pending = true;
      return;
    } else {
      _timer = Timer(const Duration(milliseconds: 250), () {
        _timer = null;
        if (_pending) {
          _pending = false;
          notifyListeners();
        }
      });
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// MeshCore-style offline tile cache wrapper for browsing + predownload.
class TileCacheService {
  static final TileCacheService _instance = TileCacheService._internal();
  static bool _initialized = false;
  static bool _isDownloading = false;
  static bool _ignoreDownloadEvents = false;
  static TileDownloadService? _downloadService;
  static BuiltInMapCachingProvider? _builtInCachingProvider;

  /// App-lifetime HTTP client for tile fetches (see [initialize]).
  static late final Client _httpClient;
  static _WmsAwareTileProvider? _tileProvider;
  static final Map<String, _WmsAwareTileProvider> _headeredTileProviders = {};
  static final _downloadVisualState = TileProgressNotifier();

  final OfflineTileCacheService _offlineCache =
      OfflineTileCacheService.instance;

  factory TileCacheService() {
    return _instance;
  }

  TileCacheService._internal();

  ValueListenable<TileDownloadVisualState> get downloadVisualStateListenable =>
      _downloadVisualState;

  TileDownloadVisualState get currentDownloadVisualState =>
      _downloadVisualState.value;

  static Future<void> initialize() async {
    if (_initialized) return;

    // Documented flutter_map caching: store raw tile bytes keyed by URL, no
    // conversion or custom URL/style matching (that mismatched tiles before).
    // https://docs.fleaflet.dev/layers/tile-layer/caching
    // Wrapped so the dev "Tile cache" toggle can disable it at runtime. This
    // is the map tile cache only — it shares nothing with HttpCacheService.
    _builtInCachingProvider = BuiltInMapCachingProvider.getOrCreateInstance(
      maxCacheSize: 10_000_000_000,
      overrideFreshAge: const Duration(days: 365),
    );
    // The providers are shared by every FlutterMap in the app (main map, parcel
    // previews). flutter_map calls `tileProvider.dispose()` whenever a
    // TileLayer is disposed, and NetworkTileProvider then closes the HTTP
    // client *it created* — so a shared provider died the first time a parcel
    // preview was closed and every later network tile silently failed
    // (cached tiles kept showing, which hid it). Hand in our own client: a
    // provider never closes a client it did not create.
    _httpClient = RetryClient(Client());
    _tileProvider = _WmsAwareTileProvider(
      httpClient: _httpClient,
      cachingProvider: _ToggleableCachingProvider(
        () => _builtInCachingProvider!,
      ),
    );
    _initialized = true;
  }

  NetworkTileProvider getTileProvider() {
    if (!_initialized) {
      throw StateError(
        'TileCacheService not initialized. Call TileCacheService.initialize() first.',
      );
    }

    return _tileProvider!;
  }

  NetworkTileProvider getGeneralTileProvider() {
    return getTileProvider();
  }

  /// Provider for [layer], including any extra headers its tile source
  /// requires. Shares the same cache as the general provider.
  NetworkTileProvider getTileProviderFor(MapLayer layer) {
    if (layer.httpHeaders.isEmpty) {
      return getTileProvider();
    }
    getTileProvider(); // Ensure initialized.
    final key = layer.httpHeaders.entries
        .map((e) => '${e.key}:${e.value}')
        .join('|');
    return _headeredTileProviders.putIfAbsent(
      key,
      // Mutable copy: TileLayer putIfAbsents a User-Agent into this map.
      () => _WmsAwareTileProvider(
        headers: Map.of(layer.httpHeaders),
        httpClient: _httpClient,
        cachingProvider: _ToggleableCachingProvider(
          () => _builtInCachingProvider!,
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> getStats() async {
    if (!_initialized) {
      return {'initialized': false};
    }

    try {
      final styles = await _offlineCache.listStylesDetailed();
      final totalTiles = styles.fold<int>(
        0,
        (sum, style) => sum + style.tileCount,
      );
      final totalBytes = styles.fold<int>(
        0,
        (sum, style) => sum + style.sizeBytes,
      );

      return {
        'initialized': true,
        'styles': styles.length,
        'totalTiles': totalTiles,
        'totalSizeMB': (totalBytes / (1024 * 1024)).toStringAsFixed(2),
      };
    } catch (e) {
      return {'initialized': true, 'error': e.toString()};
    }
  }

  /// Removes every stored map tile: the offline store (stats, manifests,
  /// sharing) and flutter_map's cache (what the map displays).
  ///
  /// Always clear both together. Clearing only the displayed copy left the
  /// manifests listing tiles as downloaded, so re-downloading skipped them and
  /// the offline map stayed blank.
  Future<void> clearCache() async {
    await _offlineCache.clearCache();
    await clearFlutterMapCache();
  }

  Future<void> clearFlutterMapCache() async {
    if (!_initialized) {
      await initialize();
    }

    final provider = _builtInCachingProvider;
    if (provider != null && provider.isSupported) {
      await provider.destroy(deleteCache: true);
    }
    _builtInCachingProvider = BuiltInMapCachingProvider.getOrCreateInstance(
      maxCacheSize: 10_000_000_000,
      overrideFreshAge: const Duration(days: 365),
    );
    imageCache.clear();
    imageCache.clearLiveImages();
  }

  bool get isDownloading => _isDownloading;

  int estimateTileCount({
    required LatLngBounds bounds,
    required int minZoom,
    required int maxZoom,
  }) {
    final polygon = [
      LatLng(bounds.north, bounds.west),
      LatLng(bounds.north, bounds.east),
      LatLng(bounds.south, bounds.east),
      LatLng(bounds.south, bounds.west),
    ];

    return TileMathService.estimateTileCount([polygon], minZoom, maxZoom);
  }

  Future<void> downloadLayersForRegion({
    required List<TileDownloadRequest> requests,
    required LatLngBounds bounds,
    Function(double progress)? onProgress,
  }) async {
    if (!_initialized) {
      throw StateError(
        'TileCacheService not initialized. Call TileCacheService.initialize() first.',
      );
    }

    if (_isDownloading) {
      throw StateError('A download is already in progress. Cancel it first.');
    }

    final filteredRequests = requests
        .map(_normalizeDownloadRequest)
        .where((request) => request.urlTemplate.isNotEmpty)
        .where((request) => request.minZoom <= request.maxZoom)
        .toList();
    if (filteredRequests.isEmpty) {
      return;
    }

    _isDownloading = true;
    _ignoreDownloadEvents = false;
    _downloadService = TileDownloadService();

    final polygon = [
      LatLng(bounds.north, bounds.west),
      LatLng(bounds.north, bounds.east),
      LatLng(bounds.south, bounds.east),
      LatLng(bounds.south, bounds.west),
    ];
    final totalTiles = filteredRequests.fold<int>(
      0,
      (sum, request) =>
          sum +
          estimateTileCount(
            bounds: bounds,
            minZoom: request.minZoom,
            maxZoom: request.maxZoom,
          ),
    );

    _downloadVisualState.value = TileDownloadVisualState(
      isDownloading: true,
      total: totalTiles,
      layerCount: filteredRequests.length,
      currentLayerName: filteredRequests.first.layerName,
    );

    try {
      for (var i = 0; i < filteredRequests.length; i++) {
        final request = filteredRequests[i];
        _downloadVisualState.value = _downloadVisualState.value.copyWith(
          isDownloading: true,
          layerCount: filteredRequests.length,
          currentLayerName: request.layerName,
          layersCompleted: i,
        );

        await for (final event in _downloadService!.downloadTiles(
          polygons: [polygon],
          minZoom: request.minZoom,
          maxZoom: request.maxZoom,
          urlTemplate: request.urlTemplate,
          displayName: request.layerName,
        )) {
          _applyAggregateDownloadEvent(event);
          onProgress?.call(_downloadVisualState.value.percent * 100);
        }

        if (!_downloadVisualState.value.isDownloading) {
          break;
        }
      }
    } finally {
      final wasCancelled =
          _downloadVisualState.value.isDownloading == false &&
          _downloadVisualState.value.layersCompleted <
              _downloadVisualState.value.layerCount;
      _downloadService?.dispose();
      _downloadService = null;
      _isDownloading = false;
      if (wasCancelled) {
        _downloadVisualState.value = _downloadVisualState.value.copyWith(
          isDownloading: false,
          currentLayerName: _downloadVisualState.value.currentLayerName,
          layersCompleted: _downloadVisualState.value.layerCount,
        );
      } else {
        clearDownloadVisuals();
      }
    }
  }

  Future<void> downloadRegion({
    required bool isSlovenian,
    required String urlTemplate,
    required LatLngBounds bounds,
    required int minZoom,
    required int maxZoom,
    Function(double progress)? onProgress,
  }) async {
    await downloadLayersForRegion(
      requests: [
        TileDownloadRequest(
          isSlovenian: isSlovenian,
          urlTemplate: urlTemplate,
          minZoom: minZoom,
          maxZoom: maxZoom,
        ),
      ],
      bounds: bounds,
      onProgress: onProgress,
    );
  }

  Future<void> cancelDownload() async {
    _downloadService?.cancel();
    _isDownloading = false;
    _ignoreDownloadEvents = true;
    clearDownloadVisuals();
  }

  Future<void> downloadForParcelBounds(LatLngBounds bounds) async {
    if (!_initialized || _isDownloading) return;

    const urlTemplate =
        'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
    const minZoom = 14;
    const maxZoom = 17;

    final tileCount = estimateTileCount(
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
    );

    if (tileCount > 500) {
      return;
    }

    await downloadRegion(
      isSlovenian: false,
      urlTemplate: urlTemplate,
      bounds: bounds,
      minZoom: minZoom,
      maxZoom: maxZoom,
    );
  }

  void clearDownloadVisuals() {
    _downloadVisualState.value = const TileDownloadVisualState();
  }

  TileDownloadRequest _normalizeDownloadRequest(TileDownloadRequest request) {
    final clampedMaxZoom = request.maxZoom.clamp(
      0,
      MapLayer.tileSourceMaxZoom.toInt(),
    );
    final clampedMinZoom = request.minZoom.clamp(0, clampedMaxZoom);

    return TileDownloadRequest(
      isSlovenian: request.isSlovenian,
      urlTemplate: request.urlTemplate,
      minZoom: clampedMinZoom,
      maxZoom: clampedMaxZoom,
      layerName: request.layerName,
    );
  }

  void _applyAggregateDownloadEvent(TileDownloadEvent event) {
    if (_ignoreDownloadEvents) {
      return;
    }
    final current = _downloadVisualState.value;

    if (event is TileDownloadStarted) {
      return;
    }

    if (event is TileDownloaded) {
      final overlays = [
        ...current.overlays,
        TileOverlay(
          north: event.north,
          south: event.south,
          east: event.east,
          west: event.west,
        ),
      ];
      final trimmed = overlays.length > 500
          ? overlays.sublist(overlays.length - 500)
          : overlays;
      _downloadVisualState.value = current.copyWith(
        downloaded: current.downloaded + 1,
        overlays: trimmed,
      );
      return;
    }

    if (event is TileBatchSkipped) {
      _downloadVisualState.value = current.copyWith(
        skipped: current.skipped + event.count,
      );
      return;
    }

    if (event is TileFailed) {
      _downloadVisualState.value = current.copyWith(failed: current.failed + 1);
      return;
    }

    if (event is TileDownloadComplete) {
      _downloadVisualState.value = current.copyWith(
        layersCompleted: current.layersCompleted + 1,
      );
      return;
    }

    if (event is TileDownloadCancelled) {
      _downloadVisualState.value = current.copyWith(isDownloading: false);
    }
  }
}

/// Wraps the built-in tile cache so the dev toggle can disable it at runtime.
/// When off, reads miss (network fetch) and writes are dropped.
/// The blank 256 px PNG the worker returns for a tile a layer does not cover
/// (EMPTY_TILE in worker/src/tiles.js).
final Uint8List workerEmptyTile = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAYAAABccqhmAAABFUlEQVR42u3BMQEAAADCoPVP7WsIoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAeAMBPAAB2ClDBAAAAABJRU5ErkJggg==',
);

/// Whether [bytes] start like a PNG, JPEG or WebP. A WMS error came back
/// as XML with status 200 and was cached as if it were a tile.
bool looksLikeImage(Uint8List bytes) {
  if (bytes.length < 4) return false;
  final png = bytes[0] == 0x89 && bytes[1] == 0x50;
  final jpeg = bytes[0] == 0xFF && bytes[1] == 0xD8;
  final webp = bytes[0] == 0x52 && bytes[1] == 0x49; // "RIFF"
  return png || jpeg || webp;
}

/// Whether [bytes] is the worker's blank tile.
bool isWorkerEmptyTile(Uint8List bytes) {
  if (bytes.length != workerEmptyTile.length) return false;
  for (var i = 0; i < bytes.length; i++) {
    if (bytes[i] != workerEmptyTile[i]) return false;
  }
  return true;
}

class _ToggleableCachingProvider implements MapCachingProvider {
  final MapCachingProvider Function() _delegate;
  _ToggleableCachingProvider(this._delegate);

  @override
  bool get isSupported => _delegate().isSupported;

  @override
  Future<CachedMapTile?> getTile(String url) async {
    if (!CacheSettings.instance.tileEnabled) return null;
    final tile = await _delegate().getTile(url);
    // The worker answers with a blank tile where a layer has nothing yet
    // (below its first zoom, before a layer existed). Don't keep showing it
    // for a year: fetch again, the layer may be served there now.
    if (tile != null &&
        (isWorkerEmptyTile(tile.bytes) || !looksLikeImage(tile.bytes))) {
      return null;
    }
    return tile;
  }

  @override
  Future<void> putTile({
    required String url,
    required CachedMapTileMetadata metadata,
    Uint8List? bytes,
  }) {
    if (!CacheSettings.instance.tileEnabled) return Future.value();
    return _delegate().putTile(url: url, metadata: metadata, bytes: bytes);
  }
}

class TileOverlay {
  final double north;
  final double south;
  final double east;
  final double west;

  const TileOverlay({
    required this.north,
    required this.south,
    required this.east,
    required this.west,
  });
}

class TileDownloadVisualState {
  final bool isDownloading;
  final int downloaded;
  final int skipped;
  final int failed;
  final int total;
  final int layerCount;
  final int layersCompleted;
  final String? currentLayerName;
  final List<TileOverlay> overlays;

  const TileDownloadVisualState({
    this.isDownloading = false,
    this.downloaded = 0,
    this.skipped = 0,
    this.failed = 0,
    this.total = 0,
    this.layerCount = 0,
    this.layersCompleted = 0,
    this.currentLayerName,
    this.overlays = const [],
  });

  double get percent {
    if (total == 0) return 0;
    return (downloaded + skipped + failed) / total;
  }

  TileDownloadVisualState copyWith({
    bool? isDownloading,
    int? downloaded,
    int? skipped,
    int? failed,
    int? total,
    int? layerCount,
    int? layersCompleted,
    String? currentLayerName,
    List<TileOverlay>? overlays,
  }) {
    return TileDownloadVisualState(
      isDownloading: isDownloading ?? this.isDownloading,
      downloaded: downloaded ?? this.downloaded,
      skipped: skipped ?? this.skipped,
      failed: failed ?? this.failed,
      total: total ?? this.total,
      layerCount: layerCount ?? this.layerCount,
      layersCompleted: layersCompleted ?? this.layersCompleted,
      currentLayerName: currentLayerName != null
          ? (currentLayerName.isEmpty ? null : currentLayerName)
          : this.currentLayerName,
      overlays: overlays ?? this.overlays,
    );
  }
}

class TileDownloadRequest {
  final bool isSlovenian;
  final String urlTemplate;
  final int minZoom;
  final int maxZoom;
  final String? layerName;

  const TileDownloadRequest({
    required this.isSlovenian,
    required this.urlTemplate,
    required this.minZoom,
    required this.maxZoom,
    this.layerName,
  });
}

/// Network tile provider that also fills `{bbox}`: direct WMS layers
/// ([MapLayer.isDirectWms]) turn each XYZ tile into a GetMap of its EPSG:3857
/// (`{bbox}`) or EPSG:4326 (`{bbox4326}`) bounding box. The URL equals [TileDownloadService.tileUrl], so offline
/// downloads hit the same cache entries.
class _WmsAwareTileProvider extends NetworkTileProvider {
  _WmsAwareTileProvider({
    super.headers,
    super.httpClient,
    super.cachingProvider,
  });

  @override
  ImageProvider getImageWithCancelLoadingSupport(
    TileCoordinates coordinates,
    TileLayer options,
    Future<void> cancelLoading,
  ) {
    final image = super.getImageWithCancelLoadingSupport(
      coordinates,
      options,
      cancelLoading,
    );
    return MapLayer.hasWhiteFringe(options.urlTemplate ?? '')
        ? OrthoEdgeImage(image)
        : image;
  }

  @override
  Map<String, String> generateReplacementMap(
    String urlTemplate,
    TileCoordinates coordinates,
    TileLayer options,
  ) {
    final map = super.generateReplacementMap(urlTemplate, coordinates, options);
    if (urlTemplate.contains('{bbox}')) {
      map['bbox'] = MapLayer.webMercatorTileBbox(
        coordinates.z,
        coordinates.x,
        coordinates.y,
      );
    }
    if (urlTemplate.contains('{bbox4326}')) {
      map['bbox4326'] = MapLayer.geographicTileBbox(
        coordinates.z,
        coordinates.x,
        coordinates.y,
      );
    }
    return map;
  }
}
