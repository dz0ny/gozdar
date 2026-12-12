import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/road_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

Map<String, dynamic> _section(String id, double length) => {
  'id': id,
  'category': 'javna pot',
  'number': '720041',
  'description': 'P.S.T., od Kmečke p. do p. Ro',
  'lengthM': length,
  'sourceDate': '10.08.2022',
  'source': 'geodetska izmera po zasutju',
  'manager': {
    'name': 'MESTNA OBČINA LJUBLJANA',
    'address': 'Mestni trg 1, Ljubljana, 1000 Ljubljana',
  },
  'geometry': {
    'type': 'LineString',
    'coordinates': [
      [14.467, 46.067],
      [14.468, 46.068],
    ],
  },
};

void main() {
  test('a road number needs its prefix', () {
    expect(RoadService.numberInQuery('JP 720041'), '720041');
    expect(RoadService.numberInQuery('jp720041'), '720041');
    expect(RoadService.numberInQuery(' LC 214014 '), '214014');
    expect(RoadService.numberInQuery('cesta 720041'), '720041');
    // A bare number or a parcel number is a parcel.
    expect(RoadService.numberInQuery('720041'), isNull);
    expect(RoadService.numberInQuery('123/4'), isNull);
    expect(RoadService.numberInQuery('JP'), isNull);
  });

  test('a road sums its sections', () async {
    Uri? asked;
    final service = RoadService.forTest(
      MockClient((req) async {
        asked = req.url;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'roads': [_section('1', 61.2), _section('2', 2055.59)],
            }),
          ),
          200,
        );
      }),
    );
    final road = await service.byNumber('JP 720041');
    expect(asked!.path, '/api/roads/number/720041');
    expect(road, isNotNull);
    expect(road!.number, '720041');
    expect(road.category, 'javna pot');
    expect(road.lengthM, closeTo(2116.79, 0.001));
    expect(road.distinct((s) => s.managerName), ['MESTNA OBČINA LJUBLJANA']);
    expect(road.lines, hasLength(2));
    expect(road.lines.first.first.latitude, 46.067);
    expect(road.lines.first.first.longitude, 14.467);
  });

  test('no road is null, a failure throws', () async {
    final empty = RoadService.forTest(
      MockClient((_) async => http.Response('{"roads":[]}', 200)),
    );
    expect(await empty.byNumber('999999'), isNull);
    final failing = RoadService.forTest(
      MockClient((_) async => http.Response('{}', 502)),
    );
    await expectLater(failing.at(const LatLng(46, 14)), throwsException);
  });
}
