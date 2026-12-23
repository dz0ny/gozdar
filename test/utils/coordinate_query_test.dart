import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/utils/coordinate_query.dart';

void main() {
  const lat = 46.0511, lon = 14.5051;

  for (final query in [
    '46.0511, 14.5051',
    '46.0511,14.5051',
    '46.0511 14.5051',
    ' (46.0511, 14.5051) ',
    '46,0511 14,5051',
    '46,0511, 14,5051',
    '46,0511,14,5051',
    '46.0511° N, 14.5051° E',
    '46.0511N 14.5051E',
    'N 46.0511 E 14.5051',
    'N46.0511, E14.5051',
    '14.5051 E, 46.0511 N',
    '46.0511° 14.5051°',
    '46 3.066, 14 30.306',
    '46 3.066 14 30.306',
    "46°03.066'N 14°30.306'E",
    '46°03\'03.96"N 14°30\'18.36"E',
    '46°03′03.96″N 14°30′18.36″E',
    "46° 3' 3,96'' N, 14° 30' 18,36'' E",
    '46 3 3.96 14 30 18.36',
    '46°3\'3.96" 14°30\'18.36"',
  ]) {
    test('reads $query', () {
      final p = parseCoordinates(query);
      expect(p, isNotNull);
      expect(p!.latitude, closeTo(lat, 1e-6));
      expect(p.longitude, closeTo(lon, 1e-6));
    });
  }

  test('reads the southern and western hemispheres', () {
    for (final q in ['-33.5, -70.25', '33.5S 70.25W', '33°30\'S 70°15\'W']) {
      final p = parseCoordinates(q)!;
      expect(p.latitude, closeTo(-33.5, 1e-9), reason: q);
      expect(p.longitude, closeTo(-70.25, 1e-9), reason: q);
    }
    expect(parseCoordinates('-0 30.6, 10.5')!.latitude, closeTo(-0.51, 1e-9));
  });

  for (final query in [
    '',
    '123',
    '123/4',
    '123-4',
    '1650 1000',
    '1650 100/2',
    '46 14',
    '46.0511',
    '46.0511,',
    '46,0511',
    '45.6a 14.5',
    'Poljska ulica 15',
    'Novak Babno',
    '1651',
    '95.1, 14.5',
    '46.1, 190.5',
    '46 61.5, 14 30.3',
    '46.1N 14.5N',
    '14.5E 46.1E',
    '46.5 30.2 14.5 30.3',
    '46.1.2 14.5',
  ]) {
    test('leaves "$query" to the other searches', () {
      expect(parseCoordinates(query), isNull);
    });
  }
}
