import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';

import '../models/map_location.dart';
import '../models/parcel.dart';

part 'app_database.g.dart';

/// Id of the smallest parcel in [parcels] that contains [point], or null.
int? smallestParcelAt(Iterable<Parcel> parcels, LatLng point) {
  Parcel? best;
  for (final p in parcels) {
    if (!p.containsPoint(point)) continue;
    if (best == null || p.areaM2 < best.areaM2) best = p;
  }
  return best?.id;
}

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

@DataClassName('DbParcel')
class Parcels extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get polygonJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get cadastralMunicipality => integer().nullable()();
  TextColumn get parcelNumber => text().nullable()();
  TextColumn get owner => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get forestTypeIndex => integer().withDefault(const Constant(0))();
  RealColumn get woodAllowance => real().withDefault(const Constant(0.0))();
  RealColumn get woodCut => real().withDefault(const Constant(0.0))();
  IntColumn get treesCut => integer().withDefault(const Constant(0))();
  // Sečnja share link, set while the owner shares this parcel's marks.
  TextColumn get shareId => text().nullable()();
  TextColumn get shareEditToken => text().nullable()();
  TextColumn get shareHash => text().nullable()();
  DateTimeColumn get sharedAt => dateTime().nullable()();
  DateTimeColumn get shareExpiresAt => dateTime().nullable()();
}

@DataClassName('DbLogBatch')
class LogBatches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get owner => text().nullable()();
  TextColumn get notes => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get totalVolume => real()();
  IntColumn get logCount => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('DbLogEntry')
class LogEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get diameter => real().nullable()();
  RealColumn get length => real().nullable()();
  RealColumn get volume => real()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get species => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get batchId => integer().nullable().references(LogBatches, #id)();
  IntColumn get parcelId => integer().nullable().references(Parcels, #id)();
}

/// History of Posekano: one row per recorded felling. `parcels.woodCut` and
/// `parcels.treesCut` hold the sums, kept in step by DatabaseService.
@DataClassName('DbCutEntry')
class CutEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get parcelId => integer().references(Parcels, #id)();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get trees => integer().withDefault(const Constant(0))();
  RealColumn get volume => real().withDefault(const Constant(0.0))();
  TextColumn get note => text().nullable()();
}

@DataClassName('DbMapLocation')
class MapLocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  IntColumn get typeIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
  // Parcel that a sečnja mark belongs to.
  IntColumn get parcelId => integer().nullable().references(Parcels, #id)();
  // Share link a sečnja mark came from; null for marks made on this phone.
  TextColumn get sourceShareId => text().nullable()();
}

@DataClassName('DbImportedOverlay')
class ImportedOverlays extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get layerName => text()();
  TextColumn get geometryType => text()();
  TextColumn get geometryJson => text()();
  TextColumn get properties => text().nullable()();
  IntColumn get colorValue => integer()();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('DbHttpCacheEntry')
class HttpCache extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get urlHash => text().unique()();
  TextColumn get url => text()();
  TextColumn get responseBody => text()();
  IntColumn get statusCode => integer()();
  DateTimeColumn get cachedAt => dateTime()();
}

/// Answers of online lookups kept on the device, one row per answer.
/// [kind] names the source and its cache version (e.g. `hr_owners.v2`), so
/// bumping the version leaves the old rows to be deleted. [search] is folded
/// text (lowercase, no diacritics) to find answers by, e.g. owner names.
@DataClassName('DbLookupCacheEntry')
class LookupCache extends Table {
  TextColumn get kind => text()();
  TextColumn get cacheKey => text()();
  TextColumn get payload => text()();
  TextColumn get search => text().withDefault(const Constant(''))();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {kind, cacheKey};
}

@DataClassName('DbOfflineTileStyle')
class OfflineTileStyles extends Table {
  TextColumn get styleHash => text()();
  TextColumn get displayName => text()();
  TextColumn get urlTemplate => text()();
  TextColumn get regionJson => text().nullable()();
  IntColumn get tileCount => integer().withDefault(const Constant(0))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {styleHash};
}

