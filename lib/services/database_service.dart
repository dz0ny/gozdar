import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../db/app_database.dart';
import '../models/cut_entry.dart';
import '../models/log_batch.dart';
import '../models/log_entry.dart';
import '../models/map_location.dart';
import '../models/parcel.dart';
import '../models/imported_overlay.dart';

// ---------------------------------------------------------------------------
// Conversion helpers: drift row → app model
// ---------------------------------------------------------------------------

Parcel _parcelFromDb(DbParcel r) => Parcel(
  id: r.id,
  name: r.name,
  polygonJson: r.polygonJson,
  createdAt: r.createdAt,
  cadastralMunicipality: r.cadastralMunicipality,
  parcelNumber: r.parcelNumber,
  owner: r.owner,
  notes: r.notes,
  forestType: ForestType.values[r.forestTypeIndex],
  woodAllowance: r.woodAllowance,
  woodCut: r.woodCut,
  treesCut: r.treesCut,
  shareId: r.shareId,
  shareEditToken: r.shareEditToken,
  shareHash: r.shareHash,
  sharedAt: r.sharedAt,
  shareExpiresAt: r.shareExpiresAt,
);

LogEntry _logFromDb(DbLogEntry r) => LogEntry(
  id: r.id,
  diameter: r.diameter,
  length: r.length,
  volume: r.volume,
  latitude: r.latitude,
  longitude: r.longitude,
  notes: r.notes,
  species: r.species,
  createdAt: r.createdAt,
  batchId: r.batchId,
  parcelId: r.parcelId,
);

LogBatch _batchFromDb(DbLogBatch r) => LogBatch(
  id: r.id,
  name: r.owner,
  notes: r.notes,
  latitude: r.latitude,
  longitude: r.longitude,
  totalVolume: r.totalVolume,
  logCount: r.logCount,
  createdAt: r.createdAt,
);

MapLocation _locationFromDb(DbMapLocation r) => MapLocation(
  id: r.id,
  name: r.name,
  latitude: r.latitude,
  longitude: r.longitude,
  type: LocationType.values[r.typeIndex],
  createdAt: r.createdAt,
  parcelId: r.parcelId,
  sourceShareId: r.sourceShareId,
);

ImportedOverlay _overlayFromDb(DbImportedOverlay r) => ImportedOverlay(
  id: r.id,
  name: r.name,
  layerName: r.layerName,
  geometryType: r.geometryType,
  geometryJson: r.geometryJson,
  properties: r.properties,
  colorValue: r.colorValue,
  visible: r.visible,
  createdAt: r.createdAt,
);

// ---------------------------------------------------------------------------
// Conversion helpers: app model → drift companion
// ---------------------------------------------------------------------------

ParcelsCompanion _parcelToCompanion(Parcel p) => ParcelsCompanion(
  id: p.id == 0 ? const Value.absent() : Value(p.id),
  name: Value(p.name),
  polygonJson: Value(p.polygonJson),
  createdAt: Value(p.createdAt),
  cadastralMunicipality: Value(p.cadastralMunicipality),
  parcelNumber: Value(p.parcelNumber),
  owner: Value(p.owner),
  notes: Value(p.notes),
  forestTypeIndex: Value(p.forestTypeIndex),
  woodAllowance: Value(p.woodAllowance),
  woodCut: Value(p.woodCut),
  treesCut: Value(p.treesCut),
  shareId: Value(p.shareId),
  shareEditToken: Value(p.shareEditToken),
  shareHash: Value(p.shareHash),
  sharedAt: Value(p.sharedAt),
  shareExpiresAt: Value(p.shareExpiresAt),
);

LogEntriesCompanion _logToCompanion(LogEntry e) => LogEntriesCompanion(
  id: e.id == 0 ? const Value.absent() : Value(e.id),
  diameter: Value(e.diameter),
  length: Value(e.length),
  volume: Value(e.volume),
  latitude: Value(e.latitude),
  longitude: Value(e.longitude),
  notes: Value(e.notes),
  species: Value(e.species),
  createdAt: Value(e.createdAt),
  batchId: Value(e.batchId),
  parcelId: Value(e.parcelId),
);

