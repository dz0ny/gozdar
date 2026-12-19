import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:latlong2/latlong.dart';
import 'package:gozdar/db/app_database.dart';
import 'package:gozdar/models/log_entry.dart';
import 'package:gozdar/models/map_location.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/providers/map_provider.dart';
import 'package:gozdar/providers/service_providers.dart';
import 'package:gozdar/services/database_service.dart';

/// Other screens write straight to the database and no longer tell the map
/// to reload; the map has to follow the database by itself.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ProviderContainer container;
  late MapNotifier provider;
  final service = DatabaseService();

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    service.setDatabaseForTesting(db);
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer(
      overrides: [databaseServiceProvider.overrideWithValue(service)],
    );
    provider = container.read(mapNotifierProvider.notifier);
    await provider.preferencesReady;
  });

  tearDown(() async {
    container.dispose();
    await service.resetForTesting();
  });

  /// Waits until [check] holds, for drift to re-run the watched query.
  Future<void> until(bool Function() check) async {
    for (var i = 0; i < 50 && !check(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(check(), isTrue);
  }

  test('camera saves write only position, zoom and rotation', () async {
    final prefs = await SharedPreferences.getInstance();
    await provider.loadPreferences();
    final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
    await prefs.setString('map_worker_url', 'custom');
    await provider.saveMapState(
      center: const LatLng(46, 14),
      zoom: 16.25,
      rotation: 30,
    );
    expect(prefs.getDouble('map_latitude'), 46);
    expect(prefs.getDouble('map_longitude'), 14);
    expect(prefs.getDouble('map_zoom'), 16.25);
    expect(prefs.getDouble('map_rotation'), 30);
    expect(prefs.getString('map_worker_url'), 'custom');
    expect(prefs.getKeys(), hasLength(before.length + 5));
    for (final entry in before.entries) {
      expect(prefs.get(entry.key), entry.value);
    }
  });

  const square = [
    LatLng(46.0, 14.0),
    LatLng(46.0, 14.001),
    LatLng(46.001, 14.001),
    LatLng(46.001, 14.0),
  ];

  test('a parcel saved elsewhere shows on the map', () async {
    expect(provider.parcels, isEmpty);
    await service.insertParcel(Parcel(name: 'Gozd', polygon: square));
    await until(() => provider.parcels.length == 1);
  });

  test('deleting a parcel with contents clears it from the map', () async {
    final id = await service.insertParcel(
      Parcel(name: 'Gozd', polygon: square),
    );
    await service.insertLocation(
      MapLocation(name: 'Smreka', latitude: 46.0005, longitude: 14.0005),
    );
    await service.insertLog(
      LogEntry(volume: 1, latitude: 46.0005, longitude: 14.0005),
    );
    await until(
      () =>
          provider.parcels.length == 1 &&
          provider.locations.length == 1 &&
          provider.geolocatedLogs.length == 1,
    );

    await service.deleteParcelWithContents(id);

    await until(
      () =>
          provider.parcels.isEmpty &&
          provider.locations.isEmpty &&
          provider.geolocatedLogs.isEmpty,
    );
  });

  test(
    'first watch events load existing rows without explicit reads',
    () async {
      container.dispose();
      await service.insertParcel(Parcel(name: 'Gozd', polygon: square));
      await service.insertLocation(
        MapLocation(name: 'Smreka', latitude: 46, longitude: 14),
      );
      await service.insertLog(LogEntry(volume: 1, latitude: 46));
      await service.insertLog(LogEntry(volume: 2, longitude: 14));
      await service.insertLog(LogEntry(volume: 3, latitude: 46, longitude: 14));
      container = ProviderContainer(
        overrides: [databaseServiceProvider.overrideWithValue(service)],
      );
      provider = container.read(mapNotifierProvider.notifier);
      await until(
        () =>
            provider.locations.length == 1 &&
            provider.parcels.length == 1 &&
            provider.geolocatedLogs.length == 1,
      );
      expect(provider.geolocatedLogs.single.volume, 3);
      await provider.loadGeolocatedLogs();
      expect(provider.geolocatedLogs.single.volume, 3);
      expect(await service.getAllLogs(), hasLength(3));
    },
  );

  test('only logs with a position reach the map', () async {
    await service.insertLog(LogEntry(volume: 1));
    await service.insertLog(
      LogEntry(volume: 2, latitude: 46.1, longitude: 14.1),
    );
    await until(() => provider.geolocatedLogs.length == 1);
    expect(provider.geolocatedLogs.single.volume, 2);
  });
}
