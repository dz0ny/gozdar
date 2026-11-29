import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gozdar/db/app_database.dart';
import 'package:gozdar/models/cut_entry.dart';
import 'package:gozdar/models/map_location.dart';
import 'package:gozdar/models/parcel.dart';
import 'package:gozdar/services/database_service.dart';
import 'package:latlong2/latlong.dart';

Parcel square({double woodCut = 0, int treesCut = 0}) => Parcel(
  name: 'A',
  woodCut: woodCut,
  treesCut: treesCut,
  polygon: const [
    LatLng(46, 14),
    LatLng(46.01, 14),
    LatLng(46.01, 14.01),
    LatLng(46, 14.01),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  final service = DatabaseService();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service.setDatabaseForTesting(db);
  });
  tearDown(() => service.resetForTesting());

  Future<Parcel> parcel(int id) async => (await service.getParcel(id))!;
  CutEntry entry(int parcelId, {int trees = 0, double volume = 0}) => CutEntry(
    parcelId: parcelId,
    createdAt: DateTime(2026, 11, 1),
    trees: trees,
    volume: volume,
  );

  test('totals follow add, edit and delete', () async {
    final id = await service.insertParcel(square());
    await service.addCutEntry(entry(id, trees: 3, volume: 2.5));
    await service.addCutEntry(entry(id, trees: 1));
    var p = await parcel(id);
    expect((p.treesCut, p.woodCut), (4, 2.5));

    final first = (await service.getCutEntries(id))
        .firstWhere((e) => e.volume > 0);
    await service.updateCutEntry(first.copyWith(trees: 5, volume: 1.0));
    p = await parcel(id);
    expect((p.treesCut, p.woodCut), (6, 1.0));

    await service.deleteCutEntry(first);
    p = await parcel(id);
    expect((p.treesCut, p.woodCut), (1, 0.0));
  });

  test('a parcel imported with totals gets one opening entry', () async {
    final id = await service.insertParcel(square(woodCut: 4, treesCut: 7));
    final entries = await service.getCutEntries(id);
    expect(entries, hasLength(1));
    expect((entries.single.trees, entries.single.volume), (7, 4.0));
    final p = await parcel(id);
    expect((p.treesCut, p.woodCut), (7, 4.0));
  });

  test('updateParcel cannot overwrite the totals', () async {
    final id = await service.insertParcel(square());
    final stale = await parcel(id);
    await service.addCutEntry(entry(id, trees: 2));
    await service.updateParcel(stale.copyWith(woodAllowance: 10));
    final p = await parcel(id);
    expect((p.treesCut, p.woodAllowance), (2, 10.0));
  });

  test('moveSecnjaToCut deletes the marks and records them', () async {
    final id = await service.insertParcel(square());
    for (var i = 0; i < 3; i++) {
      await service.insertLocation(
        MapLocation(
          name: 'Drevo',
          latitude: 46.005,
          longitude: 14.005,
          type: LocationType.secnja,
        ),
      );
    }
    final moved = await service.moveSecnjaToCut(id, note: 'iz sečnje');
    expect(moved, 3);
    expect(await service.getSecnjaByParcel(id), isEmpty);
    final e = (await service.getCutEntries(id)).single;
    expect((e.trees, e.note), (3, 'iz sečnje'));
    expect((await parcel(id)).treesCut, 3);
  });

  test('reset zeroes one kind and drops empty entries', () async {
    final id = await service.insertParcel(square());
    await service.addCutEntry(entry(id, trees: 2));
    await service.addCutEntry(entry(id, trees: 1, volume: 3));
    await service.resetCut(id, wood: false);
    final entries = await service.getCutEntries(id);
    expect(entries, hasLength(1));
    final p = await parcel(id);
    expect((p.treesCut, p.woodCut), (0, 3.0));
  });

  test('deleting a parcel deletes its history', () async {
    final id = await service.insertParcel(square());
    await service.addCutEntry(entry(id, trees: 2));
    await service.deleteParcelWithContents(id);
    expect(await service.getCutEntries(id), isEmpty);
  });
}
