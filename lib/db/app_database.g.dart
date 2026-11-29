// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ParcelsTable extends Parcels with TableInfo<$ParcelsTable, DbParcel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParcelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _polygonJsonMeta = const VerificationMeta(
    'polygonJson',
  );
  @override
  late final GeneratedColumn<String> polygonJson = GeneratedColumn<String>(
    'polygon_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cadastralMunicipalityMeta =
      const VerificationMeta('cadastralMunicipality');
  @override
  late final GeneratedColumn<int> cadastralMunicipality = GeneratedColumn<int>(
    'cadastral_municipality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parcelNumberMeta = const VerificationMeta(
    'parcelNumber',
  );
  @override
  late final GeneratedColumn<String> parcelNumber = GeneratedColumn<String>(
    'parcel_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _forestTypeIndexMeta = const VerificationMeta(
    'forestTypeIndex',
  );
  @override
  late final GeneratedColumn<int> forestTypeIndex = GeneratedColumn<int>(
    'forest_type_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _woodAllowanceMeta = const VerificationMeta(
    'woodAllowance',
  );
  @override
  late final GeneratedColumn<double> woodAllowance = GeneratedColumn<double>(
    'wood_allowance',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _woodCutMeta = const VerificationMeta(
    'woodCut',
  );
  @override
  late final GeneratedColumn<double> woodCut = GeneratedColumn<double>(
    'wood_cut',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _treesCutMeta = const VerificationMeta(
    'treesCut',
  );
  @override
  late final GeneratedColumn<int> treesCut = GeneratedColumn<int>(
    'trees_cut',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _shareIdMeta = const VerificationMeta(
    'shareId',
  );
  @override
  late final GeneratedColumn<String> shareId = GeneratedColumn<String>(
    'share_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shareEditTokenMeta = const VerificationMeta(
    'shareEditToken',
  );
  @override
  late final GeneratedColumn<String> shareEditToken = GeneratedColumn<String>(
    'share_edit_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shareHashMeta = const VerificationMeta(
    'shareHash',
  );
  @override
  late final GeneratedColumn<String> shareHash = GeneratedColumn<String>(
    'share_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sharedAtMeta = const VerificationMeta(
    'sharedAt',
  );
  @override
  late final GeneratedColumn<DateTime> sharedAt = GeneratedColumn<DateTime>(
    'shared_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shareExpiresAtMeta = const VerificationMeta(
    'shareExpiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> shareExpiresAt =
      GeneratedColumn<DateTime>(
        'share_expires_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    polygonJson,
    createdAt,
    cadastralMunicipality,
    parcelNumber,
    owner,
    notes,
    forestTypeIndex,
    woodAllowance,
    woodCut,
    treesCut,
    shareId,
    shareEditToken,
    shareHash,
    sharedAt,
    shareExpiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parcels';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbParcel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('polygon_json')) {
      context.handle(
        _polygonJsonMeta,
        polygonJson.isAcceptableOrUnknown(
          data['polygon_json']!,
          _polygonJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_polygonJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('cadastral_municipality')) {
      context.handle(
        _cadastralMunicipalityMeta,
        cadastralMunicipality.isAcceptableOrUnknown(
          data['cadastral_municipality']!,
          _cadastralMunicipalityMeta,
        ),
      );
    }
    if (data.containsKey('parcel_number')) {
      context.handle(
        _parcelNumberMeta,
        parcelNumber.isAcceptableOrUnknown(
          data['parcel_number']!,
          _parcelNumberMeta,
        ),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('forest_type_index')) {
      context.handle(
        _forestTypeIndexMeta,
        forestTypeIndex.isAcceptableOrUnknown(
          data['forest_type_index']!,
          _forestTypeIndexMeta,
        ),
      );
    }
    if (data.containsKey('wood_allowance')) {
      context.handle(
        _woodAllowanceMeta,
        woodAllowance.isAcceptableOrUnknown(
          data['wood_allowance']!,
          _woodAllowanceMeta,
        ),
      );
    }
    if (data.containsKey('wood_cut')) {
      context.handle(
        _woodCutMeta,
        woodCut.isAcceptableOrUnknown(data['wood_cut']!, _woodCutMeta),
      );
    }
    if (data.containsKey('trees_cut')) {
      context.handle(
        _treesCutMeta,
        treesCut.isAcceptableOrUnknown(data['trees_cut']!, _treesCutMeta),
      );
    }
    if (data.containsKey('share_id')) {
      context.handle(
        _shareIdMeta,
        shareId.isAcceptableOrUnknown(data['share_id']!, _shareIdMeta),
      );
    }
    if (data.containsKey('share_edit_token')) {
      context.handle(
        _shareEditTokenMeta,
        shareEditToken.isAcceptableOrUnknown(
          data['share_edit_token']!,
          _shareEditTokenMeta,
        ),
      );
    }
    if (data.containsKey('share_hash')) {
      context.handle(
        _shareHashMeta,
        shareHash.isAcceptableOrUnknown(data['share_hash']!, _shareHashMeta),
      );
    }
    if (data.containsKey('shared_at')) {
      context.handle(
        _sharedAtMeta,
        sharedAt.isAcceptableOrUnknown(data['shared_at']!, _sharedAtMeta),
      );
    }
    if (data.containsKey('share_expires_at')) {
      context.handle(
        _shareExpiresAtMeta,
        shareExpiresAt.isAcceptableOrUnknown(
          data['share_expires_at']!,
          _shareExpiresAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbParcel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbParcel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      polygonJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}polygon_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      cadastralMunicipality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cadastral_municipality'],
      ),
      parcelNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parcel_number'],
      ),
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      forestTypeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forest_type_index'],
      )!,
      woodAllowance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wood_allowance'],
      )!,
      woodCut: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}wood_cut'],
      )!,
      treesCut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trees_cut'],
      )!,
      shareId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_id'],
      ),
      shareEditToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_edit_token'],
      ),
      shareHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_hash'],
      ),
      sharedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shared_at'],
      ),
      shareExpiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}share_expires_at'],
      ),
    );
  }

  @override
  $ParcelsTable createAlias(String alias) {
    return $ParcelsTable(attachedDatabase, alias);
  }
}

