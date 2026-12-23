import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/db/app_database.dart';
import 'package:gozdar/services/database_service.dart';
import 'package:gozdar/services/kataster_update_service.dart';
import 'package:gozdar/services/place_search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

const _masun = {
  'lat': '45.6292547',
  'lon': '14.3672231',
  'name': 'Mašun',
  'display_name': 'Mašun, Ilirska Bistrica, Slovenija',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(
    () => DatabaseService().setDatabaseForTesting(
      AppDatabase(NativeDatabase.memory()),
    ),
  );
  tearDown(() => DatabaseService().resetForTesting());

  final requests = <http.Request>[];
  setUp(requests.clear);

  PlaceSearchService service({
    int status = 200,
    String? endpoint,
    List<Object> results = const [_masun],
    Duration interval = Duration.zero,
  }) => PlaceSearchService(
    client: MockClient((r) async {
      requests.add(r);
      return http.Response.bytes(utf8.encode(jsonEncode(results)), status);
    }),
    endpoint: () async => endpoint,
    minInterval: interval,
  );

  test('asks Nominatim once and names the app', () async {
    final s = service();
    final hits = await s.search(' Mašun ', language: 'sl');
    await s.search('mašun', language: 'sl');

    expect(hits.single.title, 'Mašun');
    expect(hits.single.context, 'Ilirska Bistrica, Slovenija');
    expect(hits.single.point, const LatLng(45.6292547, 14.3672231));
    final r = requests.single;
    expect(r.url.host, 'nominatim.openstreetmap.org');
    expect(r.url.queryParameters['q'], 'Mašun');
    expect(r.url.queryParameters['countrycodes'], 'si,hr');
    expect(r.headers['User-Agent'], startsWith('Gozdar/'));
  });

  test('a stored answer, also an empty one, needs no request', () async {
    await service(results: const []).search('Nikjer', language: 'sl');
    await pumpEventQueue();
    expect(await service().search('Nikjer', language: 'sl'), isEmpty);
    expect(requests, hasLength(1));
  });

  test('a failure throws and is asked again', () async {
    final s = service(status: 429);
    await expectLater(s.search('Mašun', language: 'sl'), throwsException);
    await expectLater(s.search('Mašun', language: 'sl'), throwsException);
    expect(requests, hasLength(2));
  });

  test('requests keep their distance', () async {
    final s = service(interval: const Duration(milliseconds: 200));
    final watch = Stopwatch()..start();
    await Future.wait([
      s.search('Mašun', language: 'sl'),
      s.search('Snežnik', language: 'sl'),
    ]);
    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(190));
  });

  test('the manifest moves the search or switches it off', () async {
    await service(endpoint: 'https://osm.example/search')
        .search('Mašun', language: 'sl');
    expect(requests.single.url.host, 'osm.example');
    await expectLater(
      service(endpoint: '').search('Snežnik', language: 'sl'),
      throwsStateError,
    );
    expect(requests, hasLength(1));

    expect(
      KatasterManifest.fromJson({'place_search_url': ''}).placeSearchUrl,
      '',
    );
    expect(KatasterManifest.fromJson({}).placeSearchUrl, isNull);
  });

  test('a bare house number gets its street', () {
    final hit = PlaceSearchService.parse([
      {
        'lat': '45.8133860',
        'lon': '15.9742258',
        'name': '',
        'display_name': '10, Ilica, Zagreb, Hrvatska',
        'address': {'house_number': '10', 'road': 'Ilica'},
      },
      {'lat': 'x'},
    ]).single;
    expect(hit.title, 'Ilica 10');
    expect(hit.context, 'Zagreb, Hrvatska');
  });

  test('numbers alone are no place', () {
    expect(PlaceSearchService.canSearch('123/4'), isFalse);
    expect(PlaceSearchService.canSearch('12a'), isFalse);
    expect(PlaceSearchService.canSearch('Čez 3'), isTrue);
  });
}
