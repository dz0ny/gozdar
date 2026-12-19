import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/db/app_database.dart';
import 'package:gozdar/models/map_location.dart';

void main() {
  test('upgrading from schema v4 reaches the current schema', () async {
    final dir = await Directory.systemTemp.createTemp('gozdar-migration-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    // A v4 database: map_locations has no source_share_id yet (added in v6).
    final old = AppDatabase(NativeDatabase(file));
    await old.customStatement(
      'ALTER TABLE map_locations DROP COLUMN source_share_id',
    );
    const polygon =
        '[{"lat":46.0,"lng":14.0},{"lat":46.0,"lng":15.0},'
        '{"lat":47.0,"lng":15.0},{"lat":47.0,"lng":14.0}]';
    await old.customStatement(
      'INSERT INTO parcels (name, polygon_json, created_at) VALUES (?, ?, 0)',
      ['A', polygon],
    );
    await old.customStatement(
      'INSERT INTO map_locations (name, latitude, longitude, type_index, '
      'created_at) VALUES (?, 46.5, 14.5, ?, 0)',
      ['t', LocationType.secnja.index],
    );
    final cols = await old
        .customSelect('PRAGMA table_info("map_locations")')
        .get();
    expect(
      cols.map((r) => r.read<String>('name')),
      isNot(contains('source_share_id')),
    );
    await old.customStatement('PRAGMA user_version = 4');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final row = (await upgraded.select(upgraded.mapLocations).get()).single;
    expect(row.parcelId, isNotNull);
    expect(row.sourceShareId, isNull);
  });
}