class DbParcel extends DataClass implements Insertable<DbParcel> {
  final int id;
  final String name;
  final String polygonJson;
  final DateTime createdAt;
  final int? cadastralMunicipality;
  final String? parcelNumber;
  final String? owner;
  final String? notes;
  final int forestTypeIndex;
  final double woodAllowance;
  final double woodCut;
  final int treesCut;
  final String? shareId;
  final String? shareEditToken;
  final String? shareHash;
  final DateTime? sharedAt;
  final DateTime? shareExpiresAt;
  const DbParcel({
    required this.id,
    required this.name,
    required this.polygonJson,
    required this.createdAt,
    this.cadastralMunicipality,
    this.parcelNumber,
    this.owner,
    this.notes,
    required this.forestTypeIndex,
    required this.woodAllowance,
    required this.woodCut,
    required this.treesCut,
    this.shareId,
    this.shareEditToken,
    this.shareHash,
    this.sharedAt,
    this.shareExpiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['polygon_json'] = Variable<String>(polygonJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || cadastralMunicipality != null) {
      map['cadastral_municipality'] = Variable<int>(cadastralMunicipality);
    }
    if (!nullToAbsent || parcelNumber != null) {
      map['parcel_number'] = Variable<String>(parcelNumber);
    }
    if (!nullToAbsent || owner != null) {
      map['owner'] = Variable<String>(owner);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['forest_type_index'] = Variable<int>(forestTypeIndex);
    map['wood_allowance'] = Variable<double>(woodAllowance);
    map['wood_cut'] = Variable<double>(woodCut);
    map['trees_cut'] = Variable<int>(treesCut);
    if (!nullToAbsent || shareId != null) {
      map['share_id'] = Variable<String>(shareId);
    }
    if (!nullToAbsent || shareEditToken != null) {
      map['share_edit_token'] = Variable<String>(shareEditToken);
    }
    if (!nullToAbsent || shareHash != null) {
      map['share_hash'] = Variable<String>(shareHash);
    }
    if (!nullToAbsent || sharedAt != null) {
      map['shared_at'] = Variable<DateTime>(sharedAt);
    }
    if (!nullToAbsent || shareExpiresAt != null) {
      map['share_expires_at'] = Variable<DateTime>(shareExpiresAt);
    }
    return map;
  }

  ParcelsCompanion toCompanion(bool nullToAbsent) {
    return ParcelsCompanion(
      id: Value(id),
      name: Value(name),
      polygonJson: Value(polygonJson),
      createdAt: Value(createdAt),
      cadastralMunicipality: cadastralMunicipality == null && nullToAbsent
          ? const Value.absent()
          : Value(cadastralMunicipality),
      parcelNumber: parcelNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(parcelNumber),
      owner: owner == null && nullToAbsent
          ? const Value.absent()
          : Value(owner),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      forestTypeIndex: Value(forestTypeIndex),
      woodAllowance: Value(woodAllowance),
      woodCut: Value(woodCut),
      treesCut: Value(treesCut),
      shareId: shareId == null && nullToAbsent
          ? const Value.absent()
          : Value(shareId),
      shareEditToken: shareEditToken == null && nullToAbsent
          ? const Value.absent()
          : Value(shareEditToken),
      shareHash: shareHash == null && nullToAbsent
          ? const Value.absent()
          : Value(shareHash),
      sharedAt: sharedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedAt),
      shareExpiresAt: shareExpiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(shareExpiresAt),
    );
  }

  factory DbParcel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbParcel(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      polygonJson: serializer.fromJson<String>(json['polygonJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      cadastralMunicipality: serializer.fromJson<int?>(
        json['cadastralMunicipality'],
      ),
      parcelNumber: serializer.fromJson<String?>(json['parcelNumber']),
      owner: serializer.fromJson<String?>(json['owner']),
      notes: serializer.fromJson<String?>(json['notes']),
      forestTypeIndex: serializer.fromJson<int>(json['forestTypeIndex']),
      woodAllowance: serializer.fromJson<double>(json['woodAllowance']),
      woodCut: serializer.fromJson<double>(json['woodCut']),
      treesCut: serializer.fromJson<int>(json['treesCut']),
      shareId: serializer.fromJson<String?>(json['shareId']),
      shareEditToken: serializer.fromJson<String?>(json['shareEditToken']),
      shareHash: serializer.fromJson<String?>(json['shareHash']),
      sharedAt: serializer.fromJson<DateTime?>(json['sharedAt']),
      shareExpiresAt: serializer.fromJson<DateTime?>(json['shareExpiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'polygonJson': serializer.toJson<String>(polygonJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'cadastralMunicipality': serializer.toJson<int?>(cadastralMunicipality),
      'parcelNumber': serializer.toJson<String?>(parcelNumber),
      'owner': serializer.toJson<String?>(owner),
      'notes': serializer.toJson<String?>(notes),
      'forestTypeIndex': serializer.toJson<int>(forestTypeIndex),
      'woodAllowance': serializer.toJson<double>(woodAllowance),
      'woodCut': serializer.toJson<double>(woodCut),
      'treesCut': serializer.toJson<int>(treesCut),
      'shareId': serializer.toJson<String?>(shareId),
      'shareEditToken': serializer.toJson<String?>(shareEditToken),
      'shareHash': serializer.toJson<String?>(shareHash),
      'sharedAt': serializer.toJson<DateTime?>(sharedAt),
      'shareExpiresAt': serializer.toJson<DateTime?>(shareExpiresAt),
    };
  }

  DbParcel copyWith({
    int? id,
    String? name,
    String? polygonJson,
    DateTime? createdAt,
    Value<int?> cadastralMunicipality = const Value.absent(),
    Value<String?> parcelNumber = const Value.absent(),
    Value<String?> owner = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? forestTypeIndex,
    double? woodAllowance,
    double? woodCut,
    int? treesCut,
    Value<String?> shareId = const Value.absent(),
    Value<String?> shareEditToken = const Value.absent(),
    Value<String?> shareHash = const Value.absent(),
    Value<DateTime?> sharedAt = const Value.absent(),
    Value<DateTime?> shareExpiresAt = const Value.absent(),
  }) => DbParcel(
    id: id ?? this.id,
    name: name ?? this.name,
    polygonJson: polygonJson ?? this.polygonJson,
    createdAt: createdAt ?? this.createdAt,
    cadastralMunicipality: cadastralMunicipality.present
        ? cadastralMunicipality.value
        : this.cadastralMunicipality,
    parcelNumber: parcelNumber.present ? parcelNumber.value : this.parcelNumber,
    owner: owner.present ? owner.value : this.owner,
    notes: notes.present ? notes.value : this.notes,
    forestTypeIndex: forestTypeIndex ?? this.forestTypeIndex,
    woodAllowance: woodAllowance ?? this.woodAllowance,
    woodCut: woodCut ?? this.woodCut,
    treesCut: treesCut ?? this.treesCut,
    shareId: shareId.present ? shareId.value : this.shareId,
    shareEditToken: shareEditToken.present
        ? shareEditToken.value
        : this.shareEditToken,
    shareHash: shareHash.present ? shareHash.value : this.shareHash,
    sharedAt: sharedAt.present ? sharedAt.value : this.sharedAt,
    shareExpiresAt: shareExpiresAt.present
        ? shareExpiresAt.value
        : this.shareExpiresAt,
  );
  DbParcel copyWithCompanion(ParcelsCompanion data) {
    return DbParcel(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      polygonJson: data.polygonJson.present
          ? data.polygonJson.value
          : this.polygonJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      cadastralMunicipality: data.cadastralMunicipality.present
          ? data.cadastralMunicipality.value
          : this.cadastralMunicipality,
      parcelNumber: data.parcelNumber.present
          ? data.parcelNumber.value
          : this.parcelNumber,
      owner: data.owner.present ? data.owner.value : this.owner,
      notes: data.notes.present ? data.notes.value : this.notes,
      forestTypeIndex: data.forestTypeIndex.present
          ? data.forestTypeIndex.value
          : this.forestTypeIndex,
      woodAllowance: data.woodAllowance.present
          ? data.woodAllowance.value
          : this.woodAllowance,
      woodCut: data.woodCut.present ? data.woodCut.value : this.woodCut,
      treesCut: data.treesCut.present ? data.treesCut.value : this.treesCut,
      shareId: data.shareId.present ? data.shareId.value : this.shareId,
      shareEditToken: data.shareEditToken.present
          ? data.shareEditToken.value
          : this.shareEditToken,
      shareHash: data.shareHash.present ? data.shareHash.value : this.shareHash,
      sharedAt: data.sharedAt.present ? data.sharedAt.value : this.sharedAt,
      shareExpiresAt: data.shareExpiresAt.present
          ? data.shareExpiresAt.value
          : this.shareExpiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbParcel(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('polygonJson: $polygonJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('cadastralMunicipality: $cadastralMunicipality, ')
          ..write('parcelNumber: $parcelNumber, ')
          ..write('owner: $owner, ')
          ..write('notes: $notes, ')
          ..write('forestTypeIndex: $forestTypeIndex, ')
          ..write('woodAllowance: $woodAllowance, ')
          ..write('woodCut: $woodCut, ')
          ..write('treesCut: $treesCut, ')
          ..write('shareId: $shareId, ')
          ..write('shareEditToken: $shareEditToken, ')
          ..write('shareHash: $shareHash, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('shareExpiresAt: $shareExpiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    polygonJson,
    createdAt,
    cadastralMunicipality,
    parcelNumber,
    owner,
    notes,
    forestTypeIndex,
    woodAllowance,
    woodCut,
    treesCut,
    shareId,
    shareEditToken,
    shareHash,
    sharedAt,
    shareExpiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbParcel &&
          other.id == this.id &&
          other.name == this.name &&
          other.polygonJson == this.polygonJson &&
          other.createdAt == this.createdAt &&
          other.cadastralMunicipality == this.cadastralMunicipality &&
          other.parcelNumber == this.parcelNumber &&
          other.owner == this.owner &&
          other.notes == this.notes &&
          other.forestTypeIndex == this.forestTypeIndex &&
          other.woodAllowance == this.woodAllowance &&
          other.woodCut == this.woodCut &&
          other.treesCut == this.treesCut &&
          other.shareId == this.shareId &&
          other.shareEditToken == this.shareEditToken &&
          other.shareHash == this.shareHash &&
          other.sharedAt == this.sharedAt &&
          other.shareExpiresAt == this.shareExpiresAt);
}

class ParcelsCompanion extends UpdateCompanion<DbParcel> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> polygonJson;
  final Value<DateTime> createdAt;
  final Value<int?> cadastralMunicipality;
  final Value<String?> parcelNumber;
  final Value<String?> owner;
  final Value<String?> notes;
  final Value<int> forestTypeIndex;
  final Value<double> woodAllowance;
  final Value<double> woodCut;
  final Value<int> treesCut;
  final Value<String?> shareId;
  final Value<String?> shareEditToken;
  final Value<String?> shareHash;
  final Value<DateTime?> sharedAt;
  final Value<DateTime?> shareExpiresAt;
  const ParcelsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.polygonJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.cadastralMunicipality = const Value.absent(),
    this.parcelNumber = const Value.absent(),
    this.owner = const Value.absent(),
    this.notes = const Value.absent(),
    this.forestTypeIndex = const Value.absent(),
    this.woodAllowance = const Value.absent(),
    this.woodCut = const Value.absent(),
    this.treesCut = const Value.absent(),
    this.shareId = const Value.absent(),
    this.shareEditToken = const Value.absent(),
    this.shareHash = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.shareExpiresAt = const Value.absent(),
  });
  ParcelsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String polygonJson,
    required DateTime createdAt,
    this.cadastralMunicipality = const Value.absent(),
    this.parcelNumber = const Value.absent(),
    this.owner = const Value.absent(),
    this.notes = const Value.absent(),
    this.forestTypeIndex = const Value.absent(),
    this.woodAllowance = const Value.absent(),
    this.woodCut = const Value.absent(),
    this.treesCut = const Value.absent(),
    this.shareId = const Value.absent(),
    this.shareEditToken = const Value.absent(),
    this.shareHash = const Value.absent(),
    this.sharedAt = const Value.absent(),
    this.shareExpiresAt = const Value.absent(),
  }) : name = Value(name),
       polygonJson = Value(polygonJson),
       createdAt = Value(createdAt);
  static Insertable<DbParcel> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? polygonJson,
    Expression<DateTime>? createdAt,
    Expression<int>? cadastralMunicipality,
    Expression<String>? parcelNumber,
    Expression<String>? owner,
    Expression<String>? notes,
    Expression<int>? forestTypeIndex,
    Expression<double>? woodAllowance,
    Expression<double>? woodCut,
    Expression<int>? treesCut,
    Expression<String>? shareId,
    Expression<String>? shareEditToken,
    Expression<String>? shareHash,
    Expression<DateTime>? sharedAt,
    Expression<DateTime>? shareExpiresAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (polygonJson != null) 'polygon_json': polygonJson,
      if (createdAt != null) 'created_at': createdAt,
      if (cadastralMunicipality != null)
        'cadastral_municipality': cadastralMunicipality,
      if (parcelNumber != null) 'parcel_number': parcelNumber,
      if (owner != null) 'owner': owner,
      if (notes != null) 'notes': notes,
      if (forestTypeIndex != null) 'forest_type_index': forestTypeIndex,
      if (woodAllowance != null) 'wood_allowance': woodAllowance,
      if (woodCut != null) 'wood_cut': woodCut,
      if (treesCut != null) 'trees_cut': treesCut,
      if (shareId != null) 'share_id': shareId,
      if (shareEditToken != null) 'share_edit_token': shareEditToken,
      if (shareHash != null) 'share_hash': shareHash,
      if (sharedAt != null) 'shared_at': sharedAt,
      if (shareExpiresAt != null) 'share_expires_at': shareExpiresAt,
    });
  }

  ParcelsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? polygonJson,
    Value<DateTime>? createdAt,
    Value<int?>? cadastralMunicipality,
    Value<String?>? parcelNumber,
    Value<String?>? owner,
    Value<String?>? notes,
    Value<int>? forestTypeIndex,
    Value<double>? woodAllowance,
    Value<double>? woodCut,
    Value<int>? treesCut,
    Value<String?>? shareId,
    Value<String?>? shareEditToken,
    Value<String?>? shareHash,
    Value<DateTime?>? sharedAt,
    Value<DateTime?>? shareExpiresAt,
  }) {
    return ParcelsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      polygonJson: polygonJson ?? this.polygonJson,
      createdAt: createdAt ?? this.createdAt,
      cadastralMunicipality:
          cadastralMunicipality ?? this.cadastralMunicipality,
      parcelNumber: parcelNumber ?? this.parcelNumber,
      owner: owner ?? this.owner,
      notes: notes ?? this.notes,
      forestTypeIndex: forestTypeIndex ?? this.forestTypeIndex,
      woodAllowance: woodAllowance ?? this.woodAllowance,
      woodCut: woodCut ?? this.woodCut,
      treesCut: treesCut ?? this.treesCut,
      shareId: shareId ?? this.shareId,
      shareEditToken: shareEditToken ?? this.shareEditToken,
      shareHash: shareHash ?? this.shareHash,
      sharedAt: sharedAt ?? this.sharedAt,
      shareExpiresAt: shareExpiresAt ?? this.shareExpiresAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (polygonJson.present) {
      map['polygon_json'] = Variable<String>(polygonJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (cadastralMunicipality.present) {
      map['cadastral_municipality'] = Variable<int>(
        cadastralMunicipality.value,
      );
    }
    if (parcelNumber.present) {
      map['parcel_number'] = Variable<String>(parcelNumber.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (forestTypeIndex.present) {
      map['forest_type_index'] = Variable<int>(forestTypeIndex.value);
    }
    if (woodAllowance.present) {
      map['wood_allowance'] = Variable<double>(woodAllowance.value);
    }
    if (woodCut.present) {
      map['wood_cut'] = Variable<double>(woodCut.value);
    }
    if (treesCut.present) {
      map['trees_cut'] = Variable<int>(treesCut.value);
    }
    if (shareId.present) {
      map['share_id'] = Variable<String>(shareId.value);
    }
    if (shareEditToken.present) {
      map['share_edit_token'] = Variable<String>(shareEditToken.value);
    }
    if (shareHash.present) {
      map['share_hash'] = Variable<String>(shareHash.value);
    }
    if (sharedAt.present) {
      map['shared_at'] = Variable<DateTime>(sharedAt.value);
    }
    if (shareExpiresAt.present) {
      map['share_expires_at'] = Variable<DateTime>(shareExpiresAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParcelsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('polygonJson: $polygonJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('cadastralMunicipality: $cadastralMunicipality, ')
          ..write('parcelNumber: $parcelNumber, ')
          ..write('owner: $owner, ')
          ..write('notes: $notes, ')
          ..write('forestTypeIndex: $forestTypeIndex, ')
          ..write('woodAllowance: $woodAllowance, ')
          ..write('woodCut: $woodCut, ')
          ..write('treesCut: $treesCut, ')
          ..write('shareId: $shareId, ')
          ..write('shareEditToken: $shareEditToken, ')
          ..write('shareHash: $shareHash, ')
          ..write('sharedAt: $sharedAt, ')
          ..write('shareExpiresAt: $shareExpiresAt')
          ..write(')'))
        .toString();
  }
}

class $LogBatchesTable extends LogBatches
    with TableInfo<$LogBatchesTable, DbLogBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalVolumeMeta = const VerificationMeta(
    'totalVolume',
  );
  @override
  late final GeneratedColumn<double> totalVolume = GeneratedColumn<double>(
    'total_volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logCountMeta = const VerificationMeta(
    'logCount',
  );
  @override
  late final GeneratedColumn<int> logCount = GeneratedColumn<int>(
    'log_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    owner,
    notes,
    latitude,
    longitude,
    totalVolume,
    logCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLogBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('total_volume')) {
      context.handle(
        _totalVolumeMeta,
        totalVolume.isAcceptableOrUnknown(
          data['total_volume']!,
          _totalVolumeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalVolumeMeta);
    }
    if (data.containsKey('log_count')) {
      context.handle(
        _logCountMeta,
        logCount.isAcceptableOrUnknown(data['log_count']!, _logCountMeta),
      );
    } else if (isInserting) {
      context.missing(_logCountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbLogBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLogBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      totalVolume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_volume'],
      )!,
      logCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}log_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LogBatchesTable createAlias(String alias) {
    return $LogBatchesTable(attachedDatabase, alias);
  }
}

class DbLogBatch extends DataClass implements Insertable<DbLogBatch> {
  final int id;
  final String? owner;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final double totalVolume;
  final int logCount;
  final DateTime createdAt;
  const DbLogBatch({
    required this.id,
    this.owner,
    this.notes,
    this.latitude,
    this.longitude,
    required this.totalVolume,
    required this.logCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || owner != null) {
      map['owner'] = Variable<String>(owner);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    map['total_volume'] = Variable<double>(totalVolume);
    map['log_count'] = Variable<int>(logCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LogBatchesCompanion toCompanion(bool nullToAbsent) {
    return LogBatchesCompanion(
      id: Value(id),
      owner: owner == null && nullToAbsent
          ? const Value.absent()
          : Value(owner),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      totalVolume: Value(totalVolume),
      logCount: Value(logCount),
      createdAt: Value(createdAt),
    );
  }

  factory DbLogBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLogBatch(
      id: serializer.fromJson<int>(json['id']),
      owner: serializer.fromJson<String?>(json['owner']),
      notes: serializer.fromJson<String?>(json['notes']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      totalVolume: serializer.fromJson<double>(json['totalVolume']),
      logCount: serializer.fromJson<int>(json['logCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'owner': serializer.toJson<String?>(owner),
      'notes': serializer.toJson<String?>(notes),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'totalVolume': serializer.toJson<double>(totalVolume),
      'logCount': serializer.toJson<int>(logCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbLogBatch copyWith({
    int? id,
    Value<String?> owner = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    double? totalVolume,
    int? logCount,
    DateTime? createdAt,
  }) => DbLogBatch(
    id: id ?? this.id,
    owner: owner.present ? owner.value : this.owner,
    notes: notes.present ? notes.value : this.notes,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    totalVolume: totalVolume ?? this.totalVolume,
    logCount: logCount ?? this.logCount,
    createdAt: createdAt ?? this.createdAt,
  );
  DbLogBatch copyWithCompanion(LogBatchesCompanion data) {
    return DbLogBatch(
      id: data.id.present ? data.id.value : this.id,
      owner: data.owner.present ? data.owner.value : this.owner,
      notes: data.notes.present ? data.notes.value : this.notes,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      totalVolume: data.totalVolume.present
          ? data.totalVolume.value
          : this.totalVolume,
      logCount: data.logCount.present ? data.logCount.value : this.logCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLogBatch(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('notes: $notes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('logCount: $logCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    owner,
    notes,
    latitude,
    longitude,
    totalVolume,
    logCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLogBatch &&
          other.id == this.id &&
          other.owner == this.owner &&
          other.notes == this.notes &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.totalVolume == this.totalVolume &&
          other.logCount == this.logCount &&
          other.createdAt == this.createdAt);
}

class LogBatchesCompanion extends UpdateCompanion<DbLogBatch> {
  final Value<int> id;
  final Value<String?> owner;
  final Value<String?> notes;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double> totalVolume;
  final Value<int> logCount;
  final Value<DateTime> createdAt;
  const LogBatchesCompanion({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.notes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.totalVolume = const Value.absent(),
    this.logCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LogBatchesCompanion.insert({
    this.id = const Value.absent(),
    this.owner = const Value.absent(),
    this.notes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    required double totalVolume,
    required int logCount,
    required DateTime createdAt,
  }) : totalVolume = Value(totalVolume),
       logCount = Value(logCount),
       createdAt = Value(createdAt);
  static Insertable<DbLogBatch> custom({
    Expression<int>? id,
    Expression<String>? owner,
    Expression<String>? notes,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? totalVolume,
    Expression<int>? logCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (owner != null) 'owner': owner,
      if (notes != null) 'notes': notes,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (totalVolume != null) 'total_volume': totalVolume,
      if (logCount != null) 'log_count': logCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LogBatchesCompanion copyWith({
    Value<int>? id,
    Value<String?>? owner,
    Value<String?>? notes,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double>? totalVolume,
    Value<int>? logCount,
    Value<DateTime>? createdAt,
  }) {
    return LogBatchesCompanion(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      totalVolume: totalVolume ?? this.totalVolume,
      logCount: logCount ?? this.logCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (totalVolume.present) {
      map['total_volume'] = Variable<double>(totalVolume.value);
    }
    if (logCount.present) {
      map['log_count'] = Variable<int>(logCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogBatchesCompanion(')
          ..write('id: $id, ')
          ..write('owner: $owner, ')
          ..write('notes: $notes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('totalVolume: $totalVolume, ')
          ..write('logCount: $logCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LogEntriesTable extends LogEntries
    with TableInfo<$LogEntriesTable, DbLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _diameterMeta = const VerificationMeta(
    'diameter',
  );
  @override
  late final GeneratedColumn<double> diameter = GeneratedColumn<double>(
    'diameter',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<double> length = GeneratedColumn<double>(
    'length',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<int> batchId = GeneratedColumn<int>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES log_batches (id)',
    ),
  );
  static const VerificationMeta _parcelIdMeta = const VerificationMeta(
    'parcelId',
  );
  @override
  late final GeneratedColumn<int> parcelId = GeneratedColumn<int>(
    'parcel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parcels (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    diameter,
    length,
    volume,
    latitude,
    longitude,
    notes,
    species,
    createdAt,
    batchId,
    parcelId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('diameter')) {
      context.handle(
        _diameterMeta,
        diameter.isAcceptableOrUnknown(data['diameter']!, _diameterMeta),
      );
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    if (data.containsKey('parcel_id')) {
      context.handle(
        _parcelIdMeta,
        parcelId.isAcceptableOrUnknown(data['parcel_id']!, _parcelIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      diameter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}diameter'],
      ),
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length'],
      ),
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_id'],
      ),
      parcelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parcel_id'],
      ),
    );
  }

  @override
  $LogEntriesTable createAlias(String alias) {
    return $LogEntriesTable(attachedDatabase, alias);
  }
}

class DbLogEntry extends DataClass implements Insertable<DbLogEntry> {
  final int id;
  final double? diameter;
  final double? length;
  final double volume;
  final double? latitude;
  final double? longitude;
  final String? notes;
  final String? species;
  final DateTime createdAt;
  final int? batchId;
  final int? parcelId;
  const DbLogEntry({
    required this.id,
    this.diameter,
    this.length,
    required this.volume,
    this.latitude,
    this.longitude,
    this.notes,
    this.species,
    required this.createdAt,
    this.batchId,
    this.parcelId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || diameter != null) {
      map['diameter'] = Variable<double>(diameter);
    }
    if (!nullToAbsent || length != null) {
      map['length'] = Variable<double>(length);
    }
    map['volume'] = Variable<double>(volume);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || species != null) {
      map['species'] = Variable<String>(species);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<int>(batchId);
    }
    if (!nullToAbsent || parcelId != null) {
      map['parcel_id'] = Variable<int>(parcelId);
    }
    return map;
  }

  LogEntriesCompanion toCompanion(bool nullToAbsent) {
    return LogEntriesCompanion(
      id: Value(id),
      diameter: diameter == null && nullToAbsent
          ? const Value.absent()
          : Value(diameter),
      length: length == null && nullToAbsent
          ? const Value.absent()
          : Value(length),
      volume: Value(volume),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      species: species == null && nullToAbsent
          ? const Value.absent()
          : Value(species),
      createdAt: Value(createdAt),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      parcelId: parcelId == null && nullToAbsent
          ? const Value.absent()
          : Value(parcelId),
    );
  }

  factory DbLogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLogEntry(
      id: serializer.fromJson<int>(json['id']),
      diameter: serializer.fromJson<double?>(json['diameter']),
      length: serializer.fromJson<double?>(json['length']),
      volume: serializer.fromJson<double>(json['volume']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      notes: serializer.fromJson<String?>(json['notes']),
      species: serializer.fromJson<String?>(json['species']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      batchId: serializer.fromJson<int?>(json['batchId']),
      parcelId: serializer.fromJson<int?>(json['parcelId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'diameter': serializer.toJson<double?>(diameter),
      'length': serializer.toJson<double?>(length),
      'volume': serializer.toJson<double>(volume),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'notes': serializer.toJson<String?>(notes),
      'species': serializer.toJson<String?>(species),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'batchId': serializer.toJson<int?>(batchId),
      'parcelId': serializer.toJson<int?>(parcelId),
    };
  }

  DbLogEntry copyWith({
    int? id,
    Value<double?> diameter = const Value.absent(),
    Value<double?> length = const Value.absent(),
    double? volume,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> species = const Value.absent(),
    DateTime? createdAt,
    Value<int?> batchId = const Value.absent(),
    Value<int?> parcelId = const Value.absent(),
  }) => DbLogEntry(
    id: id ?? this.id,
    diameter: diameter.present ? diameter.value : this.diameter,
    length: length.present ? length.value : this.length,
    volume: volume ?? this.volume,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    notes: notes.present ? notes.value : this.notes,
    species: species.present ? species.value : this.species,
    createdAt: createdAt ?? this.createdAt,
    batchId: batchId.present ? batchId.value : this.batchId,
    parcelId: parcelId.present ? parcelId.value : this.parcelId,
  );
  DbLogEntry copyWithCompanion(LogEntriesCompanion data) {
    return DbLogEntry(
      id: data.id.present ? data.id.value : this.id,
      diameter: data.diameter.present ? data.diameter.value : this.diameter,
      length: data.length.present ? data.length.value : this.length,
      volume: data.volume.present ? data.volume.value : this.volume,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      notes: data.notes.present ? data.notes.value : this.notes,
      species: data.species.present ? data.species.value : this.species,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      parcelId: data.parcelId.present ? data.parcelId.value : this.parcelId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLogEntry(')
          ..write('id: $id, ')
          ..write('diameter: $diameter, ')
          ..write('length: $length, ')
          ..write('volume: $volume, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('notes: $notes, ')
          ..write('species: $species, ')
          ..write('createdAt: $createdAt, ')
          ..write('batchId: $batchId, ')
          ..write('parcelId: $parcelId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    diameter,
    length,
    volume,
    latitude,
    longitude,
    notes,
    species,
    createdAt,
    batchId,
    parcelId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLogEntry &&
          other.id == this.id &&
          other.diameter == this.diameter &&
          other.length == this.length &&
          other.volume == this.volume &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.notes == this.notes &&
          other.species == this.species &&
          other.createdAt == this.createdAt &&
          other.batchId == this.batchId &&
          other.parcelId == this.parcelId);
}

class LogEntriesCompanion extends UpdateCompanion<DbLogEntry> {
  final Value<int> id;
  final Value<double?> diameter;
  final Value<double?> length;
  final Value<double> volume;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> notes;
  final Value<String?> species;
  final Value<DateTime> createdAt;
  final Value<int?> batchId;
  final Value<int?> parcelId;
  const LogEntriesCompanion({
    this.id = const Value.absent(),
    this.diameter = const Value.absent(),
    this.length = const Value.absent(),
    this.volume = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.notes = const Value.absent(),
    this.species = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.batchId = const Value.absent(),
    this.parcelId = const Value.absent(),
  });
  LogEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.diameter = const Value.absent(),
    this.length = const Value.absent(),
    required double volume,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.notes = const Value.absent(),
    this.species = const Value.absent(),
    required DateTime createdAt,
    this.batchId = const Value.absent(),
    this.parcelId = const Value.absent(),
  }) : volume = Value(volume),
       createdAt = Value(createdAt);
  static Insertable<DbLogEntry> custom({
    Expression<int>? id,
    Expression<double>? diameter,
    Expression<double>? length,
    Expression<double>? volume,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? notes,
    Expression<String>? species,
    Expression<DateTime>? createdAt,
    Expression<int>? batchId,
    Expression<int>? parcelId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (diameter != null) 'diameter': diameter,
      if (length != null) 'length': length,
      if (volume != null) 'volume': volume,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (notes != null) 'notes': notes,
      if (species != null) 'species': species,
      if (createdAt != null) 'created_at': createdAt,
      if (batchId != null) 'batch_id': batchId,
      if (parcelId != null) 'parcel_id': parcelId,
    });
  }

  LogEntriesCompanion copyWith({
    Value<int>? id,
    Value<double?>? diameter,
    Value<double?>? length,
    Value<double>? volume,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? notes,
    Value<String?>? species,
    Value<DateTime>? createdAt,
    Value<int?>? batchId,
    Value<int?>? parcelId,
  }) {
    return LogEntriesCompanion(
      id: id ?? this.id,
      diameter: diameter ?? this.diameter,
      length: length ?? this.length,
      volume: volume ?? this.volume,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
      species: species ?? this.species,
      createdAt: createdAt ?? this.createdAt,
      batchId: batchId ?? this.batchId,
      parcelId: parcelId ?? this.parcelId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (diameter.present) {
      map['diameter'] = Variable<double>(diameter.value);
    }
    if (length.present) {
      map['length'] = Variable<double>(length.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<int>(batchId.value);
    }
    if (parcelId.present) {
      map['parcel_id'] = Variable<int>(parcelId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('diameter: $diameter, ')
          ..write('length: $length, ')
          ..write('volume: $volume, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('notes: $notes, ')
          ..write('species: $species, ')
          ..write('createdAt: $createdAt, ')
          ..write('batchId: $batchId, ')
          ..write('parcelId: $parcelId')
          ..write(')'))
        .toString();
  }
}

class $MapLocationsTable extends MapLocations
    with TableInfo<$MapLocationsTable, DbMapLocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MapLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeIndexMeta = const VerificationMeta(
    'typeIndex',
  );
  @override
  late final GeneratedColumn<int> typeIndex = GeneratedColumn<int>(
    'type_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parcelIdMeta = const VerificationMeta(
    'parcelId',
  );
  @override
  late final GeneratedColumn<int> parcelId = GeneratedColumn<int>(
    'parcel_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parcels (id)',
    ),
  );
  static const VerificationMeta _sourceShareIdMeta = const VerificationMeta(
    'sourceShareId',
  );
  @override
  late final GeneratedColumn<String> sourceShareId = GeneratedColumn<String>(
    'source_share_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    latitude,
    longitude,
    typeIndex,
    createdAt,
    parcelId,
    sourceShareId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'map_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMapLocation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('type_index')) {
      context.handle(
        _typeIndexMeta,
        typeIndex.isAcceptableOrUnknown(data['type_index']!, _typeIndexMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('parcel_id')) {
      context.handle(
        _parcelIdMeta,
        parcelId.isAcceptableOrUnknown(data['parcel_id']!, _parcelIdMeta),
      );
    }
    if (data.containsKey('source_share_id')) {
      context.handle(
        _sourceShareIdMeta,
        sourceShareId.isAcceptableOrUnknown(
          data['source_share_id']!,
          _sourceShareIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbMapLocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMapLocation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      typeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_index'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      parcelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parcel_id'],
      ),
      sourceShareId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_share_id'],
      ),
    );
  }

  @override
  $MapLocationsTable createAlias(String alias) {
    return $MapLocationsTable(attachedDatabase, alias);
  }
}

class DbMapLocation extends DataClass implements Insertable<DbMapLocation> {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final int typeIndex;
  final DateTime createdAt;
  final int? parcelId;
  final String? sourceShareId;
  const DbMapLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.typeIndex,
    required this.createdAt,
    this.parcelId,
    this.sourceShareId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['type_index'] = Variable<int>(typeIndex);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || parcelId != null) {
      map['parcel_id'] = Variable<int>(parcelId);
    }
    if (!nullToAbsent || sourceShareId != null) {
      map['source_share_id'] = Variable<String>(sourceShareId);
    }
    return map;
  }

  MapLocationsCompanion toCompanion(bool nullToAbsent) {
    return MapLocationsCompanion(
      id: Value(id),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      typeIndex: Value(typeIndex),
      createdAt: Value(createdAt),
      parcelId: parcelId == null && nullToAbsent
          ? const Value.absent()
          : Value(parcelId),
      sourceShareId: sourceShareId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceShareId),
    );
  }

  factory DbMapLocation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMapLocation(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      typeIndex: serializer.fromJson<int>(json['typeIndex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      parcelId: serializer.fromJson<int?>(json['parcelId']),
      sourceShareId: serializer.fromJson<String?>(json['sourceShareId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'typeIndex': serializer.toJson<int>(typeIndex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'parcelId': serializer.toJson<int?>(parcelId),
      'sourceShareId': serializer.toJson<String?>(sourceShareId),
    };
  }

  DbMapLocation copyWith({
    int? id,
    String? name,
    double? latitude,
    double? longitude,
    int? typeIndex,
    DateTime? createdAt,
    Value<int?> parcelId = const Value.absent(),
    Value<String?> sourceShareId = const Value.absent(),
  }) => DbMapLocation(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    typeIndex: typeIndex ?? this.typeIndex,
    createdAt: createdAt ?? this.createdAt,
    parcelId: parcelId.present ? parcelId.value : this.parcelId,
    sourceShareId: sourceShareId.present
        ? sourceShareId.value
        : this.sourceShareId,
  );
  DbMapLocation copyWithCompanion(MapLocationsCompanion data) {
    return DbMapLocation(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      typeIndex: data.typeIndex.present ? data.typeIndex.value : this.typeIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      parcelId: data.parcelId.present ? data.parcelId.value : this.parcelId,
      sourceShareId: data.sourceShareId.present
          ? data.sourceShareId.value
          : this.sourceShareId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMapLocation(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('typeIndex: $typeIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('parcelId: $parcelId, ')
          ..write('sourceShareId: $sourceShareId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    latitude,
    longitude,
    typeIndex,
    createdAt,
    parcelId,
    sourceShareId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMapLocation &&
          other.id == this.id &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.typeIndex == this.typeIndex &&
          other.createdAt == this.createdAt &&
          other.parcelId == this.parcelId &&
          other.sourceShareId == this.sourceShareId);
}

class MapLocationsCompanion extends UpdateCompanion<DbMapLocation> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int> typeIndex;
  final Value<DateTime> createdAt;
  final Value<int?> parcelId;
  final Value<String?> sourceShareId;
  const MapLocationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.typeIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.parcelId = const Value.absent(),
    this.sourceShareId = const Value.absent(),
  });
  MapLocationsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double latitude,
    required double longitude,
    this.typeIndex = const Value.absent(),
    required DateTime createdAt,
    this.parcelId = const Value.absent(),
    this.sourceShareId = const Value.absent(),
  }) : name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude),
       createdAt = Value(createdAt);
  static Insertable<DbMapLocation> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? typeIndex,
    Expression<DateTime>? createdAt,
    Expression<int>? parcelId,
    Expression<String>? sourceShareId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (typeIndex != null) 'type_index': typeIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (parcelId != null) 'parcel_id': parcelId,
      if (sourceShareId != null) 'source_share_id': sourceShareId,
    });
  }

  MapLocationsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<int>? typeIndex,
    Value<DateTime>? createdAt,
    Value<int?>? parcelId,
    Value<String?>? sourceShareId,
  }) {
    return MapLocationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      typeIndex: typeIndex ?? this.typeIndex,
      createdAt: createdAt ?? this.createdAt,
      parcelId: parcelId ?? this.parcelId,
      sourceShareId: sourceShareId ?? this.sourceShareId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (typeIndex.present) {
      map['type_index'] = Variable<int>(typeIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (parcelId.present) {
      map['parcel_id'] = Variable<int>(parcelId.value);
    }
    if (sourceShareId.present) {
      map['source_share_id'] = Variable<String>(sourceShareId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MapLocationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('typeIndex: $typeIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('parcelId: $parcelId, ')
          ..write('sourceShareId: $sourceShareId')
          ..write(')'))
        .toString();
  }
}

class $ImportedOverlaysTable extends ImportedOverlays
    with TableInfo<$ImportedOverlaysTable, DbImportedOverlay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportedOverlaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _layerNameMeta = const VerificationMeta(
    'layerName',
  );
  @override
  late final GeneratedColumn<String> layerName = GeneratedColumn<String>(
    'layer_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geometryTypeMeta = const VerificationMeta(
    'geometryType',
  );
  @override
  late final GeneratedColumn<String> geometryType = GeneratedColumn<String>(
    'geometry_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geometryJsonMeta = const VerificationMeta(
    'geometryJson',
  );
  @override
  late final GeneratedColumn<String> geometryJson = GeneratedColumn<String>(
    'geometry_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propertiesMeta = const VerificationMeta(
    'properties',
  );
  @override
  late final GeneratedColumn<String> properties = GeneratedColumn<String>(
    'properties',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibleMeta = const VerificationMeta(
    'visible',
  );
  @override
  late final GeneratedColumn<bool> visible = GeneratedColumn<bool>(
    'visible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("visible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    layerName,
    geometryType,
    geometryJson,
    properties,
    colorValue,
    visible,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imported_overlays';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbImportedOverlay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('layer_name')) {
      context.handle(
        _layerNameMeta,
        layerName.isAcceptableOrUnknown(data['layer_name']!, _layerNameMeta),
      );
    } else if (isInserting) {
      context.missing(_layerNameMeta);
    }
    if (data.containsKey('geometry_type')) {
      context.handle(
        _geometryTypeMeta,
        geometryType.isAcceptableOrUnknown(
          data['geometry_type']!,
          _geometryTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_geometryTypeMeta);
    }
    if (data.containsKey('geometry_json')) {
      context.handle(
        _geometryJsonMeta,
        geometryJson.isAcceptableOrUnknown(
          data['geometry_json']!,
          _geometryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_geometryJsonMeta);
    }
    if (data.containsKey('properties')) {
      context.handle(
        _propertiesMeta,
        properties.isAcceptableOrUnknown(data['properties']!, _propertiesMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('visible')) {
      context.handle(
        _visibleMeta,
        visible.isAcceptableOrUnknown(data['visible']!, _visibleMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbImportedOverlay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbImportedOverlay(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      layerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layer_name'],
      )!,
      geometryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_type'],
      )!,
      geometryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_json'],
      )!,
      properties: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}properties'],
      ),
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      visible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}visible'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ImportedOverlaysTable createAlias(String alias) {
    return $ImportedOverlaysTable(attachedDatabase, alias);
  }
}

class DbImportedOverlay extends DataClass
    implements Insertable<DbImportedOverlay> {
  final int id;
  final String name;
  final String layerName;
  final String geometryType;
  final String geometryJson;
  final String? properties;
  final int colorValue;
  final bool visible;
  final DateTime createdAt;
  const DbImportedOverlay({
    required this.id,
    required this.name,
    required this.layerName,
    required this.geometryType,
    required this.geometryJson,
    this.properties,
    required this.colorValue,
    required this.visible,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['layer_name'] = Variable<String>(layerName);
    map['geometry_type'] = Variable<String>(geometryType);
    map['geometry_json'] = Variable<String>(geometryJson);
    if (!nullToAbsent || properties != null) {
      map['properties'] = Variable<String>(properties);
    }
    map['color_value'] = Variable<int>(colorValue);
    map['visible'] = Variable<bool>(visible);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ImportedOverlaysCompanion toCompanion(bool nullToAbsent) {
    return ImportedOverlaysCompanion(
      id: Value(id),
      name: Value(name),
      layerName: Value(layerName),
      geometryType: Value(geometryType),
      geometryJson: Value(geometryJson),
      properties: properties == null && nullToAbsent
          ? const Value.absent()
          : Value(properties),
      colorValue: Value(colorValue),
      visible: Value(visible),
      createdAt: Value(createdAt),
    );
  }

  factory DbImportedOverlay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbImportedOverlay(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      layerName: serializer.fromJson<String>(json['layerName']),
      geometryType: serializer.fromJson<String>(json['geometryType']),
      geometryJson: serializer.fromJson<String>(json['geometryJson']),
      properties: serializer.fromJson<String?>(json['properties']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      visible: serializer.fromJson<bool>(json['visible']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'layerName': serializer.toJson<String>(layerName),
      'geometryType': serializer.toJson<String>(geometryType),
      'geometryJson': serializer.toJson<String>(geometryJson),
      'properties': serializer.toJson<String?>(properties),
      'colorValue': serializer.toJson<int>(colorValue),
      'visible': serializer.toJson<bool>(visible),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbImportedOverlay copyWith({
    int? id,
    String? name,
    String? layerName,
    String? geometryType,
    String? geometryJson,
    Value<String?> properties = const Value.absent(),
    int? colorValue,
    bool? visible,
    DateTime? createdAt,
  }) => DbImportedOverlay(
    id: id ?? this.id,
    name: name ?? this.name,
    layerName: layerName ?? this.layerName,
    geometryType: geometryType ?? this.geometryType,
    geometryJson: geometryJson ?? this.geometryJson,
    properties: properties.present ? properties.value : this.properties,
    colorValue: colorValue ?? this.colorValue,
    visible: visible ?? this.visible,
    createdAt: createdAt ?? this.createdAt,
  );
  DbImportedOverlay copyWithCompanion(ImportedOverlaysCompanion data) {
    return DbImportedOverlay(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      layerName: data.layerName.present ? data.layerName.value : this.layerName,
      geometryType: data.geometryType.present
          ? data.geometryType.value
          : this.geometryType,
      geometryJson: data.geometryJson.present
          ? data.geometryJson.value
          : this.geometryJson,
      properties: data.properties.present
          ? data.properties.value
          : this.properties,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      visible: data.visible.present ? data.visible.value : this.visible,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbImportedOverlay(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layerName: $layerName, ')
          ..write('geometryType: $geometryType, ')
          ..write('geometryJson: $geometryJson, ')
          ..write('properties: $properties, ')
          ..write('colorValue: $colorValue, ')
          ..write('visible: $visible, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    layerName,
    geometryType,
    geometryJson,
    properties,
    colorValue,
    visible,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbImportedOverlay &&
          other.id == this.id &&
          other.name == this.name &&
          other.layerName == this.layerName &&
          other.geometryType == this.geometryType &&
          other.geometryJson == this.geometryJson &&
          other.properties == this.properties &&
          other.colorValue == this.colorValue &&
          other.visible == this.visible &&
          other.createdAt == this.createdAt);
}

class ImportedOverlaysCompanion extends UpdateCompanion<DbImportedOverlay> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> layerName;
  final Value<String> geometryType;
  final Value<String> geometryJson;
  final Value<String?> properties;
  final Value<int> colorValue;
  final Value<bool> visible;
  final Value<DateTime> createdAt;
  const ImportedOverlaysCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.layerName = const Value.absent(),
    this.geometryType = const Value.absent(),
    this.geometryJson = const Value.absent(),
    this.properties = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.visible = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ImportedOverlaysCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String layerName,
    required String geometryType,
    required String geometryJson,
    this.properties = const Value.absent(),
    required int colorValue,
    this.visible = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       layerName = Value(layerName),
       geometryType = Value(geometryType),
       geometryJson = Value(geometryJson),
       colorValue = Value(colorValue),
       createdAt = Value(createdAt);
  static Insertable<DbImportedOverlay> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? layerName,
    Expression<String>? geometryType,
    Expression<String>? geometryJson,
    Expression<String>? properties,
    Expression<int>? colorValue,
    Expression<bool>? visible,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (layerName != null) 'layer_name': layerName,
      if (geometryType != null) 'geometry_type': geometryType,
      if (geometryJson != null) 'geometry_json': geometryJson,
      if (properties != null) 'properties': properties,
      if (colorValue != null) 'color_value': colorValue,
      if (visible != null) 'visible': visible,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ImportedOverlaysCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? layerName,
    Value<String>? geometryType,
    Value<String>? geometryJson,
    Value<String?>? properties,
    Value<int>? colorValue,
    Value<bool>? visible,
    Value<DateTime>? createdAt,
  }) {
    return ImportedOverlaysCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      layerName: layerName ?? this.layerName,
      geometryType: geometryType ?? this.geometryType,
      geometryJson: geometryJson ?? this.geometryJson,
      properties: properties ?? this.properties,
      colorValue: colorValue ?? this.colorValue,
      visible: visible ?? this.visible,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (layerName.present) {
      map['layer_name'] = Variable<String>(layerName.value);
    }
    if (geometryType.present) {
      map['geometry_type'] = Variable<String>(geometryType.value);
    }
    if (geometryJson.present) {
      map['geometry_json'] = Variable<String>(geometryJson.value);
    }
    if (properties.present) {
      map['properties'] = Variable<String>(properties.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (visible.present) {
      map['visible'] = Variable<bool>(visible.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportedOverlaysCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layerName: $layerName, ')
          ..write('geometryType: $geometryType, ')
          ..write('geometryJson: $geometryJson, ')
          ..write('properties: $properties, ')
          ..write('colorValue: $colorValue, ')
          ..write('visible: $visible, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $HttpCacheTable extends HttpCache
    with TableInfo<$HttpCacheTable, DbHttpCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HttpCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _urlHashMeta = const VerificationMeta(
    'urlHash',
  );
  @override
  late final GeneratedColumn<String> urlHash = GeneratedColumn<String>(
    'url_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseBodyMeta = const VerificationMeta(
    'responseBody',
  );
  @override
  late final GeneratedColumn<String> responseBody = GeneratedColumn<String>(
    'response_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<int> statusCode = GeneratedColumn<int>(
    'status_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    urlHash,
    url,
    responseBody,
    statusCode,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'http_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbHttpCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url_hash')) {
      context.handle(
        _urlHashMeta,
        urlHash.isAcceptableOrUnknown(data['url_hash']!, _urlHashMeta),
      );
    } else if (isInserting) {
      context.missing(_urlHashMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('response_body')) {
      context.handle(
        _responseBodyMeta,
        responseBody.isAcceptableOrUnknown(
          data['response_body']!,
          _responseBodyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseBodyMeta);
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbHttpCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbHttpCacheEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      urlHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_hash'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      responseBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_body'],
      )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_code'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $HttpCacheTable createAlias(String alias) {
    return $HttpCacheTable(attachedDatabase, alias);
  }
}

class DbHttpCacheEntry extends DataClass
    implements Insertable<DbHttpCacheEntry> {
  final int id;
  final String urlHash;
  final String url;
  final String responseBody;
  final int statusCode;
  final DateTime cachedAt;
  const DbHttpCacheEntry({
    required this.id,
    required this.urlHash,
    required this.url,
    required this.responseBody,
    required this.statusCode,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url_hash'] = Variable<String>(urlHash);
    map['url'] = Variable<String>(url);
    map['response_body'] = Variable<String>(responseBody);
    map['status_code'] = Variable<int>(statusCode);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  HttpCacheCompanion toCompanion(bool nullToAbsent) {
    return HttpCacheCompanion(
      id: Value(id),
      urlHash: Value(urlHash),
      url: Value(url),
      responseBody: Value(responseBody),
      statusCode: Value(statusCode),
      cachedAt: Value(cachedAt),
    );
  }

  factory DbHttpCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbHttpCacheEntry(
      id: serializer.fromJson<int>(json['id']),
      urlHash: serializer.fromJson<String>(json['urlHash']),
      url: serializer.fromJson<String>(json['url']),
      responseBody: serializer.fromJson<String>(json['responseBody']),
      statusCode: serializer.fromJson<int>(json['statusCode']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'urlHash': serializer.toJson<String>(urlHash),
      'url': serializer.toJson<String>(url),
      'responseBody': serializer.toJson<String>(responseBody),
      'statusCode': serializer.toJson<int>(statusCode),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  DbHttpCacheEntry copyWith({
    int? id,
    String? urlHash,
    String? url,
    String? responseBody,
    int? statusCode,
    DateTime? cachedAt,
  }) => DbHttpCacheEntry(
    id: id ?? this.id,
    urlHash: urlHash ?? this.urlHash,
    url: url ?? this.url,
    responseBody: responseBody ?? this.responseBody,
    statusCode: statusCode ?? this.statusCode,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  DbHttpCacheEntry copyWithCompanion(HttpCacheCompanion data) {
    return DbHttpCacheEntry(
      id: data.id.present ? data.id.value : this.id,
      urlHash: data.urlHash.present ? data.urlHash.value : this.urlHash,
      url: data.url.present ? data.url.value : this.url,
      responseBody: data.responseBody.present
          ? data.responseBody.value
          : this.responseBody,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbHttpCacheEntry(')
          ..write('id: $id, ')
          ..write('urlHash: $urlHash, ')
          ..write('url: $url, ')
          ..write('responseBody: $responseBody, ')
          ..write('statusCode: $statusCode, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, urlHash, url, responseBody, statusCode, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbHttpCacheEntry &&
          other.id == this.id &&
          other.urlHash == this.urlHash &&
          other.url == this.url &&
          other.responseBody == this.responseBody &&
          other.statusCode == this.statusCode &&
          other.cachedAt == this.cachedAt);
}

class HttpCacheCompanion extends UpdateCompanion<DbHttpCacheEntry> {
  final Value<int> id;
  final Value<String> urlHash;
  final Value<String> url;
  final Value<String> responseBody;
  final Value<int> statusCode;
  final Value<DateTime> cachedAt;
  const HttpCacheCompanion({
    this.id = const Value.absent(),
    this.urlHash = const Value.absent(),
    this.url = const Value.absent(),
    this.responseBody = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.cachedAt = const Value.absent(),
  });
  HttpCacheCompanion.insert({
    this.id = const Value.absent(),
    required String urlHash,
    required String url,
    required String responseBody,
    required int statusCode,
    required DateTime cachedAt,
  }) : urlHash = Value(urlHash),
       url = Value(url),
       responseBody = Value(responseBody),
       statusCode = Value(statusCode),
       cachedAt = Value(cachedAt);
  static Insertable<DbHttpCacheEntry> custom({
    Expression<int>? id,
    Expression<String>? urlHash,
    Expression<String>? url,
    Expression<String>? responseBody,
    Expression<int>? statusCode,
    Expression<DateTime>? cachedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (urlHash != null) 'url_hash': urlHash,
      if (url != null) 'url': url,
      if (responseBody != null) 'response_body': responseBody,
      if (statusCode != null) 'status_code': statusCode,
      if (cachedAt != null) 'cached_at': cachedAt,
    });
  }

  HttpCacheCompanion copyWith({
    Value<int>? id,
    Value<String>? urlHash,
    Value<String>? url,
    Value<String>? responseBody,
    Value<int>? statusCode,
    Value<DateTime>? cachedAt,
  }) {
    return HttpCacheCompanion(
      id: id ?? this.id,
      urlHash: urlHash ?? this.urlHash,
      url: url ?? this.url,
      responseBody: responseBody ?? this.responseBody,
      statusCode: statusCode ?? this.statusCode,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (urlHash.present) {
      map['url_hash'] = Variable<String>(urlHash.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (responseBody.present) {
      map['response_body'] = Variable<String>(responseBody.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<int>(statusCode.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HttpCacheCompanion(')
          ..write('id: $id, ')
          ..write('urlHash: $urlHash, ')
          ..write('url: $url, ')
          ..write('responseBody: $responseBody, ')
          ..write('statusCode: $statusCode, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }
}

class $OfflineTileStylesTable extends OfflineTileStyles
    with TableInfo<$OfflineTileStylesTable, DbOfflineTileStyle> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineTileStylesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _styleHashMeta = const VerificationMeta(
    'styleHash',
  );
  @override
  late final GeneratedColumn<String> styleHash = GeneratedColumn<String>(
    'style_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlTemplateMeta = const VerificationMeta(
    'urlTemplate',
  );
  @override
  late final GeneratedColumn<String> urlTemplate = GeneratedColumn<String>(
    'url_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionJsonMeta = const VerificationMeta(
    'regionJson',
  );
  @override
  late final GeneratedColumn<String> regionJson = GeneratedColumn<String>(
    'region_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tileCountMeta = const VerificationMeta(
    'tileCount',
  );
  @override
  late final GeneratedColumn<int> tileCount = GeneratedColumn<int>(
    'tile_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    styleHash,
    displayName,
    urlTemplate,
    regionJson,
    tileCount,
    sizeBytes,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_tile_styles';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbOfflineTileStyle> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('style_hash')) {
      context.handle(
        _styleHashMeta,
        styleHash.isAcceptableOrUnknown(data['style_hash']!, _styleHashMeta),
      );
    } else if (isInserting) {
      context.missing(_styleHashMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('url_template')) {
      context.handle(
        _urlTemplateMeta,
        urlTemplate.isAcceptableOrUnknown(
          data['url_template']!,
          _urlTemplateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_urlTemplateMeta);
    }
    if (data.containsKey('region_json')) {
      context.handle(
        _regionJsonMeta,
        regionJson.isAcceptableOrUnknown(data['region_json']!, _regionJsonMeta),
      );
    }
    if (data.containsKey('tile_count')) {
      context.handle(
        _tileCountMeta,
        tileCount.isAcceptableOrUnknown(data['tile_count']!, _tileCountMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {styleHash};
  @override
  DbOfflineTileStyle map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbOfflineTileStyle(
      styleHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style_hash'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      urlTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_template'],
      )!,
      regionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_json'],
      ),
      tileCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tile_count'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OfflineTileStylesTable createAlias(String alias) {
    return $OfflineTileStylesTable(attachedDatabase, alias);
  }
}

class DbOfflineTileStyle extends DataClass
    implements Insertable<DbOfflineTileStyle> {
  final String styleHash;
  final String displayName;
  final String urlTemplate;
  final String? regionJson;
  final int tileCount;
  final int sizeBytes;
  final DateTime updatedAt;
  const DbOfflineTileStyle({
    required this.styleHash,
    required this.displayName,
    required this.urlTemplate,
    this.regionJson,
    required this.tileCount,
    required this.sizeBytes,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['style_hash'] = Variable<String>(styleHash);
    map['display_name'] = Variable<String>(displayName);
    map['url_template'] = Variable<String>(urlTemplate);
    if (!nullToAbsent || regionJson != null) {
      map['region_json'] = Variable<String>(regionJson);
    }
    map['tile_count'] = Variable<int>(tileCount);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OfflineTileStylesCompanion toCompanion(bool nullToAbsent) {
    return OfflineTileStylesCompanion(
      styleHash: Value(styleHash),
      displayName: Value(displayName),
      urlTemplate: Value(urlTemplate),
      regionJson: regionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(regionJson),
      tileCount: Value(tileCount),
      sizeBytes: Value(sizeBytes),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbOfflineTileStyle.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbOfflineTileStyle(
      styleHash: serializer.fromJson<String>(json['styleHash']),
      displayName: serializer.fromJson<String>(json['displayName']),
      urlTemplate: serializer.fromJson<String>(json['urlTemplate']),
      regionJson: serializer.fromJson<String?>(json['regionJson']),
      tileCount: serializer.fromJson<int>(json['tileCount']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'styleHash': serializer.toJson<String>(styleHash),
      'displayName': serializer.toJson<String>(displayName),
      'urlTemplate': serializer.toJson<String>(urlTemplate),
      'regionJson': serializer.toJson<String?>(regionJson),
      'tileCount': serializer.toJson<int>(tileCount),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbOfflineTileStyle copyWith({
    String? styleHash,
    String? displayName,
    String? urlTemplate,
    Value<String?> regionJson = const Value.absent(),
    int? tileCount,
    int? sizeBytes,
    DateTime? updatedAt,
  }) => DbOfflineTileStyle(
    styleHash: styleHash ?? this.styleHash,
    displayName: displayName ?? this.displayName,
    urlTemplate: urlTemplate ?? this.urlTemplate,
    regionJson: regionJson.present ? regionJson.value : this.regionJson,
    tileCount: tileCount ?? this.tileCount,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbOfflineTileStyle copyWithCompanion(OfflineTileStylesCompanion data) {
    return DbOfflineTileStyle(
      styleHash: data.styleHash.present ? data.styleHash.value : this.styleHash,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      urlTemplate: data.urlTemplate.present
          ? data.urlTemplate.value
          : this.urlTemplate,
      regionJson: data.regionJson.present
          ? data.regionJson.value
          : this.regionJson,
      tileCount: data.tileCount.present ? data.tileCount.value : this.tileCount,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbOfflineTileStyle(')
          ..write('styleHash: $styleHash, ')
          ..write('displayName: $displayName, ')
          ..write('urlTemplate: $urlTemplate, ')
          ..write('regionJson: $regionJson, ')
          ..write('tileCount: $tileCount, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    styleHash,
    displayName,
    urlTemplate,
    regionJson,
    tileCount,
    sizeBytes,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbOfflineTileStyle &&
          other.styleHash == this.styleHash &&
          other.displayName == this.displayName &&
          other.urlTemplate == this.urlTemplate &&
          other.regionJson == this.regionJson &&
          other.tileCount == this.tileCount &&
          other.sizeBytes == this.sizeBytes &&
          other.updatedAt == this.updatedAt);
}

class OfflineTileStylesCompanion extends UpdateCompanion<DbOfflineTileStyle> {
  final Value<String> styleHash;
  final Value<String> displayName;
  final Value<String> urlTemplate;
  final Value<String?> regionJson;
  final Value<int> tileCount;
  final Value<int> sizeBytes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OfflineTileStylesCompanion({
    this.styleHash = const Value.absent(),
    this.displayName = const Value.absent(),
    this.urlTemplate = const Value.absent(),
    this.regionJson = const Value.absent(),
    this.tileCount = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineTileStylesCompanion.insert({
    required String styleHash,
    required String displayName,
    required String urlTemplate,
    this.regionJson = const Value.absent(),
    this.tileCount = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : styleHash = Value(styleHash),
       displayName = Value(displayName),
       urlTemplate = Value(urlTemplate),
       updatedAt = Value(updatedAt);
  static Insertable<DbOfflineTileStyle> custom({
    Expression<String>? styleHash,
    Expression<String>? displayName,
    Expression<String>? urlTemplate,
    Expression<String>? regionJson,
    Expression<int>? tileCount,
    Expression<int>? sizeBytes,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (styleHash != null) 'style_hash': styleHash,
      if (displayName != null) 'display_name': displayName,
      if (urlTemplate != null) 'url_template': urlTemplate,
      if (regionJson != null) 'region_json': regionJson,
      if (tileCount != null) 'tile_count': tileCount,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineTileStylesCompanion copyWith({
    Value<String>? styleHash,
    Value<String>? displayName,
    Value<String>? urlTemplate,
    Value<String?>? regionJson,
    Value<int>? tileCount,
    Value<int>? sizeBytes,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OfflineTileStylesCompanion(
      styleHash: styleHash ?? this.styleHash,
      displayName: displayName ?? this.displayName,
      urlTemplate: urlTemplate ?? this.urlTemplate,
      regionJson: regionJson ?? this.regionJson,
      tileCount: tileCount ?? this.tileCount,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (styleHash.present) {
      map['style_hash'] = Variable<String>(styleHash.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (urlTemplate.present) {
      map['url_template'] = Variable<String>(urlTemplate.value);
    }
    if (regionJson.present) {
      map['region_json'] = Variable<String>(regionJson.value);
    }
    if (tileCount.present) {
      map['tile_count'] = Variable<int>(tileCount.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineTileStylesCompanion(')
          ..write('styleHash: $styleHash, ')
          ..write('displayName: $displayName, ')
          ..write('urlTemplate: $urlTemplate, ')
          ..write('regionJson: $regionJson, ')
          ..write('tileCount: $tileCount, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OfflineTileEntriesTable extends OfflineTileEntries
    with TableInfo<$OfflineTileEntriesTable, DbOfflineTileEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineTileEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _styleHashMeta = const VerificationMeta(
    'styleHash',
  );
  @override
  late final GeneratedColumn<String> styleHash = GeneratedColumn<String>(
    'style_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES offline_tile_styles (style_hash)',
    ),
  );
  static const VerificationMeta _zMeta = const VerificationMeta('z');
  @override
  late final GeneratedColumn<int> z = GeneratedColumn<int>(
    'z',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<int> x = GeneratedColumn<int>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<int> y = GeneratedColumn<int>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentTypeMeta = const VerificationMeta(
    'contentType',
  );
  @override
  late final GeneratedColumn<String> contentType = GeneratedColumn<String>(
    'content_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    styleHash,
    z,
    x,
    y,
    relativePath,
    contentType,
    sizeBytes,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_tile_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbOfflineTileEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('style_hash')) {
      context.handle(
        _styleHashMeta,
        styleHash.isAcceptableOrUnknown(data['style_hash']!, _styleHashMeta),
      );
    } else if (isInserting) {
      context.missing(_styleHashMeta);
    }
    if (data.containsKey('z')) {
      context.handle(_zMeta, z.isAcceptableOrUnknown(data['z']!, _zMeta));
    } else if (isInserting) {
      context.missing(_zMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('content_type')) {
      context.handle(
        _contentTypeMeta,
        contentType.isAcceptableOrUnknown(
          data['content_type']!,
          _contentTypeMeta,
        ),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {styleHash, z, x, y},
  ];
  @override
  DbOfflineTileEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbOfflineTileEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      styleHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style_hash'],
      )!,
      z: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}z'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}y'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      ),
      contentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_type'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $OfflineTileEntriesTable createAlias(String alias) {
    return $OfflineTileEntriesTable(attachedDatabase, alias);
  }
}

class DbOfflineTileEntry extends DataClass
    implements Insertable<DbOfflineTileEntry> {
  final int id;
  final String styleHash;
  final int z;
  final int x;
  final int y;
  final String? relativePath;
  final String? contentType;
  final int sizeBytes;
  final DateTime cachedAt;
  const DbOfflineTileEntry({
    required this.id,
    required this.styleHash,
    required this.z,
    required this.x,
    required this.y,
    this.relativePath,
    this.contentType,
    required this.sizeBytes,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['style_hash'] = Variable<String>(styleHash);
    map['z'] = Variable<int>(z);
    map['x'] = Variable<int>(x);
    map['y'] = Variable<int>(y);
    if (!nullToAbsent || relativePath != null) {
      map['relative_path'] = Variable<String>(relativePath);
    }
    if (!nullToAbsent || contentType != null) {
      map['content_type'] = Variable<String>(contentType);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  OfflineTileEntriesCompanion toCompanion(bool nullToAbsent) {
    return OfflineTileEntriesCompanion(
      id: Value(id),
      styleHash: Value(styleHash),
      z: Value(z),
      x: Value(x),
      y: Value(y),
      relativePath: relativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePath),
      contentType: contentType == null && nullToAbsent
          ? const Value.absent()
          : Value(contentType),
      sizeBytes: Value(sizeBytes),
      cachedAt: Value(cachedAt),
    );
  }

  factory DbOfflineTileEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbOfflineTileEntry(
      id: serializer.fromJson<int>(json['id']),
      styleHash: serializer.fromJson<String>(json['styleHash']),
      z: serializer.fromJson<int>(json['z']),
      x: serializer.fromJson<int>(json['x']),
      y: serializer.fromJson<int>(json['y']),
      relativePath: serializer.fromJson<String?>(json['relativePath']),
      contentType: serializer.fromJson<String?>(json['contentType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'styleHash': serializer.toJson<String>(styleHash),
      'z': serializer.toJson<int>(z),
      'x': serializer.toJson<int>(x),
      'y': serializer.toJson<int>(y),
      'relativePath': serializer.toJson<String?>(relativePath),
      'contentType': serializer.toJson<String?>(contentType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  DbOfflineTileEntry copyWith({
    int? id,
    String? styleHash,
    int? z,
    int? x,
    int? y,
    Value<String?> relativePath = const Value.absent(),
    Value<String?> contentType = const Value.absent(),
    int? sizeBytes,
    DateTime? cachedAt,
  }) => DbOfflineTileEntry(
    id: id ?? this.id,
    styleHash: styleHash ?? this.styleHash,
    z: z ?? this.z,
    x: x ?? this.x,
    y: y ?? this.y,
    relativePath: relativePath.present ? relativePath.value : this.relativePath,
    contentType: contentType.present ? contentType.value : this.contentType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  DbOfflineTileEntry copyWithCompanion(OfflineTileEntriesCompanion data) {
    return DbOfflineTileEntry(
      id: data.id.present ? data.id.value : this.id,
      styleHash: data.styleHash.present ? data.styleHash.value : this.styleHash,
      z: data.z.present ? data.z.value : this.z,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      contentType: data.contentType.present
          ? data.contentType.value
          : this.contentType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbOfflineTileEntry(')
          ..write('id: $id, ')
          ..write('styleHash: $styleHash, ')
          ..write('z: $z, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('relativePath: $relativePath, ')
          ..write('contentType: $contentType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    styleHash,
    z,
    x,
    y,
    relativePath,
    contentType,
    sizeBytes,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbOfflineTileEntry &&
          other.id == this.id &&
          other.styleHash == this.styleHash &&
          other.z == this.z &&
          other.x == this.x &&
          other.y == this.y &&
          other.relativePath == this.relativePath &&
          other.contentType == this.contentType &&
          other.sizeBytes == this.sizeBytes &&
          other.cachedAt == this.cachedAt);
}

class OfflineTileEntriesCompanion extends UpdateCompanion<DbOfflineTileEntry> {
  final Value<int> id;
  final Value<String> styleHash;
  final Value<int> z;
  final Value<int> x;
  final Value<int> y;
  final Value<String?> relativePath;
  final Value<String?> contentType;
  final Value<int> sizeBytes;
  final Value<DateTime> cachedAt;
  const OfflineTileEntriesCompanion({
    this.id = const Value.absent(),
    this.styleHash = const Value.absent(),
    this.z = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.contentType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.cachedAt = const Value.absent(),
  });
  OfflineTileEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String styleHash,
    required int z,
    required int x,
    required int y,
    this.relativePath = const Value.absent(),
    this.contentType = const Value.absent(),
    required int sizeBytes,
    required DateTime cachedAt,
  }) : styleHash = Value(styleHash),
       z = Value(z),
       x = Value(x),
       y = Value(y),
       sizeBytes = Value(sizeBytes),
       cachedAt = Value(cachedAt);
  static Insertable<DbOfflineTileEntry> custom({
    Expression<int>? id,
    Expression<String>? styleHash,
    Expression<int>? z,
    Expression<int>? x,
    Expression<int>? y,
    Expression<String>? relativePath,
    Expression<String>? contentType,
    Expression<int>? sizeBytes,
    Expression<DateTime>? cachedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (styleHash != null) 'style_hash': styleHash,
      if (z != null) 'z': z,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (relativePath != null) 'relative_path': relativePath,
      if (contentType != null) 'content_type': contentType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (cachedAt != null) 'cached_at': cachedAt,
    });
  }

  OfflineTileEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? styleHash,
    Value<int>? z,
    Value<int>? x,
    Value<int>? y,
    Value<String?>? relativePath,
    Value<String?>? contentType,
    Value<int>? sizeBytes,
    Value<DateTime>? cachedAt,
  }) {
    return OfflineTileEntriesCompanion(
      id: id ?? this.id,
      styleHash: styleHash ?? this.styleHash,
      z: z ?? this.z,
      x: x ?? this.x,
      y: y ?? this.y,
      relativePath: relativePath ?? this.relativePath,
      contentType: contentType ?? this.contentType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (styleHash.present) {
      map['style_hash'] = Variable<String>(styleHash.value);
    }
    if (z.present) {
      map['z'] = Variable<int>(z.value);
    }
    if (x.present) {
      map['x'] = Variable<int>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<int>(y.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (contentType.present) {
      map['content_type'] = Variable<String>(contentType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineTileEntriesCompanion(')
          ..write('id: $id, ')
          ..write('styleHash: $styleHash, ')
          ..write('z: $z, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('relativePath: $relativePath, ')
          ..write('contentType: $contentType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }
}

class $LookupCacheTable extends LookupCache
    with TableInfo<$LookupCacheTable, DbLookupCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LookupCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchMeta = const VerificationMeta('search');
  @override
  late final GeneratedColumn<String> search = GeneratedColumn<String>(
    'search',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    cacheKey,
    payload,
    search,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lookup_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbLookupCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('search')) {
      context.handle(
        _searchMeta,
        search.isAcceptableOrUnknown(data['search']!, _searchMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, cacheKey};
  @override
  DbLookupCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbLookupCacheEntry(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      search: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $LookupCacheTable createAlias(String alias) {
    return $LookupCacheTable(attachedDatabase, alias);
  }
}

class DbLookupCacheEntry extends DataClass
    implements Insertable<DbLookupCacheEntry> {
  final String kind;
  final String cacheKey;
  final String payload;
  final String search;
  final DateTime cachedAt;
  const DbLookupCacheEntry({
    required this.kind,
    required this.cacheKey,
    required this.payload,
    required this.search,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload'] = Variable<String>(payload);
    map['search'] = Variable<String>(search);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  LookupCacheCompanion toCompanion(bool nullToAbsent) {
    return LookupCacheCompanion(
      kind: Value(kind),
      cacheKey: Value(cacheKey),
      payload: Value(payload),
      search: Value(search),
      cachedAt: Value(cachedAt),
    );
  }

  factory DbLookupCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbLookupCacheEntry(
      kind: serializer.fromJson<String>(json['kind']),
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payload: serializer.fromJson<String>(json['payload']),
      search: serializer.fromJson<String>(json['search']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payload': serializer.toJson<String>(payload),
      'search': serializer.toJson<String>(search),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  DbLookupCacheEntry copyWith({
    String? kind,
    String? cacheKey,
    String? payload,
    String? search,
    DateTime? cachedAt,
  }) => DbLookupCacheEntry(
    kind: kind ?? this.kind,
    cacheKey: cacheKey ?? this.cacheKey,
    payload: payload ?? this.payload,
    search: search ?? this.search,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  DbLookupCacheEntry copyWithCompanion(LookupCacheCompanion data) {
    return DbLookupCacheEntry(
      kind: data.kind.present ? data.kind.value : this.kind,
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      search: data.search.present ? data.search.value : this.search,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbLookupCacheEntry(')
          ..write('kind: $kind, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('search: $search, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, cacheKey, payload, search, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbLookupCacheEntry &&
          other.kind == this.kind &&
          other.cacheKey == this.cacheKey &&
          other.payload == this.payload &&
          other.search == this.search &&
          other.cachedAt == this.cachedAt);
}

class LookupCacheCompanion extends UpdateCompanion<DbLookupCacheEntry> {
  final Value<String> kind;
  final Value<String> cacheKey;
  final Value<String> payload;
  final Value<String> search;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const LookupCacheCompanion({
    this.kind = const Value.absent(),
    this.cacheKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.search = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LookupCacheCompanion.insert({
    required String kind,
    required String cacheKey,
    required String payload,
    this.search = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       cacheKey = Value(cacheKey),
       payload = Value(payload),
       cachedAt = Value(cachedAt);
  static Insertable<DbLookupCacheEntry> custom({
    Expression<String>? kind,
    Expression<String>? cacheKey,
    Expression<String>? payload,
    Expression<String>? search,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payload != null) 'payload': payload,
      if (search != null) 'search': search,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LookupCacheCompanion copyWith({
    Value<String>? kind,
    Value<String>? cacheKey,
    Value<String>? payload,
    Value<String>? search,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return LookupCacheCompanion(
      kind: kind ?? this.kind,
      cacheKey: cacheKey ?? this.cacheKey,
      payload: payload ?? this.payload,
      search: search ?? this.search,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (search.present) {
      map['search'] = Variable<String>(search.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LookupCacheCompanion(')
          ..write('kind: $kind, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('search: $search, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CutEntriesTable extends CutEntries
    with TableInfo<$CutEntriesTable, DbCutEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CutEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _parcelIdMeta = const VerificationMeta(
    'parcelId',
  );
  @override
  late final GeneratedColumn<int> parcelId = GeneratedColumn<int>(
    'parcel_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parcels (id)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _treesMeta = const VerificationMeta('trees');
  @override
  late final GeneratedColumn<int> trees = GeneratedColumn<int>(
    'trees',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<double> volume = GeneratedColumn<double>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parcelId,
    createdAt,
    trees,
    volume,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cut_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbCutEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('parcel_id')) {
      context.handle(
        _parcelIdMeta,
        parcelId.isAcceptableOrUnknown(data['parcel_id']!, _parcelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_parcelIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('trees')) {
      context.handle(
        _treesMeta,
        trees.isAcceptableOrUnknown(data['trees']!, _treesMeta),
      );
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbCutEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbCutEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      parcelId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parcel_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      trees: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trees'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}volume'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $CutEntriesTable createAlias(String alias) {
    return $CutEntriesTable(attachedDatabase, alias);
  }
}

class DbCutEntry extends DataClass implements Insertable<DbCutEntry> {
  final int id;
  final int parcelId;
  final DateTime createdAt;
  final int trees;
  final double volume;
  final String? note;
  const DbCutEntry({
    required this.id,
    required this.parcelId,
    required this.createdAt,
    required this.trees,
    required this.volume,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['parcel_id'] = Variable<int>(parcelId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['trees'] = Variable<int>(trees);
    map['volume'] = Variable<double>(volume);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  CutEntriesCompanion toCompanion(bool nullToAbsent) {
    return CutEntriesCompanion(
      id: Value(id),
      parcelId: Value(parcelId),
      createdAt: Value(createdAt),
      trees: Value(trees),
      volume: Value(volume),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory DbCutEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbCutEntry(
      id: serializer.fromJson<int>(json['id']),
      parcelId: serializer.fromJson<int>(json['parcelId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      trees: serializer.fromJson<int>(json['trees']),
      volume: serializer.fromJson<double>(json['volume']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'parcelId': serializer.toJson<int>(parcelId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'trees': serializer.toJson<int>(trees),
      'volume': serializer.toJson<double>(volume),
      'note': serializer.toJson<String?>(note),
    };
  }

  DbCutEntry copyWith({
    int? id,
    int? parcelId,
    DateTime? createdAt,
    int? trees,
    double? volume,
    Value<String?> note = const Value.absent(),
  }) => DbCutEntry(
    id: id ?? this.id,
    parcelId: parcelId ?? this.parcelId,
    createdAt: createdAt ?? this.createdAt,
    trees: trees ?? this.trees,
    volume: volume ?? this.volume,
    note: note.present ? note.value : this.note,
  );
  DbCutEntry copyWithCompanion(CutEntriesCompanion data) {
    return DbCutEntry(
      id: data.id.present ? data.id.value : this.id,
      parcelId: data.parcelId.present ? data.parcelId.value : this.parcelId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      trees: data.trees.present ? data.trees.value : this.trees,
      volume: data.volume.present ? data.volume.value : this.volume,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbCutEntry(')
          ..write('id: $id, ')
          ..write('parcelId: $parcelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('trees: $trees, ')
          ..write('volume: $volume, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, parcelId, createdAt, trees, volume, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbCutEntry &&
          other.id == this.id &&
          other.parcelId == this.parcelId &&
          other.createdAt == this.createdAt &&
          other.trees == this.trees &&
          other.volume == this.volume &&
          other.note == this.note);
}

class CutEntriesCompanion extends UpdateCompanion<DbCutEntry> {
  final Value<int> id;
  final Value<int> parcelId;
  final Value<DateTime> createdAt;
  final Value<int> trees;
  final Value<double> volume;
  final Value<String?> note;
  const CutEntriesCompanion({
    this.id = const Value.absent(),
    this.parcelId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.trees = const Value.absent(),
    this.volume = const Value.absent(),
    this.note = const Value.absent(),
  });
  CutEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int parcelId,
    required DateTime createdAt,
    this.trees = const Value.absent(),
    this.volume = const Value.absent(),
    this.note = const Value.absent(),
  }) : parcelId = Value(parcelId),
       createdAt = Value(createdAt);
  static Insertable<DbCutEntry> custom({
    Expression<int>? id,
    Expression<int>? parcelId,
    Expression<DateTime>? createdAt,
    Expression<int>? trees,
    Expression<double>? volume,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parcelId != null) 'parcel_id': parcelId,
      if (createdAt != null) 'created_at': createdAt,
      if (trees != null) 'trees': trees,
      if (volume != null) 'volume': volume,
      if (note != null) 'note': note,
    });
  }

  CutEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? parcelId,
    Value<DateTime>? createdAt,
    Value<int>? trees,
    Value<double>? volume,
    Value<String?>? note,
  }) {
    return CutEntriesCompanion(
      id: id ?? this.id,
      parcelId: parcelId ?? this.parcelId,
      createdAt: createdAt ?? this.createdAt,
      trees: trees ?? this.trees,
      volume: volume ?? this.volume,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (parcelId.present) {
      map['parcel_id'] = Variable<int>(parcelId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (trees.present) {
      map['trees'] = Variable<int>(trees.value);
    }
    if (volume.present) {
      map['volume'] = Variable<double>(volume.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CutEntriesCompanion(')
          ..write('id: $id, ')
          ..write('parcelId: $parcelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('trees: $trees, ')
          ..write('volume: $volume, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ParcelsTable parcels = $ParcelsTable(this);
  late final $LogBatchesTable logBatches = $LogBatchesTable(this);
  late final $LogEntriesTable logEntries = $LogEntriesTable(this);
  late final $MapLocationsTable mapLocations = $MapLocationsTable(this);
  late final $ImportedOverlaysTable importedOverlays = $ImportedOverlaysTable(
    this,
  );
  late final $HttpCacheTable httpCache = $HttpCacheTable(this);
  late final $OfflineTileStylesTable offlineTileStyles =
      $OfflineTileStylesTable(this);
  late final $OfflineTileEntriesTable offlineTileEntries =
      $OfflineTileEntriesTable(this);
  late final $LookupCacheTable lookupCache = $LookupCacheTable(this);
  late final $CutEntriesTable cutEntries = $CutEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    parcels,
    logBatches,
    logEntries,
    mapLocations,
    importedOverlays,
    httpCache,
    offlineTileStyles,
    offlineTileEntries,
    lookupCache,
    cutEntries,
  ];
}

typedef $$ParcelsTableCreateCompanionBuilder = ParcelsCompanion Function({
  Value<int> id,
  required String name,
  required String polygonJson,
  required DateTime createdAt,
  Value<int?> cadastralMunicipality,
  Value<String?> parcelNumber,
  Value<String?> owner,
  Value<String?> notes,
  Value<int> forestTypeIndex,
  Value<double> woodAllowance,
  Value<double> woodCut,
  Value<int> treesCut,
  Value<String?> shareId,
  Value<String?> shareEditToken,
  Value<String?> shareHash,
  Value<DateTime?> sharedAt,
  Value<DateTime?> shareExpiresAt,
});
typedef $$ParcelsTableUpdateCompanionBuilder = ParcelsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> polygonJson,
  Value<DateTime> createdAt,
  Value<int?> cadastralMunicipality,
  Value<String?> parcelNumber,
  Value<String?> owner,
  Value<String?> notes,
  Value<int> forestTypeIndex,
  Value<double> woodAllowance,
  Value<double> woodCut,
  Value<int> treesCut,
  Value<String?> shareId,
  Value<String?> shareEditToken,
  Value<String?> shareHash,
  Value<DateTime?> sharedAt,
  Value<DateTime?> shareExpiresAt,
});

final class $$ParcelsTableReferences
    extends BaseReferences<_$AppDatabase, $ParcelsTable, DbParcel> {
  $$ParcelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LogEntriesTable, List<DbLogEntry>>
  _logEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.logEntries,
    aliasName: 'parcels__id__log_entries__parcel_id',
  );

  $$LogEntriesTableProcessedTableManager get logEntriesRefs {
    final manager = $$LogEntriesTableTableManager(
      $_db,
      $_db.logEntries,
    ).filter((f) => f.parcelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_logEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MapLocationsTable, List<DbMapLocation>>
  _mapLocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mapLocations,
    aliasName: 'parcels__id__map_locations__parcel_id',
  );

  $$MapLocationsTableProcessedTableManager get mapLocationsRefs {
    final manager = $$MapLocationsTableTableManager(
      $_db,
      $_db.mapLocations,
    ).filter((f) => f.parcelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mapLocationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CutEntriesTable, List<DbCutEntry>>
  _cutEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cutEntries,
    aliasName: 'parcels__id__cut_entries__parcel_id',
  );

  $$CutEntriesTableProcessedTableManager get cutEntriesRefs {
    final manager = $$CutEntriesTableTableManager(
      $_db,
      $_db.cutEntries,
    ).filter((f) => f.parcelId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cutEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ParcelsTableFilterComposer
    extends Composer<_$AppDatabase, $ParcelsTable> {
  $$ParcelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get polygonJson => $composableBuilder(
    column: $table.polygonJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cadastralMunicipality => $composableBuilder(
    column: $table.cadastralMunicipality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parcelNumber => $composableBuilder(
    column: $table.parcelNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get forestTypeIndex => $composableBuilder(
    column: $table.forestTypeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get woodAllowance => $composableBuilder(
    column: $table.woodAllowance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get woodCut => $composableBuilder(
    column: $table.woodCut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get treesCut => $composableBuilder(
    column: $table.treesCut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareId => $composableBuilder(
    column: $table.shareId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareEditToken => $composableBuilder(
    column: $table.shareEditToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shareHash => $composableBuilder(
    column: $table.shareHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get shareExpiresAt => $composableBuilder(
    column: $table.shareExpiresAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> logEntriesRefs(
    Expression<bool> Function($$LogEntriesTableFilterComposer f) f,
  ) {
    final $$LogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logEntries,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.logEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mapLocationsRefs(
    Expression<bool> Function($$MapLocationsTableFilterComposer f) f,
  ) {
    final $$MapLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mapLocations,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MapLocationsTableFilterComposer(
            $db: $db,
            $table: $db.mapLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cutEntriesRefs(
    Expression<bool> Function($$CutEntriesTableFilterComposer f) f,
  ) {
    final $$CutEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cutEntries,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CutEntriesTableFilterComposer(
            $db: $db,
            $table: $db.cutEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParcelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParcelsTable> {
  $$ParcelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get polygonJson => $composableBuilder(
    column: $table.polygonJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cadastralMunicipality => $composableBuilder(
    column: $table.cadastralMunicipality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parcelNumber => $composableBuilder(
    column: $table.parcelNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get forestTypeIndex => $composableBuilder(
    column: $table.forestTypeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get woodAllowance => $composableBuilder(
    column: $table.woodAllowance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get woodCut => $composableBuilder(
    column: $table.woodCut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get treesCut => $composableBuilder(
    column: $table.treesCut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareId => $composableBuilder(
    column: $table.shareId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareEditToken => $composableBuilder(
    column: $table.shareEditToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shareHash => $composableBuilder(
    column: $table.shareHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sharedAt => $composableBuilder(
    column: $table.sharedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get shareExpiresAt => $composableBuilder(
    column: $table.shareExpiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParcelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParcelsTable> {
  $$ParcelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get polygonJson => $composableBuilder(
    column: $table.polygonJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get cadastralMunicipality => $composableBuilder(
    column: $table.cadastralMunicipality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parcelNumber => $composableBuilder(
    column: $table.parcelNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get forestTypeIndex => $composableBuilder(
    column: $table.forestTypeIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get woodAllowance => $composableBuilder(
    column: $table.woodAllowance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get woodCut =>
      $composableBuilder(column: $table.woodCut, builder: (column) => column);

  GeneratedColumn<int> get treesCut =>
      $composableBuilder(column: $table.treesCut, builder: (column) => column);

  GeneratedColumn<String> get shareId =>
      $composableBuilder(column: $table.shareId, builder: (column) => column);

  GeneratedColumn<String> get shareEditToken => $composableBuilder(
    column: $table.shareEditToken,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shareHash =>
      $composableBuilder(column: $table.shareHash, builder: (column) => column);

  GeneratedColumn<DateTime> get sharedAt =>
      $composableBuilder(column: $table.sharedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get shareExpiresAt => $composableBuilder(
    column: $table.shareExpiresAt,
    builder: (column) => column,
  );

  Expression<T> logEntriesRefs<T extends Object>(
    Expression<T> Function($$LogEntriesTableAnnotationComposer a) f,
  ) {
    final $$LogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logEntries,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.logEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mapLocationsRefs<T extends Object>(
    Expression<T> Function($$MapLocationsTableAnnotationComposer a) f,
  ) {
    final $$MapLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mapLocations,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MapLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.mapLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cutEntriesRefs<T extends Object>(
    Expression<T> Function($$CutEntriesTableAnnotationComposer a) f,
  ) {
    final $$CutEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cutEntries,
      getReferencedColumn: (t) => t.parcelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CutEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.cutEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParcelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParcelsTable,
          DbParcel,
          $$ParcelsTableFilterComposer,
          $$ParcelsTableOrderingComposer,
          $$ParcelsTableAnnotationComposer,
          $$ParcelsTableCreateCompanionBuilder,
          $$ParcelsTableUpdateCompanionBuilder,
          (DbParcel, $$ParcelsTableReferences),
          DbParcel,
          PrefetchHooks Function({
            bool logEntriesRefs,
            bool mapLocationsRefs,
            bool cutEntriesRefs,
          })
        > {
  $$ParcelsTableTableManager(_$AppDatabase db, $ParcelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParcelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParcelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParcelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> polygonJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> cadastralMunicipality = const Value.absent(),
                Value<String?> parcelNumber = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> forestTypeIndex = const Value.absent(),
                Value<double> woodAllowance = const Value.absent(),
                Value<double> woodCut = const Value.absent(),
                Value<int> treesCut = const Value.absent(),
                Value<String?> shareId = const Value.absent(),
                Value<String?> shareEditToken = const Value.absent(),
                Value<String?> shareHash = const Value.absent(),
                Value<DateTime?> sharedAt = const Value.absent(),
                Value<DateTime?> shareExpiresAt = const Value.absent(),
              }) => ParcelsCompanion(
                id: id,
                name: name,
                polygonJson: polygonJson,
                createdAt: createdAt,
                cadastralMunicipality: cadastralMunicipality,
                parcelNumber: parcelNumber,
                owner: owner,
                notes: notes,
                forestTypeIndex: forestTypeIndex,
                woodAllowance: woodAllowance,
                woodCut: woodCut,
                treesCut: treesCut,
                shareId: shareId,
                shareEditToken: shareEditToken,
                shareHash: shareHash,
                sharedAt: sharedAt,
                shareExpiresAt: shareExpiresAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String polygonJson,
                required DateTime createdAt,
                Value<int?> cadastralMunicipality = const Value.absent(),
                Value<String?> parcelNumber = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> forestTypeIndex = const Value.absent(),
                Value<double> woodAllowance = const Value.absent(),
                Value<double> woodCut = const Value.absent(),
                Value<int> treesCut = const Value.absent(),
                Value<String?> shareId = const Value.absent(),
                Value<String?> shareEditToken = const Value.absent(),
                Value<String?> shareHash = const Value.absent(),
                Value<DateTime?> sharedAt = const Value.absent(),
                Value<DateTime?> shareExpiresAt = const Value.absent(),
              }) => ParcelsCompanion.insert(
                id: id,
                name: name,
                polygonJson: polygonJson,
                createdAt: createdAt,
                cadastralMunicipality: cadastralMunicipality,
                parcelNumber: parcelNumber,
                owner: owner,
                notes: notes,
                forestTypeIndex: forestTypeIndex,
                woodAllowance: woodAllowance,
                woodCut: woodCut,
                treesCut: treesCut,
                shareId: shareId,
                shareEditToken: shareEditToken,
                shareHash: shareHash,
                sharedAt: sharedAt,
                shareExpiresAt: shareExpiresAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParcelsTable, DbParcel>(table),
                  $$ParcelsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                logEntriesRefs = false,
                mapLocationsRefs = false,
                cutEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (logEntriesRefs) db.logEntries,
                    if (mapLocationsRefs) db.mapLocations,
                    if (cutEntriesRefs) db.cutEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (logEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbParcel,
                          $ParcelsTable,
                          DbLogEntry,
                          $LogEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParcelsTableReferences
                              ._logEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParcelsTableReferences(
                                db,
                                table,
                                p0,
                              ).logEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'parcel_id',
                          typedResults: items,
                        ),
                      if (mapLocationsRefs)
                        await $_getPrefetchedDataByColumns<
                          DbParcel,
                          $ParcelsTable,
                          DbMapLocation,
                          $MapLocationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParcelsTableReferences
                              ._mapLocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParcelsTableReferences(
                                db,
                                table,
                                p0,
                              ).mapLocationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'parcel_id',
                          typedResults: items,
                        ),
                      if (cutEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          DbParcel,
                          $ParcelsTable,
                          DbCutEntry,
                          $CutEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParcelsTableReferences
                              ._cutEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParcelsTableReferences(
                                db,
                                table,
                                p0,
                              ).cutEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'parcel_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ParcelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParcelsTable,
      DbParcel,
      $$ParcelsTableFilterComposer,
      $$ParcelsTableOrderingComposer,
      $$ParcelsTableAnnotationComposer,
      $$ParcelsTableCreateCompanionBuilder,
      $$ParcelsTableUpdateCompanionBuilder,
      (DbParcel, $$ParcelsTableReferences),
      DbParcel,
      PrefetchHooks Function({
        bool logEntriesRefs,
        bool mapLocationsRefs,
        bool cutEntriesRefs,
      })
    >;
typedef $$LogBatchesTableCreateCompanionBuilder = LogBatchesCompanion Function({
  Value<int> id,
  Value<String?> owner,
  Value<String?> notes,
  Value<double?> latitude,
  Value<double?> longitude,
  required double totalVolume,
  required int logCount,
  required DateTime createdAt,
});
typedef $$LogBatchesTableUpdateCompanionBuilder = LogBatchesCompanion Function({
  Value<int> id,
  Value<String?> owner,
  Value<String?> notes,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double> totalVolume,
  Value<int> logCount,
  Value<DateTime> createdAt,
});

final class $$LogBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $LogBatchesTable, DbLogBatch> {
  $$LogBatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LogEntriesTable, List<DbLogEntry>>
  _logEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.logEntries,
    aliasName: 'log_batches__id__log_entries__batch_id',
  );

  $$LogEntriesTableProcessedTableManager get logEntriesRefs {
    final manager = $$LogEntriesTableTableManager(
      $_db,
      $_db.logEntries,
    ).filter((f) => f.batchId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_logEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LogBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $LogBatchesTable> {
  $$LogBatchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalVolume => $composableBuilder(
    column: $table.totalVolume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get logCount => $composableBuilder(
    column: $table.logCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> logEntriesRefs(
    Expression<bool> Function($$LogEntriesTableFilterComposer f) f,
  ) {
    final $$LogEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logEntries,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogEntriesTableFilterComposer(
            $db: $db,
            $table: $db.logEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LogBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $LogBatchesTable> {
  $$LogBatchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalVolume => $composableBuilder(
    column: $table.totalVolume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get logCount => $composableBuilder(
    column: $table.logCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LogBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogBatchesTable> {
  $$LogBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get totalVolume => $composableBuilder(
    column: $table.totalVolume,
    builder: (column) => column,
  );

  GeneratedColumn<int> get logCount =>
      $composableBuilder(column: $table.logCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> logEntriesRefs<T extends Object>(
    Expression<T> Function($$LogEntriesTableAnnotationComposer a) f,
  ) {
    final $$LogEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logEntries,
      getReferencedColumn: (t) => t.batchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.logEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LogBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogBatchesTable,
          DbLogBatch,
          $$LogBatchesTableFilterComposer,
          $$LogBatchesTableOrderingComposer,
          $$LogBatchesTableAnnotationComposer,
          $$LogBatchesTableCreateCompanionBuilder,
          $$LogBatchesTableUpdateCompanionBuilder,
          (DbLogBatch, $$LogBatchesTableReferences),
          DbLogBatch,
          PrefetchHooks Function({bool logEntriesRefs})
        > {
  $$LogBatchesTableTableManager(_$AppDatabase db, $LogBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double> totalVolume = const Value.absent(),
                Value<int> logCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LogBatchesCompanion(
                id: id,
                owner: owner,
                notes: notes,
                latitude: latitude,
                longitude: longitude,
                totalVolume: totalVolume,
                logCount: logCount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> owner = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                required double totalVolume,
                required int logCount,
                required DateTime createdAt,
              }) => LogBatchesCompanion.insert(
                id: id,
                owner: owner,
                notes: notes,
                latitude: latitude,
                longitude: longitude,
                totalVolume: totalVolume,
                logCount: logCount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogBatchesTable, DbLogBatch>(table),
                  $$LogBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({logEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (logEntriesRefs) db.logEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (logEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbLogBatch,
                      $LogBatchesTable,
                      DbLogEntry,
                      $LogEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$LogBatchesTableReferences
                          ._logEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$LogBatchesTableReferences(
                            db,
                            table,
                            p0,
                          ).logEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'batch_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LogBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogBatchesTable,
      DbLogBatch,
      $$LogBatchesTableFilterComposer,
      $$LogBatchesTableOrderingComposer,
      $$LogBatchesTableAnnotationComposer,
      $$LogBatchesTableCreateCompanionBuilder,
      $$LogBatchesTableUpdateCompanionBuilder,
      (DbLogBatch, $$LogBatchesTableReferences),
      DbLogBatch,
      PrefetchHooks Function({bool logEntriesRefs})
    >;
typedef $$LogEntriesTableCreateCompanionBuilder = LogEntriesCompanion Function({
  Value<int> id,
  Value<double?> diameter,
  Value<double?> length,
  required double volume,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> notes,
  Value<String?> species,
  required DateTime createdAt,
  Value<int?> batchId,
  Value<int?> parcelId,
});
typedef $$LogEntriesTableUpdateCompanionBuilder = LogEntriesCompanion Function({
  Value<int> id,
  Value<double?> diameter,
  Value<double?> length,
  Value<double> volume,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> notes,
  Value<String?> species,
  Value<DateTime> createdAt,
  Value<int?> batchId,
  Value<int?> parcelId,
});

final class $$LogEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $LogEntriesTable, DbLogEntry> {
  $$LogEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LogBatchesTable _batchIdTable(_$AppDatabase db) =>
      db.logBatches.createAlias('log_entries__batch_id__log_batches__id');

  $$LogBatchesTableProcessedTableManager? get batchId {
    final $_column = $_itemColumn<int>('batch_id');
    if ($_column == null) return null;
    final manager = $$LogBatchesTableTableManager(
      $_db,
      $_db.logBatches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_batchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ParcelsTable _parcelIdTable(_$AppDatabase db) =>
      db.parcels.createAlias('log_entries__parcel_id__parcels__id');

  $$ParcelsTableProcessedTableManager? get parcelId {
    final $_column = $_itemColumn<int>('parcel_id');
    if ($_column == null) return null;
    final manager = $$ParcelsTableTableManager(
      $_db,
      $_db.parcels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parcelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LogEntriesTable> {
  $$LogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get diameter => $composableBuilder(
    column: $table.diameter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$LogBatchesTableFilterComposer get batchId {
    final $$LogBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.logBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogBatchesTableFilterComposer(
            $db: $db,
            $table: $db.logBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParcelsTableFilterComposer get parcelId {
    final $$ParcelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableFilterComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LogEntriesTable> {
  $$LogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get diameter => $composableBuilder(
    column: $table.diameter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$LogBatchesTableOrderingComposer get batchId {
    final $$LogBatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.logBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogBatchesTableOrderingComposer(
            $db: $db,
            $table: $db.logBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParcelsTableOrderingComposer get parcelId {
    final $$ParcelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableOrderingComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogEntriesTable> {
  $$LogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get diameter =>
      $composableBuilder(column: $table.diameter, builder: (column) => column);

  GeneratedColumn<double> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$LogBatchesTableAnnotationComposer get batchId {
    final $$LogBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.batchId,
      referencedTable: $db.logBatches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.logBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParcelsTableAnnotationComposer get parcelId {
    final $$ParcelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableAnnotationComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogEntriesTable,
          DbLogEntry,
          $$LogEntriesTableFilterComposer,
          $$LogEntriesTableOrderingComposer,
          $$LogEntriesTableAnnotationComposer,
          $$LogEntriesTableCreateCompanionBuilder,
          $$LogEntriesTableUpdateCompanionBuilder,
          (DbLogEntry, $$LogEntriesTableReferences),
          DbLogEntry,
          PrefetchHooks Function({bool batchId, bool parcelId})
        > {
  $$LogEntriesTableTableManager(_$AppDatabase db, $LogEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> diameter = const Value.absent(),
                Value<double?> length = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> species = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> batchId = const Value.absent(),
                Value<int?> parcelId = const Value.absent(),
              }) => LogEntriesCompanion(
                id: id,
                diameter: diameter,
                length: length,
                volume: volume,
                latitude: latitude,
                longitude: longitude,
                notes: notes,
                species: species,
                createdAt: createdAt,
                batchId: batchId,
                parcelId: parcelId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> diameter = const Value.absent(),
                Value<double?> length = const Value.absent(),
                required double volume,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> species = const Value.absent(),
                required DateTime createdAt,
                Value<int?> batchId = const Value.absent(),
                Value<int?> parcelId = const Value.absent(),
              }) => LogEntriesCompanion.insert(
                id: id,
                diameter: diameter,
                length: length,
                volume: volume,
                latitude: latitude,
                longitude: longitude,
                notes: notes,
                species: species,
                createdAt: createdAt,
                batchId: batchId,
                parcelId: parcelId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogEntriesTable, DbLogEntry>(table),
                  $$LogEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({batchId = false, parcelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (batchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.batchId,
                        referencedTable: $$LogEntriesTableReferences
                            ._batchIdTable(db),
                        referencedColumn: $$LogEntriesTableReferences
                            ._batchIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (parcelId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parcelId,
                        referencedTable: $$LogEntriesTableReferences
                            ._parcelIdTable(db),
                        referencedColumn: $$LogEntriesTableReferences
                            ._parcelIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogEntriesTable,
      DbLogEntry,
      $$LogEntriesTableFilterComposer,
      $$LogEntriesTableOrderingComposer,
      $$LogEntriesTableAnnotationComposer,
      $$LogEntriesTableCreateCompanionBuilder,
      $$LogEntriesTableUpdateCompanionBuilder,
      (DbLogEntry, $$LogEntriesTableReferences),
      DbLogEntry,
      PrefetchHooks Function({bool batchId, bool parcelId})
    >;
typedef $$MapLocationsTableCreateCompanionBuilder =
    MapLocationsCompanion Function({
      Value<int> id,
      required String name,
      required double latitude,
      required double longitude,
      Value<int> typeIndex,
      required DateTime createdAt,
      Value<int?> parcelId,
      Value<String?> sourceShareId,
    });
typedef $$MapLocationsTableUpdateCompanionBuilder =
    MapLocationsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> latitude,
      Value<double> longitude,
      Value<int> typeIndex,
      Value<DateTime> createdAt,
      Value<int?> parcelId,
      Value<String?> sourceShareId,
    });

final class $$MapLocationsTableReferences
    extends BaseReferences<_$AppDatabase, $MapLocationsTable, DbMapLocation> {
  $$MapLocationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParcelsTable _parcelIdTable(_$AppDatabase db) =>
      db.parcels.createAlias('map_locations__parcel_id__parcels__id');

  $$ParcelsTableProcessedTableManager? get parcelId {
    final $_column = $_itemColumn<int>('parcel_id');
    if ($_column == null) return null;
    final manager = $$ParcelsTableTableManager(
      $_db,
      $_db.parcels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parcelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MapLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $MapLocationsTable> {
  $$MapLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typeIndex => $composableBuilder(
    column: $table.typeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceShareId => $composableBuilder(
    column: $table.sourceShareId,
    builder: (column) => ColumnFilters(column),
  );

  $$ParcelsTableFilterComposer get parcelId {
    final $$ParcelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableFilterComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $MapLocationsTable> {
  $$MapLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typeIndex => $composableBuilder(
    column: $table.typeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceShareId => $composableBuilder(
    column: $table.sourceShareId,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParcelsTableOrderingComposer get parcelId {
    final $$ParcelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableOrderingComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MapLocationsTable> {
  $$MapLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get typeIndex =>
      $composableBuilder(column: $table.typeIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get sourceShareId => $composableBuilder(
    column: $table.sourceShareId,
    builder: (column) => column,
  );

  $$ParcelsTableAnnotationComposer get parcelId {
    final $$ParcelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableAnnotationComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MapLocationsTable,
          DbMapLocation,
          $$MapLocationsTableFilterComposer,
          $$MapLocationsTableOrderingComposer,
          $$MapLocationsTableAnnotationComposer,
          $$MapLocationsTableCreateCompanionBuilder,
          $$MapLocationsTableUpdateCompanionBuilder,
          (DbMapLocation, $$MapLocationsTableReferences),
          DbMapLocation,
          PrefetchHooks Function({bool parcelId})
        > {
  $$MapLocationsTableTableManager(_$AppDatabase db, $MapLocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MapLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MapLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MapLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<int> typeIndex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int?> parcelId = const Value.absent(),
                Value<String?> sourceShareId = const Value.absent(),
              }) => MapLocationsCompanion(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                typeIndex: typeIndex,
                createdAt: createdAt,
                parcelId: parcelId,
                sourceShareId: sourceShareId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double latitude,
                required double longitude,
                Value<int> typeIndex = const Value.absent(),
                required DateTime createdAt,
                Value<int?> parcelId = const Value.absent(),
                Value<String?> sourceShareId = const Value.absent(),
              }) => MapLocationsCompanion.insert(
                id: id,
                name: name,
                latitude: latitude,
                longitude: longitude,
                typeIndex: typeIndex,
                createdAt: createdAt,
                parcelId: parcelId,
                sourceShareId: sourceShareId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MapLocationsTable, DbMapLocation>(table),
                  $$MapLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({parcelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (parcelId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parcelId,
                        referencedTable: $$MapLocationsTableReferences
                            ._parcelIdTable(db),
                        referencedColumn: $$MapLocationsTableReferences
                            ._parcelIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MapLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MapLocationsTable,
      DbMapLocation,
      $$MapLocationsTableFilterComposer,
      $$MapLocationsTableOrderingComposer,
      $$MapLocationsTableAnnotationComposer,
      $$MapLocationsTableCreateCompanionBuilder,
      $$MapLocationsTableUpdateCompanionBuilder,
      (DbMapLocation, $$MapLocationsTableReferences),
      DbMapLocation,
      PrefetchHooks Function({bool parcelId})
    >;
typedef $$ImportedOverlaysTableCreateCompanionBuilder =
    ImportedOverlaysCompanion Function({
      Value<int> id,
      required String name,
      required String layerName,
      required String geometryType,
      required String geometryJson,
      Value<String?> properties,
      required int colorValue,
      Value<bool> visible,
      required DateTime createdAt,
    });
typedef $$ImportedOverlaysTableUpdateCompanionBuilder =
    ImportedOverlaysCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> layerName,
      Value<String> geometryType,
      Value<String> geometryJson,
      Value<String?> properties,
      Value<int> colorValue,
      Value<bool> visible,
      Value<DateTime> createdAt,
    });

class $$ImportedOverlaysTableFilterComposer
    extends Composer<_$AppDatabase, $ImportedOverlaysTable> {
  $$ImportedOverlaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get layerName => $composableBuilder(
    column: $table.layerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryType => $composableBuilder(
    column: $table.geometryType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportedOverlaysTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportedOverlaysTable> {
  $$ImportedOverlaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get layerName => $composableBuilder(
    column: $table.layerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryType => $composableBuilder(
    column: $table.geometryType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get visible => $composableBuilder(
    column: $table.visible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportedOverlaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportedOverlaysTable> {
  $$ImportedOverlaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get layerName =>
      $composableBuilder(column: $table.layerName, builder: (column) => column);

  GeneratedColumn<String> get geometryType => $composableBuilder(
    column: $table.geometryType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get geometryJson => $composableBuilder(
    column: $table.geometryJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get visible =>
      $composableBuilder(column: $table.visible, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ImportedOverlaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportedOverlaysTable,
          DbImportedOverlay,
          $$ImportedOverlaysTableFilterComposer,
          $$ImportedOverlaysTableOrderingComposer,
          $$ImportedOverlaysTableAnnotationComposer,
          $$ImportedOverlaysTableCreateCompanionBuilder,
          $$ImportedOverlaysTableUpdateCompanionBuilder,
          (
            DbImportedOverlay,
            BaseReferences<
              _$AppDatabase,
              $ImportedOverlaysTable,
              DbImportedOverlay
            >,
          ),
          DbImportedOverlay,
          PrefetchHooks Function()
        > {
  $$ImportedOverlaysTableTableManager(
    _$AppDatabase db,
    $ImportedOverlaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportedOverlaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportedOverlaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportedOverlaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> layerName = const Value.absent(),
                Value<String> geometryType = const Value.absent(),
                Value<String> geometryJson = const Value.absent(),
                Value<String?> properties = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<bool> visible = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ImportedOverlaysCompanion(
                id: id,
                name: name,
                layerName: layerName,
                geometryType: geometryType,
                geometryJson: geometryJson,
                properties: properties,
                colorValue: colorValue,
                visible: visible,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String layerName,
                required String geometryType,
                required String geometryJson,
                Value<String?> properties = const Value.absent(),
                required int colorValue,
                Value<bool> visible = const Value.absent(),
                required DateTime createdAt,
              }) => ImportedOverlaysCompanion.insert(
                id: id,
                name: name,
                layerName: layerName,
                geometryType: geometryType,
                geometryJson: geometryJson,
                properties: properties,
                colorValue: colorValue,
                visible: visible,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImportedOverlaysTable, DbImportedOverlay>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ImportedOverlaysTable,
                    DbImportedOverlay
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportedOverlaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportedOverlaysTable,
      DbImportedOverlay,
      $$ImportedOverlaysTableFilterComposer,
      $$ImportedOverlaysTableOrderingComposer,
      $$ImportedOverlaysTableAnnotationComposer,
      $$ImportedOverlaysTableCreateCompanionBuilder,
      $$ImportedOverlaysTableUpdateCompanionBuilder,
      (
        DbImportedOverlay,
        BaseReferences<
          _$AppDatabase,
          $ImportedOverlaysTable,
          DbImportedOverlay
        >,
      ),
      DbImportedOverlay,
      PrefetchHooks Function()
    >;
typedef $$HttpCacheTableCreateCompanionBuilder = HttpCacheCompanion Function({
  Value<int> id,
  required String urlHash,
  required String url,
  required String responseBody,
  required int statusCode,
  required DateTime cachedAt,
});
typedef $$HttpCacheTableUpdateCompanionBuilder = HttpCacheCompanion Function({
  Value<int> id,
  Value<String> urlHash,
  Value<String> url,
  Value<String> responseBody,
  Value<int> statusCode,
  Value<DateTime> cachedAt,
});

class $$HttpCacheTableFilterComposer
    extends Composer<_$AppDatabase, $HttpCacheTable> {
  $$HttpCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urlHash => $composableBuilder(
    column: $table.urlHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HttpCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $HttpCacheTable> {
  $$HttpCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urlHash => $composableBuilder(
    column: $table.urlHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HttpCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $HttpCacheTable> {
  $$HttpCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get urlHash =>
      $composableBuilder(column: $table.urlHash, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$HttpCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HttpCacheTable,
          DbHttpCacheEntry,
          $$HttpCacheTableFilterComposer,
          $$HttpCacheTableOrderingComposer,
          $$HttpCacheTableAnnotationComposer,
          $$HttpCacheTableCreateCompanionBuilder,
          $$HttpCacheTableUpdateCompanionBuilder,
          (
            DbHttpCacheEntry,
            BaseReferences<_$AppDatabase, $HttpCacheTable, DbHttpCacheEntry>,
          ),
          DbHttpCacheEntry,
          PrefetchHooks Function()
        > {
  $$HttpCacheTableTableManager(_$AppDatabase db, $HttpCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HttpCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HttpCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HttpCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> urlHash = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> responseBody = const Value.absent(),
                Value<int> statusCode = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
              }) => HttpCacheCompanion(
                id: id,
                urlHash: urlHash,
                url: url,
                responseBody: responseBody,
                statusCode: statusCode,
                cachedAt: cachedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String urlHash,
                required String url,
                required String responseBody,
                required int statusCode,
                required DateTime cachedAt,
              }) => HttpCacheCompanion.insert(
                id: id,
                urlHash: urlHash,
                url: url,
                responseBody: responseBody,
                statusCode: statusCode,
                cachedAt: cachedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HttpCacheTable, DbHttpCacheEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HttpCacheTable,
                    DbHttpCacheEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HttpCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HttpCacheTable,
      DbHttpCacheEntry,
      $$HttpCacheTableFilterComposer,
      $$HttpCacheTableOrderingComposer,
      $$HttpCacheTableAnnotationComposer,
      $$HttpCacheTableCreateCompanionBuilder,
      $$HttpCacheTableUpdateCompanionBuilder,
      (
        DbHttpCacheEntry,
        BaseReferences<_$AppDatabase, $HttpCacheTable, DbHttpCacheEntry>,
      ),
      DbHttpCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$OfflineTileStylesTableCreateCompanionBuilder =
    OfflineTileStylesCompanion Function({
      required String styleHash,
      required String displayName,
      required String urlTemplate,
      Value<String?> regionJson,
      Value<int> tileCount,
      Value<int> sizeBytes,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OfflineTileStylesTableUpdateCompanionBuilder =
    OfflineTileStylesCompanion Function({
      Value<String> styleHash,
      Value<String> displayName,
      Value<String> urlTemplate,
      Value<String?> regionJson,
      Value<int> tileCount,
      Value<int> sizeBytes,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$OfflineTileStylesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OfflineTileStylesTable,
          DbOfflineTileStyle
        > {
  $$OfflineTileStylesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$OfflineTileEntriesTable, List<DbOfflineTileEntry>>
  _offlineTileEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.offlineTileEntries,
        aliasName:
            'offline_tile_styles__style_hash__offline_tile_entries__style_hash',
      );

  $$OfflineTileEntriesTableProcessedTableManager get offlineTileEntriesRefs {
    final manager =
        $$OfflineTileEntriesTableTableManager(
          $_db,
          $_db.offlineTileEntries,
        ).filter(
          (f) => f.styleHash.styleHash.sqlEquals(
            $_itemColumn<String>('style_hash')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _offlineTileEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OfflineTileStylesTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineTileStylesTable> {
  $$OfflineTileStylesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get styleHash => $composableBuilder(
    column: $table.styleHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urlTemplate => $composableBuilder(
    column: $table.urlTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regionJson => $composableBuilder(
    column: $table.regionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tileCount => $composableBuilder(
    column: $table.tileCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> offlineTileEntriesRefs(
    Expression<bool> Function($$OfflineTileEntriesTableFilterComposer f) f,
  ) {
    final $$OfflineTileEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleHash,
      referencedTable: $db.offlineTileEntries,
      getReferencedColumn: (t) => t.styleHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OfflineTileEntriesTableFilterComposer(
            $db: $db,
            $table: $db.offlineTileEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OfflineTileStylesTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineTileStylesTable> {
  $$OfflineTileStylesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get styleHash => $composableBuilder(
    column: $table.styleHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urlTemplate => $composableBuilder(
    column: $table.urlTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regionJson => $composableBuilder(
    column: $table.regionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tileCount => $composableBuilder(
    column: $table.tileCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineTileStylesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineTileStylesTable> {
  $$OfflineTileStylesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get styleHash =>
      $composableBuilder(column: $table.styleHash, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get urlTemplate => $composableBuilder(
    column: $table.urlTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get regionJson => $composableBuilder(
    column: $table.regionJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tileCount =>
      $composableBuilder(column: $table.tileCount, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> offlineTileEntriesRefs<T extends Object>(
    Expression<T> Function($$OfflineTileEntriesTableAnnotationComposer a) f,
  ) {
    final $$OfflineTileEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.styleHash,
          referencedTable: $db.offlineTileEntries,
          getReferencedColumn: (t) => t.styleHash,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineTileEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.offlineTileEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OfflineTileStylesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineTileStylesTable,
          DbOfflineTileStyle,
          $$OfflineTileStylesTableFilterComposer,
          $$OfflineTileStylesTableOrderingComposer,
          $$OfflineTileStylesTableAnnotationComposer,
          $$OfflineTileStylesTableCreateCompanionBuilder,
          $$OfflineTileStylesTableUpdateCompanionBuilder,
          (DbOfflineTileStyle, $$OfflineTileStylesTableReferences),
          DbOfflineTileStyle,
          PrefetchHooks Function({bool offlineTileEntriesRefs})
        > {
  $$OfflineTileStylesTableTableManager(
    _$AppDatabase db,
    $OfflineTileStylesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineTileStylesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineTileStylesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineTileStylesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> styleHash = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> urlTemplate = const Value.absent(),
                Value<String?> regionJson = const Value.absent(),
                Value<int> tileCount = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineTileStylesCompanion(
                styleHash: styleHash,
                displayName: displayName,
                urlTemplate: urlTemplate,
                regionJson: regionJson,
                tileCount: tileCount,
                sizeBytes: sizeBytes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String styleHash,
                required String displayName,
                required String urlTemplate,
                Value<String?> regionJson = const Value.absent(),
                Value<int> tileCount = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OfflineTileStylesCompanion.insert(
                styleHash: styleHash,
                displayName: displayName,
                urlTemplate: urlTemplate,
                regionJson: regionJson,
                tileCount: tileCount,
                sizeBytes: sizeBytes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineTileStylesTable, DbOfflineTileStyle>(
                    table,
                  ),
                  $$OfflineTileStylesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({offlineTileEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (offlineTileEntriesRefs) db.offlineTileEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (offlineTileEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbOfflineTileStyle,
                      $OfflineTileStylesTable,
                      DbOfflineTileEntry,
                      $OfflineTileEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$OfflineTileStylesTableReferences
                          ._offlineTileEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OfflineTileStylesTableReferences(
                            db,
                            table,
                            p0,
                          ).offlineTileEntriesRefs,
                      currentColumn: 'style_hash',
                      referencedColumn: 'style_hash',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OfflineTileStylesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineTileStylesTable,
      DbOfflineTileStyle,
      $$OfflineTileStylesTableFilterComposer,
      $$OfflineTileStylesTableOrderingComposer,
      $$OfflineTileStylesTableAnnotationComposer,
      $$OfflineTileStylesTableCreateCompanionBuilder,
      $$OfflineTileStylesTableUpdateCompanionBuilder,
      (DbOfflineTileStyle, $$OfflineTileStylesTableReferences),
      DbOfflineTileStyle,
      PrefetchHooks Function({bool offlineTileEntriesRefs})
    >;
typedef $$OfflineTileEntriesTableCreateCompanionBuilder =
    OfflineTileEntriesCompanion Function({
      Value<int> id,
      required String styleHash,
      required int z,
      required int x,
      required int y,
      Value<String?> relativePath,
      Value<String?> contentType,
      required int sizeBytes,
      required DateTime cachedAt,
    });
typedef $$OfflineTileEntriesTableUpdateCompanionBuilder =
    OfflineTileEntriesCompanion Function({
      Value<int> id,
      Value<String> styleHash,
      Value<int> z,
      Value<int> x,
      Value<int> y,
      Value<String?> relativePath,
      Value<String?> contentType,
      Value<int> sizeBytes,
      Value<DateTime> cachedAt,
    });

final class $$OfflineTileEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OfflineTileEntriesTable,
          DbOfflineTileEntry
        > {
  $$OfflineTileEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OfflineTileStylesTable _styleHashTable(_$AppDatabase db) =>
      db.offlineTileStyles.createAlias(
        'offline_tile_entries__style_hash__offline_tile_styles__style_hash',
      );

  $$OfflineTileStylesTableProcessedTableManager get styleHash {
    final $_column = $_itemColumn<String>('style_hash')!;

    final manager = $$OfflineTileStylesTableTableManager(
      $_db,
      $_db.offlineTileStyles,
    ).filter((f) => f.styleHash.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_styleHashTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OfflineTileEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineTileEntriesTable> {
  $$OfflineTileEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get z => $composableBuilder(
    column: $table.z,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$OfflineTileStylesTableFilterComposer get styleHash {
    final $$OfflineTileStylesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleHash,
      referencedTable: $db.offlineTileStyles,
      getReferencedColumn: (t) => t.styleHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OfflineTileStylesTableFilterComposer(
            $db: $db,
            $table: $db.offlineTileStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OfflineTileEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineTileEntriesTable> {
  $$OfflineTileEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get z => $composableBuilder(
    column: $table.z,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OfflineTileStylesTableOrderingComposer get styleHash {
    final $$OfflineTileStylesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.styleHash,
      referencedTable: $db.offlineTileStyles,
      getReferencedColumn: (t) => t.styleHash,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OfflineTileStylesTableOrderingComposer(
            $db: $db,
            $table: $db.offlineTileStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OfflineTileEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineTileEntriesTable> {
  $$OfflineTileEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get z =>
      $composableBuilder(column: $table.z, builder: (column) => column);

  GeneratedColumn<int> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<int> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentType => $composableBuilder(
    column: $table.contentType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  $$OfflineTileStylesTableAnnotationComposer get styleHash {
    final $$OfflineTileStylesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.styleHash,
          referencedTable: $db.offlineTileStyles,
          getReferencedColumn: (t) => t.styleHash,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineTileStylesTableAnnotationComposer(
                $db: $db,
                $table: $db.offlineTileStyles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OfflineTileEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineTileEntriesTable,
          DbOfflineTileEntry,
          $$OfflineTileEntriesTableFilterComposer,
          $$OfflineTileEntriesTableOrderingComposer,
          $$OfflineTileEntriesTableAnnotationComposer,
          $$OfflineTileEntriesTableCreateCompanionBuilder,
          $$OfflineTileEntriesTableUpdateCompanionBuilder,
          (DbOfflineTileEntry, $$OfflineTileEntriesTableReferences),
          DbOfflineTileEntry,
          PrefetchHooks Function({bool styleHash})
        > {
  $$OfflineTileEntriesTableTableManager(
    _$AppDatabase db,
    $OfflineTileEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineTileEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineTileEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineTileEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> styleHash = const Value.absent(),
                Value<int> z = const Value.absent(),
                Value<int> x = const Value.absent(),
                Value<int> y = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
              }) => OfflineTileEntriesCompanion(
                id: id,
                styleHash: styleHash,
                z: z,
                x: x,
                y: y,
                relativePath: relativePath,
                contentType: contentType,
                sizeBytes: sizeBytes,
                cachedAt: cachedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String styleHash,
                required int z,
                required int x,
                required int y,
                Value<String?> relativePath = const Value.absent(),
                Value<String?> contentType = const Value.absent(),
                required int sizeBytes,
                required DateTime cachedAt,
              }) => OfflineTileEntriesCompanion.insert(
                id: id,
                styleHash: styleHash,
                z: z,
                x: x,
                y: y,
                relativePath: relativePath,
                contentType: contentType,
                sizeBytes: sizeBytes,
                cachedAt: cachedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineTileEntriesTable, DbOfflineTileEntry>(
                    table,
                  ),
                  $$OfflineTileEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({styleHash = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (styleHash) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.styleHash,
                        referencedTable: $$OfflineTileEntriesTableReferences
                            ._styleHashTable(db),
                        referencedColumn: $$OfflineTileEntriesTableReferences
                            ._styleHashTable(db)
                            .styleHash,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OfflineTileEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineTileEntriesTable,
      DbOfflineTileEntry,
      $$OfflineTileEntriesTableFilterComposer,
      $$OfflineTileEntriesTableOrderingComposer,
      $$OfflineTileEntriesTableAnnotationComposer,
      $$OfflineTileEntriesTableCreateCompanionBuilder,
      $$OfflineTileEntriesTableUpdateCompanionBuilder,
      (DbOfflineTileEntry, $$OfflineTileEntriesTableReferences),
      DbOfflineTileEntry,
      PrefetchHooks Function({bool styleHash})
    >;
typedef $$LookupCacheTableCreateCompanionBuilder =
    LookupCacheCompanion Function({
      required String kind,
      required String cacheKey,
      required String payload,
      Value<String> search,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$LookupCacheTableUpdateCompanionBuilder =
    LookupCacheCompanion Function({
      Value<String> kind,
      Value<String> cacheKey,
      Value<String> payload,
      Value<String> search,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$LookupCacheTableFilterComposer
    extends Composer<_$AppDatabase, $LookupCacheTable> {
  $$LookupCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get search => $composableBuilder(
    column: $table.search,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LookupCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $LookupCacheTable> {
  $$LookupCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get search => $composableBuilder(
    column: $table.search,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LookupCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $LookupCacheTable> {
  $$LookupCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get search =>
      $composableBuilder(column: $table.search, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$LookupCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LookupCacheTable,
          DbLookupCacheEntry,
          $$LookupCacheTableFilterComposer,
          $$LookupCacheTableOrderingComposer,
          $$LookupCacheTableAnnotationComposer,
          $$LookupCacheTableCreateCompanionBuilder,
          $$LookupCacheTableUpdateCompanionBuilder,
          (
            DbLookupCacheEntry,
            BaseReferences<
              _$AppDatabase,
              $LookupCacheTable,
              DbLookupCacheEntry
            >,
          ),
          DbLookupCacheEntry,
          PrefetchHooks Function()
        > {
  $$LookupCacheTableTableManager(_$AppDatabase db, $LookupCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LookupCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LookupCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LookupCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> cacheKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> search = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LookupCacheCompanion(
                kind: kind,
                cacheKey: cacheKey,
                payload: payload,
                search: search,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String cacheKey,
                required String payload,
                Value<String> search = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => LookupCacheCompanion.insert(
                kind: kind,
                cacheKey: cacheKey,
                payload: payload,
                search: search,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LookupCacheTable, DbLookupCacheEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LookupCacheTable,
                    DbLookupCacheEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LookupCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LookupCacheTable,
      DbLookupCacheEntry,
      $$LookupCacheTableFilterComposer,
      $$LookupCacheTableOrderingComposer,
      $$LookupCacheTableAnnotationComposer,
      $$LookupCacheTableCreateCompanionBuilder,
      $$LookupCacheTableUpdateCompanionBuilder,
      (
        DbLookupCacheEntry,
        BaseReferences<_$AppDatabase, $LookupCacheTable, DbLookupCacheEntry>,
      ),
      DbLookupCacheEntry,
      PrefetchHooks Function()
    >;
typedef $$CutEntriesTableCreateCompanionBuilder = CutEntriesCompanion Function({
  Value<int> id,
  required int parcelId,
  required DateTime createdAt,
  Value<int> trees,
  Value<double> volume,
  Value<String?> note,
});
typedef $$CutEntriesTableUpdateCompanionBuilder = CutEntriesCompanion Function({
  Value<int> id,
  Value<int> parcelId,
  Value<DateTime> createdAt,
  Value<int> trees,
  Value<double> volume,
  Value<String?> note,
});

final class $$CutEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $CutEntriesTable, DbCutEntry> {
  $$CutEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParcelsTable _parcelIdTable(_$AppDatabase db) =>
      db.parcels.createAlias('cut_entries__parcel_id__parcels__id');

  $$ParcelsTableProcessedTableManager get parcelId {
    final $_column = $_itemColumn<int>('parcel_id')!;

    final manager = $$ParcelsTableTableManager(
      $_db,
      $_db.parcels,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parcelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CutEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CutEntriesTable> {
  $$CutEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trees => $composableBuilder(
    column: $table.trees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$ParcelsTableFilterComposer get parcelId {
    final $$ParcelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableFilterComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CutEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CutEntriesTable> {
  $$CutEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trees => $composableBuilder(
    column: $table.trees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParcelsTableOrderingComposer get parcelId {
    final $$ParcelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableOrderingComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CutEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CutEntriesTable> {
  $$CutEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get trees =>
      $composableBuilder(column: $table.trees, builder: (column) => column);

  GeneratedColumn<double> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$ParcelsTableAnnotationComposer get parcelId {
    final $$ParcelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parcelId,
      referencedTable: $db.parcels,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParcelsTableAnnotationComposer(
            $db: $db,
            $table: $db.parcels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CutEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CutEntriesTable,
          DbCutEntry,
          $$CutEntriesTableFilterComposer,
          $$CutEntriesTableOrderingComposer,
          $$CutEntriesTableAnnotationComposer,
          $$CutEntriesTableCreateCompanionBuilder,
          $$CutEntriesTableUpdateCompanionBuilder,
          (DbCutEntry, $$CutEntriesTableReferences),
          DbCutEntry,
          PrefetchHooks Function({bool parcelId})
        > {
  $$CutEntriesTableTableManager(_$AppDatabase db, $CutEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CutEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CutEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CutEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> parcelId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> trees = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => CutEntriesCompanion(
                id: id,
                parcelId: parcelId,
                createdAt: createdAt,
                trees: trees,
                volume: volume,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int parcelId,
                required DateTime createdAt,
                Value<int> trees = const Value.absent(),
                Value<double> volume = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => CutEntriesCompanion.insert(
                id: id,
                parcelId: parcelId,
                createdAt: createdAt,
                trees: trees,
                volume: volume,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CutEntriesTable, DbCutEntry>(table),
                  $$CutEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({parcelId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (parcelId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.parcelId,
                        referencedTable: $$CutEntriesTableReferences
                            ._parcelIdTable(db),
                        referencedColumn: $$CutEntriesTableReferences
                            ._parcelIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CutEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CutEntriesTable,
      DbCutEntry,
      $$CutEntriesTableFilterComposer,
      $$CutEntriesTableOrderingComposer,
      $$CutEntriesTableAnnotationComposer,
      $$CutEntriesTableCreateCompanionBuilder,
      $$CutEntriesTableUpdateCompanionBuilder,
      (DbCutEntry, $$CutEntriesTableReferences),
      DbCutEntry,
      PrefetchHooks Function({bool parcelId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ParcelsTableTableManager get parcels =>
      $$ParcelsTableTableManager(_db, _db.parcels);
  $$LogBatchesTableTableManager get logBatches =>
      $$LogBatchesTableTableManager(_db, _db.logBatches);
  $$LogEntriesTableTableManager get logEntries =>
      $$LogEntriesTableTableManager(_db, _db.logEntries);
  $$MapLocationsTableTableManager get mapLocations =>
      $$MapLocationsTableTableManager(_db, _db.mapLocations);
  $$ImportedOverlaysTableTableManager get importedOverlays =>
      $$ImportedOverlaysTableTableManager(_db, _db.importedOverlays);
  $$HttpCacheTableTableManager get httpCache =>
      $$HttpCacheTableTableManager(_db, _db.httpCache);
  $$OfflineTileStylesTableTableManager get offlineTileStyles =>
      $$OfflineTileStylesTableTableManager(_db, _db.offlineTileStyles);
  $$OfflineTileEntriesTableTableManager get offlineTileEntries =>
      $$OfflineTileEntriesTableTableManager(_db, _db.offlineTileEntries);
  $$LookupCacheTableTableManager get lookupCache =>
      $$LookupCacheTableTableManager(_db, _db.lookupCache);
  $$CutEntriesTableTableManager get cutEntries =>
      $$CutEntriesTableTableManager(_db, _db.cutEntries);
}
