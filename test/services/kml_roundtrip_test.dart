import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/models/log_entry.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/services/kml_service.dart';
import 'package:latlong2/latlong.dart';

String exportLogs(List<LogEntry> logs) => KmlService.generateParcelKml(
  parcel: Parcel(
    name: 'Test',
    polygon: const [LatLng(46, 14), LatLng(46.01, 14), LatLng(46.01, 14.01)],
  ),
  logs: logs,
  secnja: [],
  locations: [],
);

void main() {
  test('all three logs survive with only two GPS points', () {
    final kml = exportLogs([
      LogEntry(volume: 1, latitude: 46, longitude: 14),
      LogEntry(volume: 2),
      LogEntry(volume: 3, latitude: 47, longitude: 15),
    ]);

    expect('<Point>'.allMatches(kml), hasLength(2));
    final logs = KmlService.importParcelWithData(kml)!.logs;
    expect(logs.map((log) => log.volume), [1, 2, 3]);
    expect(logs[1].latitude, isNull);
    expect(logs[1].longitude, isNull);
  });

  test('exact log values survive rounded display text and XML escaping', () {
    final original = LogEntry(
      species: 'Bukev',
      diameter: 32.5,
      length: 4.25,
      volume: 0.12345,
      notes: 'A < B & C\nDruga vrstica &lt;',
      createdAt: DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7),
    );
    final kml = exportLogs([original]);
    expect(kml, contains('<value>A &lt; B &amp; C\n'));
    final log = KmlService.importParcelWithData(kml)!.logs.single;
    expect(log.species, original.species);
    expect(log.diameter, original.diameter);
    expect(log.length, original.length);
    expect(log.volume, original.volume);
    expect(log.notes, original.notes);
    expect(log.createdAt, original.createdAt);
  });

  test('old KML uses the log description without ExtendedData', () {
    const kml = '''<kml><Document>
<Folder><name>Parcela</name><Placemark><name>Test</name>
<Polygon><outerBoundaryIs><LinearRing>
<coordinates>14,46,0 14,47,0 15,47,0 14,46,0</coordinates>
</LinearRing></outerBoundaryIs></Polygon></Placemark></Folder>
<Folder><name>Hlodovina (1)</name><Placemark>
<name>0.123 m³</name>
<description>Volumen: 0.1234 m³
Premer: 33 cm
Dolžina: 4.3 m
Opombe: A &amp; B</description>
<Point><coordinates>14,46,0</coordinates></Point>
</Placemark></Folder></Document></kml>''';

    final log = KmlService.importParcelWithData(kml)!.logs.single;
    expect(log.volume, 0.1234);
    expect(log.diameter, 33);
    expect(log.length, 4.3);
    expect(log.notes, 'A & B');
    expect(log.latitude, 46);
    expect(log.longitude, 14);
    expect(log.species, isNull);
  });
}
