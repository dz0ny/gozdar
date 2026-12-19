import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/services/cadastral_service.dart';
import 'package:gozdar/services/owner_lookup_service.dart';
import 'package:gozdar/services/parcel_lookup_service.dart';
import 'package:sqlite3/sqlite3.dart';

/// A `poly` blob (see [ParcelLookupService]) with one square ring.
Uint8List _square(double lon, double lat, double size) {
  final ring = [
    (lon, lat),
    (lon + size, lat),
    (lon + size, lat + size),
    (lon, lat + size),
  ];
  final data = ByteData(5 + 4 + ring.length * 8)
    ..setUint8(0, ParcelLookupService.blobVersion)
    ..setUint32(1, 1, Endian.little)
    ..setUint32(5, ring.length, Endian.little);
  var offset = 9;
  for (final (x, y) in ring) {
    data.setInt32(offset, (x * 1e7).round(), Endian.little);
    data.setInt32(offset + 4, (y * 1e7).round(), Endian.little);
    offset += 8;
  }
  return data.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUpAll(() {
    dir = Directory.systemTemp.createTempSync('renumbered-');

    final parcels = sqlite3.open('${dir.path}/parcels-test.sqlite');
    parcels.execute(
      'CREATE TABLE parcels (id INTEGER PRIMARY KEY, sifko INTEGER, '
      'parcela TEXT, area REAL, eid TEXT, poly BLOB, min_lon REAL, '
      'max_lon REAL, min_lat REAL, max_lat REAL)',
    );
    void parcel(int sifko, String parcela, double lon, double lat) {
      parcels.execute(
        'INSERT INTO parcels (sifko, parcela, area, eid, poly, min_lon, '
        'max_lon, min_lat, max_lat) VALUES (?, ?, 383.0, ?, ?, ?, ?, ?, ?)',
        [
          sifko,
          parcela,
          '$sifko-$parcela',
          _square(lon, lat, .001),
          lon,
          lon + .001,
          lat,
          lat + .001,
        ],
      );
    }

    parcel(2250, '24/6', 13.740, 46.163);
    parcel(2251, '7', 13.750, 46.163);
    parcels.close();
    ParcelLookupService.instance.openForTesting(
      '${dir.path}/parcels-test.sqlite',
    );

    // The owners database still knows 24/6 as 24/4.
    sqlite3.open('${dir.path}/owners.sqlite')
      ..execute(
        'CREATE TABLE owners(sifko INT, parcela TEXT, lastnik TEXT, '
        'naslov TEXT, imeko TEXT, obcina TEXT, min_lon REAL, max_lon REAL, '
        'min_lat REAL, max_lat REAL)',
      )
      ..execute(
        "INSERT INTO owners VALUES "
        "(2250,'24/4','NOVAK JANEZ',NULL,'MODREJCE',NULL,"
        "13.7402,13.7408,46.1632,46.1638),"
        // Lies where the cadastre has a parcel of another KO.
        "(2250,'99','NOVAK JANEZ',NULL,'MODREJCE',NULL,"
        "13.7502,13.7508,46.1632,46.1638),"
        "(2250,'5','NOVAK JANEZ',NULL,'MODREJCE',NULL,NULL,NULL,NULL,NULL)",
      )
      ..close();
    OwnerLookupService.instance.openForTesting('${dir.path}/owners.sqlite');
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  test('locationOf gives the centre of the owners bounding box', () {
    final at = OwnerLookupService.instance.locationOf(2250, '24/4')!;
    expect(at.lon, closeTo(13.7405, 1e-9));
    expect(at.lat, closeTo(46.1635, 1e-9));
    expect(OwnerLookupService.instance.locationOf(2250, '5'), isNull);
    expect(OwnerLookupService.instance.locationOf(2250, 'none'), isNull);
  });

  test('an old number opens the parcel that lies there now', () async {
    final parcel = await CadastralService().queryParcelByKoAndNumber(
      '2250',
      '24/4',
    );
    expect(parcel?.label, '24/6');
    expect(parcel?.nationalCadastralReference, '2250 24/6');
    expect(parcel?.polygon, isNotEmpty);
  });

  test('a parcel of another KO at that place is not offered', () async {
    expect(
      await CadastralService().queryParcelByKoAndNumber('2250', '99'),
      isNull,
    );
  });
}
