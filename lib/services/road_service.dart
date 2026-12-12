import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'lookup_cache_store.dart';

/// One section of a public road from the GURS infrastructure cadastre (KGI).
/// A road is cut into sections where its manager or source changes; they
/// share [number].
@immutable
class RoadSection {
  const RoadSection({
    required this.id,
    this.category,
    this.number,
    this.description,
    this.lengthM,
    this.sourceDate,
    this.source,
    this.managerName,
    this.managerAddress,
    this.region,
    this.lines = const [],
  });

  final String id;

  /// "javna pot", "lokalna cesta", "glavna mestna cesta", ...
  final String? category;

  /// Road or section number, e.g. "720041".
  final String? number;

  /// Register description, cut to 30 characters by GURS.
  final String? description;
  final double? lengthM;

  /// "10.08.2022", as the register writes it.
  final String? sourceDate;
  final String? source;
  final String? managerName;
  final String? managerAddress;

  /// Forest management region (GGO) of a forest road, e.g. "TOLMIN".
  final String? region;
  final List<List<LatLng>> lines;

  /// A forest road from the Forest Service register, not a public road.
  bool get isForest => category == 'gozdna cesta';

  factory RoadSection.fromJson(Map<String, dynamic> j) {
    final manager = j['manager'];
    return RoadSection(
      id: '${j['id'] ?? ''}',
      category: j['category'] as String?,
      number: j['number'] as String?,
      description: j['description'] as String?,
      lengthM: (j['lengthM'] as num?)?.toDouble(),
      sourceDate: j['sourceDate'] as String?,
      source: j['source'] as String?,
      managerName: manager is Map ? manager['name'] as String? : null,
      managerAddress: manager is Map ? manager['address'] as String? : null,
      region: j['region'] as String?,
      lines: _lines(j['geometry']),
    );
  }

  static List<List<LatLng>> _lines(Object? geometry) {
    if (geometry is! Map) return const [];
    final coords = geometry['coordinates'];
    List<LatLng> line(Object? pts) => [
      for (final p in (pts as List? ?? const []))
        if (p is List && p.length >= 2)
          LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble()),
    ];
    return switch (geometry['type']) {
      'LineString' => [line(coords)],
      'MultiLineString' => [for (final l in coords as List) line(l)],
      _ => const [],
    };
  }
}

/// A whole road: every section sharing one number.
@immutable
class Road {
  const Road(this.sections);

  final List<RoadSection> sections;

  RoadSection get first => sections.first;
  String? get number => first.number;
  String? get category => first.category;
  bool get isForest => first.isForest;

  /// Total length in metres, or null when no section knows its own.
  double? get lengthM {
    final known = sections.map((s) => s.lengthM).whereType<double>();
    return known.isEmpty ? null : known.fold<double>(0, (a, b) => a + b);
  }

  List<List<LatLng>> get lines => [for (final s in sections) ...s.lines];

  /// Distinct values of [pick] over the sections, in order.
  List<String> distinct(String? Function(RoadSection) pick) => [
    ...{
      for (final s in sections)
        if (pick(s)?.trim().isNotEmpty ?? false) pick(s)!.trim(),
    },
  ];
}

/// Public roads: the road under a point and every section of a road by its
/// number, from the worker's `/api/roads` (GURS KGI). Roads by number are
/// kept in the lookup cache; point lookups are not, they only name the road.
class RoadService {
  RoadService._({http.Client? client}) : _client = client ?? http.Client();

  static final RoadService instance = RoadService._();

  @visibleForTesting
  factory RoadService.forTest(http.Client client) =>
      RoadService._(client: client);

  static const _base = 'https://gozdar-proxy.dz0ny.workers.dev/api/roads';
  static const _timeout = Duration(seconds: 20);

  static final _store = LookupCacheStore('roads', version: 1);

  final http.Client _client;

  /// The road number in a search query: "JP 720041", "LC 214014",
  /// "cesta 720041". A bare number is a parcel number, so it needs the
  /// prefix.
  static String? numberInQuery(String query) {
    final m = RegExp(
      r'^\s*(?:jp|lc|lk|lz|lg|gc|zc|cesta|pot)\s*(\d{3,10})\s*$',
      caseSensitive: false,
    ).firstMatch(query);
    return m?.group(1);
  }

  /// The road nearest [point], within [toleranceM] metres; null when none.
  Future<RoadSection?> at(LatLng point, {double toleranceM = 25}) async {
    final uri = Uri.parse(
      '$_base/point?lat=${point.latitude}&lon=${point.longitude}'
      '&tol=${toleranceM.round()}',
    );
    final roads = await _get(uri);
    return roads.isEmpty ? null : RoadSection.fromJson(roads.first);
  }

  /// Every section of road [number]; null when there is no such road.
  Future<Road?> byNumber(String number) async {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;
    final cached = await _store.read(digits);
    final List<Map<String, dynamic>> rows;
    if (cached != null) {
      rows = (cached['roads'] as List).cast<Map<String, dynamic>>();
    } else {
      rows = await _get(Uri.parse('$_base/number/$digits'));
      if (rows.isNotEmpty) {
        await _store.write(digits, {'roads': rows}, search: digits);
      }
    }
    if (rows.isEmpty) return null;
    return Road([for (final r in rows) RoadSection.fromJson(r)]);
  }

  Future<List<Map<String, dynamic>>> _get(Uri uri) async {
    final res = await _client.get(uri).timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('roads ${res.statusCode}');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    final roads = body is Map ? body['roads'] : null;
    return [
      if (roads is List)
        for (final r in roads)
          if (r is Map<String, dynamic>) r,
    ];
  }
}
