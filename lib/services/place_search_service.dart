import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'cache_settings.dart';
import 'kataster_update_service.dart';
import 'lookup_cache_store.dart';

/// A place or address OpenStreetMap knows.
class PlaceHit {
  const PlaceHit({
    required this.title,
    required this.context,
    required this.point,
  });

  /// "Mašun" or "Ilica 10".
  final String title;

  /// What lies around it, smallest first: "Ilirska Bistrica, Slovenija".
  final String context;
  final LatLng point;
}

/// Finds places and addresses in Slovenia and Croatia with Nominatim, the
/// OpenStreetMap search, asked straight from the device.
///
/// https://operations.osmfoundation.org/policies/nominatim/ sets the rules:
/// ask only when the user taps for it, never while they type; at most one
/// request a second; cache the answers; show the OpenStreetMap attribution;
/// be able to switch the service without an app update. The last is the
/// manifest's `place_search_url` (see [KatasterManifest.placeSearchUrl]).
class PlaceSearchService {
  PlaceSearchService({
    http.Client? client,
    Future<String?> Function()? endpoint,
    this.minInterval = const Duration(milliseconds: 1100),
  }) : _client = client ?? http.Client(),
       _endpoint = endpoint ?? _manifestEndpoint;

  static PlaceSearchService instance = PlaceSearchService();

  static const defaultUrl = 'https://nominatim.openstreetmap.org/search';
  static const attribution = '© OpenStreetMap contributors';

  static const _timeout = Duration(seconds: 15);
  static const _maxAge = Duration(days: 30);
  static const _keep = 500;

  static final _store = LookupCacheStore('osm_places', version: 1);

  final http.Client _client;
  final Future<String?> Function() _endpoint;

  /// Shortest time between two requests.
  final Duration minInterval;

  /// Answers of this session, also with the HTTP cache switched off.
  final _session = <String, List<PlaceHit>>{};
  Future<void> _turn = Future.value();

  static Future<String?> _manifestEndpoint() async =>
      (await KatasterUpdateService.instance.latestManifest())?.placeSearchUrl;

  /// Whether [query] could name a place: some letters, not only a number.
  static bool canSearch(String query) =>
      RegExp(r'\p{L}.*\p{L}.*\p{L}', unicode: true).hasMatch(query);

  /// Places named [query]; empty when there are none. [language] picks the
  /// language of the names. Throws when the service gives no answer.
  Future<List<PlaceHit>> search(
    String query, {
    required String language,
  }) async {
    final q = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    final key = '$language/${q.toLowerCase()}';
    final known = _session[key];
    if (known != null) return known;

    final useCache = CacheSettings.instance.httpEnabled;
    if (useCache) {
      final row = await _store.read(key);
      final at = row?['at'];
      final results = row?['results'];
      if (at is int && results is List) {
        final age = DateTime.now().millisecondsSinceEpoch - at;
        if (age < _maxAge.inMilliseconds) {
          return _session[key] = parse(results);
        }
      }
    }

    final configured = await _endpoint();
    final base = Uri.tryParse(configured ?? defaultUrl);
    if (base == null || base.scheme != 'https') {
      throw StateError('Place search is switched off');
    }
    final uri = base.replace(
      queryParameters: {
        ...base.queryParameters,
        'q': q,
        'format': 'jsonv2',
        'addressdetails': '1',
        'countrycodes': 'si,hr',
        'accept-language': language,
        'limit': '8',
      },
    );
    final results = await _oneAtATime(() async {
      final res = await _client
          .get(
            uri,
            headers: const {'User-Agent': 'Gozdar/1.0 (dev.dz0ny.gozdar)'},
          )
          .timeout(_timeout);
      if (res.statusCode != 200) {
        throw http.ClientException('HTTP ${res.statusCode}');
      }
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is! List) throw const FormatException('Not a result list');
      return body;
    });
    final hits = parse(results);
    if (useCache) {
      unawaited(
        _store
            .write(key, {
              'at': DateTime.now().millisecondsSinceEpoch,
              'results': results,
            })
            .then((_) => _store.keepNewest(_keep)),
      );
    }
    return _session[key] = hits;
  }

  /// Runs [request] after the ones before it, [minInterval] apart.
  Future<T> _oneAtATime<T>(Future<T> Function() request) {
    final answer = _turn.then((_) => request());
    _turn = answer
        .then<void>((_) {}, onError: (_) {})
        .then((_) => Future<void>.delayed(minInterval));
    return answer;
  }

  /// Reads a Nominatim `jsonv2` list; entries without a name or a point are
  /// left out.
  @visibleForTesting
  static List<PlaceHit> parse(List<dynamic> results) {
    final hits = <PlaceHit>[];
    for (final r in results) {
      if (r is! Map) continue;
      final lat = double.tryParse('${r['lat']}');
      final lon = double.tryParse('${r['lon']}');
      final parts = '${r['display_name'] ?? ''}'.split(', ');
      if (lat == null || lon == null || parts.first.isEmpty) continue;
      if (lat.abs() > 90 || lon.abs() > 180) continue;
      final address = r['address'];
      final number = address is Map ? address['house_number'] : null;
      final name = '${r['name'] ?? ''}';
      var title = name.isEmpty ? parts.first : name;
      var rest = parts.skip(1);
      // A bare house: "10, Ilica, …" reads "Ilica 10".
      if (name.isEmpty && number == parts.first && parts.length > 1) {
        title = '${parts[1]} $number';
        rest = parts.skip(2);
      }
      hits.add(
        PlaceHit(
          title: title,
          context: rest.join(', '),
          point: LatLng(lat, lon),
        ),
      );
    }
    return hits;
  }
}