@DataClassName('DbOfflineTileEntry')
class OfflineTileEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get styleHash =>
      text().references(OfflineTileStyles, #styleHash)();
  IntColumn get z => integer()();
  IntColumn get x => integer()();
  IntColumn get y => integer()();
  TextColumn get relativePath => text().nullable()();
  TextColumn get contentType => text().nullable()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {styleHash, z, x, y},
  ];
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(
  tables: [
    Parcels,
    LogBatches,
    LogEntries,
    MapLocations,
    ImportedOverlays,
    HttpCache,
    OfflineTileStyles,
    OfflineTileEntries,
    LookupCache,
    CutEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(offlineTileStyles);
        await m.createTable(offlineTileEntries);
      }
      if (from >= 2 && from < 3) {
        await m.addColumn(offlineTileEntries, offlineTileEntries.relativePath);
        await m.addColumn(offlineTileEntries, offlineTileEntries.contentType);
      }
      if (from < 4) {
        // Deleting a project used to leave its logs pointing at a missing
        // batch, hiding them everywhere. Return them to the working list.
        await repairOrphanedLogs();
      }
      if (from < 5) {
        await _addColumnIfMissing(m, mapLocations, mapLocations.parcelId);
        await _addColumnIfMissing(m, parcels, parcels.shareId);
        await _addColumnIfMissing(m, parcels, parcels.shareEditToken);
        await _addColumnIfMissing(m, parcels, parcels.shareHash);
        await _addColumnIfMissing(m, parcels, parcels.sharedAt);
        await _addColumnIfMissing(m, parcels, parcels.shareExpiresAt);
        await backfillSecnjaParcels();
      }
      if (from < 6) {
        // Received shares now import as parcels; the list of them is gone.
        await _addColumnIfMissing(m, mapLocations, mapLocations.sourceShareId);
        await customStatement('DROP TABLE IF EXISTS received_shares');
      }
      if (from < 7) {
        // Lookup caches move here from JSON files.
        await m.createTable(lookupCache);
      }
      if (from < 8) {
        await m.createTable(cutEntries);
        await backfillCutEntries();
      }
    },
  );

  /// Turns the Posekano totals kept before the history into one opening
  /// entry per parcel, dated when the parcel was added, so the history adds
  /// up to what the parcel shows.
  Future<void> backfillCutEntries() async {
    final rows =
        await (select(parcels)..where(
              (t) =>
                  t.woodCut.isBiggerThanValue(0) |
                  t.treesCut.isBiggerThanValue(0),
            ))
            .get();
    for (final p in rows) {
      final has = await (select(
        cutEntries,
      )..where((t) => t.parcelId.equals(p.id))).get();
      if (has.isNotEmpty) continue;
      await into(cutEntries).insert(
        CutEntriesCompanion.insert(
          parcelId: p.id,
          createdAt: p.createdAt,
          trees: Value(p.treesCut),
          volume: Value(p.woodCut),
        ),
      );
    }
  }

  /// Adds [column] unless the table has it already. A database that a
  /// failed upgrade left half done can then upgrade again.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn column,
  ) async {
    final info = await customSelect(
      'PRAGMA table_info("${table.actualTableName}")',
    ).get();
    if (info.any((r) => r.read<String>('name') == column.name)) return;
    await m.addColumn(table, column);
  }

  /// Links sečnja marks without a parcel to the saved parcel under them.
  /// When parcels overlap, the smallest parcel gets the mark.
  Future<void> backfillSecnjaParcels() async {
    final rows =
        await (select(mapLocations)..where(
              (t) =>
                  t.parcelId.isNull() &
                  t.typeIndex.equals(LocationType.secnja.index),
            ))
            .get();
    if (rows.isEmpty) return;
    final saved = (await select(parcels).get())
        .map((r) => Parcel(id: r.id, name: r.name, polygonJson: r.polygonJson))
        .toList();
    for (final row in rows) {
      final id = smallestParcelAt(saved, LatLng(row.latitude, row.longitude));
      if (id == null) continue;
      await (update(mapLocations)..where((t) => t.id.equals(row.id))).write(
        MapLocationsCompanion(parcelId: Value(id)),
      );
    }
  }

  /// Returns logs whose project no longer exists to the working list.
  Future<int> repairOrphanedLogs() {
    return customUpdate(
      'UPDATE log_entries SET batch_id = NULL '
      'WHERE batch_id IS NOT NULL '
      'AND batch_id NOT IN (SELECT id FROM log_batches)',
      updates: {logEntries},
      updateKind: UpdateKind.update,
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'gozdar',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