LogBatchesCompanion _batchToCompanion(LogBatch b) => LogBatchesCompanion(
  id: b.id == 0 ? const Value.absent() : Value(b.id),
  owner: Value(b.name),
  notes: Value(b.notes),
  latitude: Value(b.latitude),
  longitude: Value(b.longitude),
  totalVolume: Value(b.totalVolume),
  logCount: Value(b.logCount),
  createdAt: Value(b.createdAt),
);

MapLocationsCompanion _locationToCompanion(MapLocation l) =>
    MapLocationsCompanion(
      id: l.id == 0 ? const Value.absent() : Value(l.id),
      name: Value(l.name),
      latitude: Value(l.latitude),
      longitude: Value(l.longitude),
      typeIndex: Value(l.typeIndex),
      createdAt: Value(l.createdAt),
      parcelId: Value(l.parcelId),
      sourceShareId: Value(l.sourceShareId),
    );

ImportedOverlaysCompanion _overlayToCompanion(ImportedOverlay o) =>
    ImportedOverlaysCompanion(
      id: o.id == 0 ? const Value.absent() : Value(o.id),
      name: Value(o.name),
      layerName: Value(o.layerName),
      geometryType: Value(o.geometryType),
      geometryJson: Value(o.geometryJson),
      properties: Value(o.properties),
      colorValue: Value(o.colorValue),
      visible: Value(o.visible),
      createdAt: Value(o.createdAt),
    );

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static AppDatabase? _db;

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  AppDatabase get db {
    if (_db == null) {
      throw StateError(
        'DatabaseService not initialized. Call initialize() first.',
      );
    }
    return _db!;
  }

  /// Whether [initialize] (or a test database) has opened [db].
  bool get isInitialized => _db != null;

  Future<void> initialize() async {
    if (_db != null) return;
    _db = AppDatabase();
  }

  @visibleForTesting
  void setDatabaseForTesting(AppDatabase database) {
    _db = database;
  }

  @visibleForTesting
  Future<void> resetForTesting() async {
    await _db?.close();
    _db = null;
  }

  // ==================== LOG OPERATIONS ====================

  Future<int> insertLog(LogEntry log) async {
    if (log.latitude != null && log.longitude != null && log.parcelId == null) {
      final parcel = await findContainingParcel(log.latitude!, log.longitude!);
      if (parcel != null) log = log.copyWith(parcelId: parcel.id);
    }
    return db.into(db.logEntries).insert(_logToCompanion(log));
  }

  Future<void> updateLog(LogEntry log) async {
    await db.update(db.logEntries).replace(_logToCompanion(log));
  }

  Future<void> deleteLog(int id) async {
    await (db.delete(db.logEntries)..where((t) => t.id.equals(id))).go();
  }

  /// Deletes the logs on the working list. Logs saved into a project stay.
  Future<int> deleteAllLogs() async {
    return (db.delete(db.logEntries)..where((t) => t.batchId.isNull())).go();
  }

  SimpleSelectStatement<$LogEntriesTable, DbLogEntry> _allLogsQuery() =>
      db.select(db.logEntries)..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);

  Future<List<LogEntry>> getAllLogs() async {
    final rows = await _allLogsQuery().get();
    return rows.map(_logFromDb).toList();
  }

  SimpleSelectStatement<$LogEntriesTable, DbLogEntry> _geolocatedLogsQuery() =>
      _allLogsQuery()
        ..where((t) => t.latitude.isNotNull() & t.longitude.isNotNull());

  Future<List<LogEntry>> getGeolocatedLogs() async {
    final rows = await _geolocatedLogsQuery().get();
    return rows.map(_logFromDb).toList();
  }

  Stream<List<LogEntry>> watchGeolocatedLogs() => _geolocatedLogsQuery()
      .watch()
      .map((rows) => rows.map(_logFromDb).toList());

  Future<double> getTotalVolume() async {
    final rows = await (db.select(
      db.logEntries,
    )..where((t) => t.batchId.isNull())).get();
    return rows.fold<double>(0.0, (sum, r) => sum + r.volume);
  }

  Future<List<LogEntry>> getUnassignedLogs() async {
    final rows =
        await (db.select(db.logEntries)
              ..where((t) => t.batchId.isNull())
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_logFromDb).toList();
  }

  Future<List<LogEntry>> getLogsByBatch(int batchId) async {
    final rows =
        await (db.select(db.logEntries)
              ..where((t) => t.batchId.equals(batchId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_logFromDb).toList();
  }

  Future<void> assignLogToBatch(int logId, int batchId) async {
    await (db.update(db.logEntries)..where((t) => t.id.equals(logId))).write(
      LogEntriesCompanion(batchId: Value(batchId)),
    );
  }

  Future<void> unassignLogFromBatch(int logId) async {
    await (db.update(db.logEntries)..where((t) => t.id.equals(logId))).write(
      const LogEntriesCompanion(batchId: Value(null)),
    );
  }

  Future<double> getBatchTotalVolume(int batchId) async {
    final rows = await (db.select(
      db.logEntries,
    )..where((t) => t.batchId.equals(batchId))).get();
    return rows.fold<double>(0.0, (sum, r) => sum + r.volume);
  }

  Future<int> getBatchLogCount(int batchId) async {
    return db.logEntries
        .count(where: (t) => t.batchId.equals(batchId))
        .getSingle();
  }

  Future<List<LogEntry>> getLogsByParcel(int parcelId) async {
    final rows =
        await (db.select(db.logEntries)
              ..where((t) => t.parcelId.equals(parcelId))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_logFromDb).toList();
  }

  Future<double> getParcelTotalVolume(int parcelId) async {
    final rows = await (db.select(
      db.logEntries,
    )..where((t) => t.parcelId.equals(parcelId))).get();
    return rows.fold<double>(0.0, (sum, r) => sum + r.volume);
  }

  Future<int> getParcelLogCount(int parcelId) async {
    return db.logEntries
        .count(where: (t) => t.parcelId.equals(parcelId))
        .getSingle();
  }

  Future<void> assignLogToParcel(int logId, int parcelId) async {
    await (db.update(db.logEntries)..where((t) => t.id.equals(logId))).write(
      LogEntriesCompanion(parcelId: Value(parcelId)),
    );
  }

  Future<void> unassignLogFromParcel(int logId) async {
    await (db.update(db.logEntries)..where((t) => t.id.equals(logId))).write(
      const LogEntriesCompanion(parcelId: Value(null)),
    );
  }

  Future<Parcel?> findContainingParcel(
    double latitude,
    double longitude,
  ) async {
    final parcels = await getAllParcels();
    final point = LatLng(latitude, longitude);
    for (final parcel in parcels) {
      if (parcel.containsPoint(point)) return parcel;
    }
    return null;
  }

  // ==================== LOG BATCH OPERATIONS ====================

  Future<int> insertLogBatch(LogBatch batch) async {
    return db.into(db.logBatches).insert(_batchToCompanion(batch));
  }

  Future<void> saveBatch(LogBatch batch, Iterable<int> logIds) {
    return db.transaction(() async {
      final batchId = await insertLogBatch(batch);
      for (final id in logIds) {
        final updated =
            await (db.update(db.logEntries)
                  ..where((t) => t.id.equals(id) & t.batchId.isNull()))
                .write(LogEntriesCompanion(batchId: Value(batchId)));
        if (updated != 1) throw StateError('Log $id is unavailable');
      }
    });
  }

  Future<void> updateLogBatch(LogBatch batch) async {
    await db.update(db.logBatches).replace(_batchToCompanion(batch));
  }

  /// Deletes a project and returns its logs to the working list.
  Future<void> deleteLogBatch(int id) async {
    await db.transaction(() async {
      await (db.update(db.logEntries)..where((t) => t.batchId.equals(id)))
          .write(const LogEntriesCompanion(batchId: Value(null)));
      await (db.delete(db.logBatches)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<List<LogBatch>> getAllLogBatches() async {
    final rows =
        await (db.select(db.logBatches)..orderBy([
              (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
            ]))
            .get();
    return rows.map(_batchFromDb).toList();
  }

  // ==================== LOCATION OPERATIONS ====================

  /// Saves [location]. A sečnja mark without a parcel gets the saved parcel
  /// under it.
  Future<int> insertLocation(MapLocation location) async {
    if (location.isSecnja && location.parcelId == null) {
      location.parcelId = await parcelIdAt(
        LatLng(location.latitude, location.longitude),
      );
    }
    return db.into(db.mapLocations).insert(_locationToCompanion(location));
  }

  /// Id of the saved parcel that contains [point]. The smallest parcel wins
  /// when parcels overlap.
  Future<int?> parcelIdAt(LatLng point) async =>
      smallestParcelAt(await getAllParcels(), point);

  /// Sečnja marks of one parcel, oldest first.
  Future<List<MapLocation>> getSecnjaByParcel(int parcelId) async {
    final rows =
        await (db.select(db.mapLocations)
              ..where(
                (t) =>
                    t.parcelId.equals(parcelId) &
                    t.typeIndex.equals(LocationType.secnja.index),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
            .get();
    return rows.map(_locationFromDb).toList();
  }

  /// Number of sečnja marks per parcel id. Parcels without marks are absent.
  Future<Map<int, int>> getSecnjaCountsByParcel() async {
    final count = db.mapLocations.id.count();
    final rows =
        await (db.selectOnly(db.mapLocations)
              ..addColumns([db.mapLocations.parcelId, count])
              ..where(
                db.mapLocations.parcelId.isNotNull() &
                    db.mapLocations.typeIndex.equals(LocationType.secnja.index),
              )
              ..groupBy([db.mapLocations.parcelId]))
            .get();
    return {
      for (final r in rows) r.read(db.mapLocations.parcelId)!: r.read(count)!,
    };
  }

  /// Parcels holding sečnja marks that came from someone else's link.
  Future<Set<int>> getImportedSecnjaParcelIds() async {
    final rows =
        await (db.selectOnly(db.mapLocations, distinct: true)
              ..addColumns([db.mapLocations.parcelId])
              ..where(
                db.mapLocations.parcelId.isNotNull() &
                    db.mapLocations.sourceShareId.isNotNull() &
                    db.mapLocations.typeIndex.equals(LocationType.secnja.index),
              ))
            .get();
    return {for (final r in rows) r.read(db.mapLocations.parcelId)!};
  }

  Future<int> countSecnjaWithoutParcel() async {
    final count = db.mapLocations.id.count();
    final row =
        await (db.selectOnly(db.mapLocations)
              ..addColumns([count])
              ..where(
                db.mapLocations.parcelId.isNull() &
                    db.mapLocations.typeIndex.equals(LocationType.secnja.index),
              ))
            .getSingle();
    return row.read(count)!;
  }

  Future<void> updateLocation(MapLocation location) async {
    await db.update(db.mapLocations).replace(_locationToCompanion(location));
  }

  Future<void> deleteLocation(int id) async {
    await (db.delete(db.mapLocations)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateLocationName(int id, String name) async {
    await (db.update(db.mapLocations)..where((t) => t.id.equals(id))).write(
      MapLocationsCompanion(name: Value(name)),
    );
  }

  SimpleSelectStatement<$MapLocationsTable, DbMapLocation>
  _allLocationsQuery() => db.select(db.mapLocations)
    ..orderBy([
      (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
    ]);

  Future<List<MapLocation>> getAllLocations() async {
    final rows = await _allLocationsQuery().get();
    return rows.map(_locationFromDb).toList();
  }

  /// All locations, newest first, emitted again after every change to them.
  Stream<List<MapLocation>> watchAllLocations() => _allLocationsQuery()
      .watch()
      .map((rows) => rows.map(_locationFromDb).toList());

  // ==================== RECEIVED SHARES ====================

  /// Deletes the sečnja marks that came from the share link [shareId].
  /// Share links that brought marks to this phone.
  Future<List<String>> importedShareIds() async {
    final query = db.selectOnly(db.mapLocations, distinct: true)
      ..addColumns([db.mapLocations.sourceShareId])
      ..where(db.mapLocations.sourceShareId.isNotNull());
    return [
      for (final row in await query.get())
        row.read(db.mapLocations.sourceShareId)!,
    ];
  }

  /// Marks that the share link [shareId] brought.
  Future<List<MapLocation>> getSecnjaFromShare(String shareId) async {
    final rows = await (db.select(
      db.mapLocations,
    )..where((t) => t.sourceShareId.equals(shareId))).get();
    return rows.map(_locationFromDb).toList();
  }

  Future<void> replaceSecnjaFromShare(
    String shareId,
    int parcelId,
    List<MapLocation> marks,
  ) {
    return db.transaction(() async {
      await deleteSecnjaFromShare(shareId);
      final have = await getSecnjaByParcel(parcelId);
      for (final mark in marks) {
        // A forwarded link can bring trees this phone already has.
        final known = have.any(
          (m) =>
              (m.latitude - mark.latitude).abs() < 1e-6 &&
              (m.longitude - mark.longitude).abs() < 1e-6,
        );
        if (!known) await insertLocation(mark);
      }
    });
  }

  Future<int> deleteSecnjaFromShare(String shareId) {
    return (db.delete(
      db.mapLocations,
    )..where((t) => t.sourceShareId.equals(shareId))).go();
  }

  /// A saved parcel without a k.o. whose name is [name].
  Future<Parcel?> findParcelByName(String name) async {
    final row =
        await (db.select(db.parcels)
              ..where(
                (t) => t.name.equals(name) & t.cadastralMunicipality.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _parcelFromDb(row);
  }

  // ==================== PARCEL OPERATIONS ====================

  Future<Parcel?> findParcelByKoAndNumber(
    int? koNumber,
    String? parcelNumber,
  ) async {
    if (koNumber == null || parcelNumber == null) return null;
    final row =
        await (db.select(db.parcels)..where(
              (t) =>
                  t.cadastralMunicipality.equals(koNumber) &
                  t.parcelNumber.equals(parcelNumber),
            ))
            .getSingleOrNull();
    return row == null ? null : _parcelFromDb(row);
  }

  Future<void> importParcelWithData(
    Parcel parcel,
    List<LogEntry> logs,
    List<MapLocation> secnja,
    List<MapLocation> locations,
  ) {
    return db.transaction(() async {
      final parcelId = await insertParcel(parcel);
      for (final log in logs) {
        await insertLog(log.copyWith(parcelId: parcelId));
      }
      for (final mark in secnja) {
        await insertLocation(mark.copyWith(parcelId: parcelId));
      }
      for (final location in locations) {
        await insertLocation(location);
      }
    });
  }

  /// Saves [parcel] and links the sečnja marks without a parcel under it.
  Future<int> insertParcel(Parcel parcel) async {
    final id = await db.into(db.parcels).insert(_parcelToCompanion(parcel));
    // A parcel that arrives with totals (KML import) gets them as history.
    await db.backfillCutEntries();
    await db.backfillSecnjaParcels();
    return id;
  }

  // -------------------------------------------------------------------------
  // Posekano history
  // -------------------------------------------------------------------------

  CutEntry _cutFromDb(DbCutEntry r) => CutEntry(
    id: r.id,
    parcelId: r.parcelId,
    createdAt: r.createdAt,
    trees: r.trees,
    volume: r.volume,
    note: r.note,
  );

  /// Entries of [parcelId], newest first.
  Future<List<CutEntry>> getCutEntries(int parcelId) async {
    final rows =
        await (db.select(db.cutEntries)
              ..where((t) => t.parcelId.equals(parcelId))
              ..orderBy([
                (t) => OrderingTerm.desc(t.createdAt),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    return rows.map(_cutFromDb).toList();
  }

  /// Sets the parcel's Posekano totals to the sum of its entries.
  Future<void> _recomputeCut(int parcelId) async {
    final trees = db.cutEntries.trees.sum();
    final volume = db.cutEntries.volume.sum();
    final row =
        await (db.selectOnly(db.cutEntries)
              ..addColumns([trees, volume])
              ..where(db.cutEntries.parcelId.equals(parcelId)))
            .getSingle();
    await (db.update(db.parcels)..where((t) => t.id.equals(parcelId))).write(
      ParcelsCompanion(
        treesCut: Value(row.read(trees) ?? 0),
        woodCut: Value(row.read(volume) ?? 0),
      ),
    );
  }

  Future<void> addCutEntry(CutEntry e) => db.transaction(() async {
    await db
        .into(db.cutEntries)
        .insert(
          CutEntriesCompanion.insert(
            parcelId: e.parcelId,
            createdAt: e.createdAt,
            trees: Value(e.trees),
            volume: Value(e.volume),
            note: Value(e.note),
          ),
        );
    await _recomputeCut(e.parcelId);
  });

  Future<void> updateCutEntry(CutEntry e) => db.transaction(() async {
    await (db.update(db.cutEntries)..where((t) => t.id.equals(e.id))).write(
      CutEntriesCompanion(
        createdAt: Value(e.createdAt),
        trees: Value(e.trees),
        volume: Value(e.volume),
        note: Value(e.note),
      ),
    );
    await _recomputeCut(e.parcelId);
  });

  Future<void> deleteCutEntry(CutEntry e) => db.transaction(() async {
    await (db.delete(db.cutEntries)..where((t) => t.id.equals(e.id))).go();
    await _recomputeCut(e.parcelId);
  });

  /// Zeroes the m³ ([wood]) or the trees of every entry of [parcelId] and
  /// drops entries left empty: the old reset buttons, kept as history.
  Future<void> resetCut(int parcelId, {required bool wood}) =>
      db.transaction(() async {
        await (db.update(
          db.cutEntries,
        )..where((t) => t.parcelId.equals(parcelId))).write(
          wood
              ? const CutEntriesCompanion(volume: Value(0))
              : const CutEntriesCompanion(trees: Value(0)),
        );
        await (db.delete(db.cutEntries)..where(
              (t) =>
                  t.parcelId.equals(parcelId) &
                  t.trees.equals(0) &
                  t.volume.equals(0),
            ))
            .go();
        await _recomputeCut(parcelId);
      });

  /// The marked trees of [parcelId] are felled: deletes its sečnja marks and
  /// records them as one entry, all or nothing. Returns how many moved.
  Future<int> moveSecnjaToCut(int parcelId, {String? note}) =>
      db.transaction(() async {
        final moved =
            await (db.delete(db.mapLocations)..where(
                  (t) =>
                      t.parcelId.equals(parcelId) &
                      t.typeIndex.equals(LocationType.secnja.index),
                ))
                .go();
        if (moved == 0) return 0;
        await db
            .into(db.cutEntries)
            .insert(
              CutEntriesCompanion.insert(
                parcelId: parcelId,
                createdAt: DateTime.now(),
                trees: Value(moved),
                note: Value(note),
              ),
            );
        await _recomputeCut(parcelId);
        return moved;
      });

  /// Saves [parcel]. A larger polygon can cover marks without a parcel, so
  /// these get linked too.
  /// Saves [parcel]. Its Posekano totals are left alone: they follow the
  /// history (addCutEntry and friends), so a stale copy cannot undo them.
  Future<void> updateParcel(Parcel parcel) async {
    await (db.update(db.parcels)..where((t) => t.id.equals(parcel.id))).write(
      _parcelToCompanion(
        parcel,
      ).copyWith(woodCut: const Value.absent(), treesCut: const Value.absent()),
    );
    await db.backfillSecnjaParcels();
  }

  Future<Parcel?> getParcel(int id) async {
    final row = await (db.select(
      db.parcels,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _parcelFromDb(row);
  }

  Future<void> saveParcelShare(
    int parcelId, {
    required String shareId,
    required String editToken,
    required String hash,
    required DateTime sharedAt,
    required DateTime expiresAt,
  }) async {
    await (db.update(db.parcels)..where((t) => t.id.equals(parcelId))).write(
      ParcelsCompanion(
        shareId: Value(shareId),
        shareEditToken: Value(editToken),
        shareHash: Value(hash),
        sharedAt: Value(sharedAt),
        shareExpiresAt: Value(expiresAt),
      ),
    );
  }

  Future<void> clearParcelShare(int parcelId) async {
    await (db.update(db.parcels)..where((t) => t.id.equals(parcelId))).write(
      const ParcelsCompanion(
        shareId: Value(null),
        shareEditToken: Value(null),
        shareHash: Value(null),
        sharedAt: Value(null),
        shareExpiresAt: Value(null),
      ),
    );
  }

  Future<void> deleteParcel(int id) => db.transaction(() async {
    await (db.delete(db.cutEntries)..where((t) => t.parcelId.equals(id))).go();
    await (db.delete(db.parcels)..where((t) => t.id.equals(id))).go();
  });

  /// Deletes the parcel, its logs and the locations on it, all or nothing.
  Future<Map<String, int>> deleteParcelWithContents(int id) {
    return db.transaction(() async {
      final row = await (db.select(
        db.parcels,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (row == null) return {'logs': 0, 'locations': 0};
      final parcel = _parcelFromDb(row);

      final entries = db.logEntries;
      final batches = db.selectOnly(entries, distinct: true)
        ..addColumns([entries.batchId])
        ..where(entries.parcelId.equals(id) & entries.batchId.isNotNull());
      final batchIds = await batches.map((r) => r.read(entries.batchId)!).get();

      final logsDeleted = await (db.delete(
        db.logEntries,
      )..where((t) => t.parcelId.equals(id))).go();

      for (final batchId in batchIds) {
        await (db.update(
          db.logBatches,
        )..where((t) => t.id.equals(batchId))).write(
          LogBatchesCompanion(
            logCount: Value(await getBatchLogCount(batchId)),
            totalVolume: Value(await getBatchTotalVolume(batchId)),
          ),
        );
      }

      final locationIds = [
        for (final loc in await getAllLocations())
          if (loc.parcelId == id ||
              (loc.parcelId == null &&
                  parcel.containsPoint(LatLng(loc.latitude, loc.longitude))))
            loc.id,
      ];
      final locationsDeleted = locationIds.isEmpty
          ? 0
          : await (db.delete(
              db.mapLocations,
            )..where((t) => t.id.isIn(locationIds))).go();

      await (db.delete(
        db.cutEntries,
      )..where((t) => t.parcelId.equals(id))).go();
      await (db.delete(db.parcels)..where((t) => t.id.equals(id))).go();
      return {'logs': logsDeleted, 'locations': locationsDeleted};
    });
  }

  SimpleSelectStatement<$ParcelsTable, DbParcel> _allParcelsQuery() =>
      db.select(db.parcels)..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);

  Future<List<Parcel>> getAllParcels() async {
    final rows = await _allParcelsQuery().get();
    return rows.map(_parcelFromDb).toList();
  }

  /// All parcels, newest first, emitted again after every change to them.
  Stream<List<Parcel>> watchAllParcels() => _allParcelsQuery().watch().map(
    (rows) => rows.map(_parcelFromDb).toList(),
  );

  Future<double> getTotalParcelArea() async {
    final parcels = await getAllParcels();
    return parcels.fold<double>(0.0, (sum, p) => sum + p.areaM2);
  }

  Future<bool> cadastralParcelExists(
    int cadastralMunicipality,
    String parcelNumber,
  ) async {
    final count = await db.parcels
        .count(
          where: (t) =>
              t.cadastralMunicipality.equals(cadastralMunicipality) &
              t.parcelNumber.equals(parcelNumber),
        )
        .getSingle();
    return count > 0;
  }

  Future<Parcel?> getCadastralParcel(
    int cadastralMunicipality,
    String parcelNumber,
  ) async {
    final row =
        await (db.select(db.parcels)..where(
              (t) =>
                  t.cadastralMunicipality.equals(cadastralMunicipality) &
                  t.parcelNumber.equals(parcelNumber),
            ))
            .getSingleOrNull();
    return row == null ? null : _parcelFromDb(row);
  }

  // ==================== IMPORTED OVERLAY OPERATIONS ====================

  Future<int> insertOverlay(ImportedOverlay overlay) async {
    return db.into(db.importedOverlays).insert(_overlayToCompanion(overlay));
  }

  Future<void> updateOverlay(ImportedOverlay overlay) async {
    await db.update(db.importedOverlays).replace(_overlayToCompanion(overlay));
  }

  Future<void> deleteOverlay(int id) async {
    await (db.delete(db.importedOverlays)..where((t) => t.id.equals(id))).go();
  }

  Future<List<ImportedOverlay>> getAllOverlays() async {
    final rows =
        await (db.select(db.importedOverlays)..orderBy([
              (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
            ]))
            .get();
    return rows.map(_overlayFromDb).toList();
  }

  Future<List<ImportedOverlay>> getVisibleOverlays() async {
    final rows =
        await (db.select(db.importedOverlays)
              ..where((t) => t.visible.equals(true))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.createdAt,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_overlayFromDb).toList();
  }

  Future<void> toggleOverlayVisibility(int id) async {
    final row = await (db.select(
      db.importedOverlays,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (db.update(db.importedOverlays)..where((t) => t.id.equals(id))).write(
      ImportedOverlaysCompanion(visible: Value(!row.visible)),
    );
  }

  Future<void> deleteAllOverlays() async {
    await db.delete(db.importedOverlays).go();
  }

  // ==================== UTILITY ====================

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
