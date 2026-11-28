// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $HerdsTable extends Herds with TableInfo<$HerdsTable, HerdRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HerdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _veterinarianIdMeta = const VerificationMeta(
    'veterinarianId',
  );
  @override
  late final GeneratedColumn<int> veterinarianId = GeneratedColumn<int>(
    'veterinarian_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mainTypeMeta = const VerificationMeta(
    'mainType',
  );
  @override
  late final GeneratedColumn<String> mainType = GeneratedColumn<String>(
    'main_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    location,
    owner,
    ownerId,
    veterinarianId,
    mainType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'herds';
  @override
  VerificationContext validateIntegrity(
    Insertable<HerdRow> instance, {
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
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('veterinarian_id')) {
      context.handle(
        _veterinarianIdMeta,
        veterinarianId.isAcceptableOrUnknown(
          data['veterinarian_id']!,
          _veterinarianIdMeta,
        ),
      );
    }
    if (data.containsKey('main_type')) {
      context.handle(
        _mainTypeMeta,
        mainType.isAcceptableOrUnknown(data['main_type']!, _mainTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HerdRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HerdRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      )!,
      veterinarianId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}veterinarian_id'],
      ),
      mainType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_type'],
      )!,
    );
  }

  @override
  $HerdsTable createAlias(String alias) {
    return $HerdsTable(attachedDatabase, alias);
  }
}

class HerdRow extends DataClass implements Insertable<HerdRow> {
  final int id;
  final String name;
  final String location;
  final String owner;
  final int ownerId;
  final int? veterinarianId;
  final String mainType;
  const HerdRow({
    required this.id,
    required this.name,
    required this.location,
    required this.owner,
    required this.ownerId,
    this.veterinarianId,
    required this.mainType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['location'] = Variable<String>(location);
    map['owner'] = Variable<String>(owner);
    map['owner_id'] = Variable<int>(ownerId);
    if (!nullToAbsent || veterinarianId != null) {
      map['veterinarian_id'] = Variable<int>(veterinarianId);
    }
    map['main_type'] = Variable<String>(mainType);
    return map;
  }

  HerdsCompanion toCompanion(bool nullToAbsent) {
    return HerdsCompanion(
      id: Value(id),
      name: Value(name),
      location: Value(location),
      owner: Value(owner),
      ownerId: Value(ownerId),
      veterinarianId: veterinarianId == null && nullToAbsent
          ? const Value.absent()
          : Value(veterinarianId),
      mainType: Value(mainType),
    );
  }

  factory HerdRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HerdRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      location: serializer.fromJson<String>(json['location']),
      owner: serializer.fromJson<String>(json['owner']),
      ownerId: serializer.fromJson<int>(json['ownerId']),
      veterinarianId: serializer.fromJson<int?>(json['veterinarianId']),
      mainType: serializer.fromJson<String>(json['mainType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'location': serializer.toJson<String>(location),
      'owner': serializer.toJson<String>(owner),
      'ownerId': serializer.toJson<int>(ownerId),
      'veterinarianId': serializer.toJson<int?>(veterinarianId),
      'mainType': serializer.toJson<String>(mainType),
    };
  }

  HerdRow copyWith({
    int? id,
    String? name,
    String? location,
    String? owner,
    int? ownerId,
    Value<int?> veterinarianId = const Value.absent(),
    String? mainType,
  }) => HerdRow(
    id: id ?? this.id,
    name: name ?? this.name,
    location: location ?? this.location,
    owner: owner ?? this.owner,
    ownerId: ownerId ?? this.ownerId,
    veterinarianId: veterinarianId.present
        ? veterinarianId.value
        : this.veterinarianId,
    mainType: mainType ?? this.mainType,
  );
  HerdRow copyWithCompanion(HerdsCompanion data) {
    return HerdRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      location: data.location.present ? data.location.value : this.location,
      owner: data.owner.present ? data.owner.value : this.owner,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      veterinarianId: data.veterinarianId.present
          ? data.veterinarianId.value
          : this.veterinarianId,
      mainType: data.mainType.present ? data.mainType.value : this.mainType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HerdRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('location: $location, ')
          ..write('owner: $owner, ')
          ..write('ownerId: $ownerId, ')
          ..write('veterinarianId: $veterinarianId, ')
          ..write('mainType: $mainType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, location, owner, ownerId, veterinarianId, mainType);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HerdRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.location == this.location &&
          other.owner == this.owner &&
          other.ownerId == this.ownerId &&
          other.veterinarianId == this.veterinarianId &&
          other.mainType == this.mainType);
}

class HerdsCompanion extends UpdateCompanion<HerdRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> location;
  final Value<String> owner;
  final Value<int> ownerId;
  final Value<int?> veterinarianId;
  final Value<String> mainType;
  const HerdsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.location = const Value.absent(),
    this.owner = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.veterinarianId = const Value.absent(),
    this.mainType = const Value.absent(),
  });
  HerdsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.location = const Value.absent(),
    this.owner = const Value.absent(),
    required int ownerId,
    this.veterinarianId = const Value.absent(),
    this.mainType = const Value.absent(),
  }) : name = Value(name),
       ownerId = Value(ownerId);
  static Insertable<HerdRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? location,
    Expression<String>? owner,
    Expression<int>? ownerId,
    Expression<int>? veterinarianId,
    Expression<String>? mainType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (location != null) 'location': location,
      if (owner != null) 'owner': owner,
      if (ownerId != null) 'owner_id': ownerId,
      if (veterinarianId != null) 'veterinarian_id': veterinarianId,
      if (mainType != null) 'main_type': mainType,
    });
  }

  HerdsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? location,
    Value<String>? owner,
    Value<int>? ownerId,
    Value<int?>? veterinarianId,
    Value<String>? mainType,
  }) {
    return HerdsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      owner: owner ?? this.owner,
      ownerId: ownerId ?? this.ownerId,
      veterinarianId: veterinarianId ?? this.veterinarianId,
      mainType: mainType ?? this.mainType,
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
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (veterinarianId.present) {
      map['veterinarian_id'] = Variable<int>(veterinarianId.value);
    }
    if (mainType.present) {
      map['main_type'] = Variable<String>(mainType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HerdsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('location: $location, ')
          ..write('owner: $owner, ')
          ..write('ownerId: $ownerId, ')
          ..write('veterinarianId: $veterinarianId, ')
          ..write('mainType: $mainType')
          ..write(')'))
        .toString();
  }
}

class $CorralsTable extends Corrals with TableInfo<$CorralsTable, CorralRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorralsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _herdIdMeta = const VerificationMeta('herdId');
  @override
  late final GeneratedColumn<int> herdId = GeneratedColumn<int>(
    'herd_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, herdId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrals';
  @override
  VerificationContext validateIntegrity(
    Insertable<CorralRow> instance, {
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
    if (data.containsKey('herd_id')) {
      context.handle(
        _herdIdMeta,
        herdId.isAcceptableOrUnknown(data['herd_id']!, _herdIdMeta),
      );
    } else if (isInserting) {
      context.missing(_herdIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CorralRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CorralRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      herdId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}herd_id'],
      )!,
    );
  }

  @override
  $CorralsTable createAlias(String alias) {
    return $CorralsTable(attachedDatabase, alias);
  }
}

class CorralRow extends DataClass implements Insertable<CorralRow> {
  final int id;
  final String name;
  final int herdId;
  const CorralRow({required this.id, required this.name, required this.herdId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['herd_id'] = Variable<int>(herdId);
    return map;
  }

  CorralsCompanion toCompanion(bool nullToAbsent) {
    return CorralsCompanion(
      id: Value(id),
      name: Value(name),
      herdId: Value(herdId),
    );
  }

  factory CorralRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CorralRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      herdId: serializer.fromJson<int>(json['herdId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'herdId': serializer.toJson<int>(herdId),
    };
  }

  CorralRow copyWith({int? id, String? name, int? herdId}) => CorralRow(
    id: id ?? this.id,
    name: name ?? this.name,
    herdId: herdId ?? this.herdId,
  );
  CorralRow copyWithCompanion(CorralsCompanion data) {
    return CorralRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      herdId: data.herdId.present ? data.herdId.value : this.herdId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CorralRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('herdId: $herdId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, herdId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CorralRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.herdId == this.herdId);
}

class CorralsCompanion extends UpdateCompanion<CorralRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> herdId;
  const CorralsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.herdId = const Value.absent(),
  });
  CorralsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int herdId,
  }) : name = Value(name),
       herdId = Value(herdId);
  static Insertable<CorralRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? herdId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (herdId != null) 'herd_id': herdId,
    });
  }

  CorralsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? herdId,
  }) {
    return CorralsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      herdId: herdId ?? this.herdId,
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
    if (herdId.present) {
      map['herd_id'] = Variable<int>(herdId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorralsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('herdId: $herdId')
          ..write(')'))
        .toString();
  }
}

class $AnimalsTable extends Animals with TableInfo<$AnimalsTable, AnimalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnimalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _breedMeta = const VerificationMeta('breed');
  @override
  late final GeneratedColumn<String> breed = GeneratedColumn<String>(
    'breed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<String> birthDate = GeneratedColumn<String>(
    'birth_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _herdIdMeta = const VerificationMeta('herdId');
  @override
  late final GeneratedColumn<int> herdId = GeneratedColumn<int>(
    'herd_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corralIdMeta = const VerificationMeta(
    'corralId',
  );
  @override
  late final GeneratedColumn<int> corralId = GeneratedColumn<int>(
    'corral_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageRangeMeta = const VerificationMeta(
    'ageRange',
  );
  @override
  late final GeneratedColumn<String> ageRange = GeneratedColumn<String>(
    'age_range',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tag,
    name,
    species,
    breed,
    gender,
    birthDate,
    weight,
    status,
    herdId,
    corralId,
    source,
    ageRange,
    imageUrl,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'animals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnimalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    }
    if (data.containsKey('breed')) {
      context.handle(
        _breedMeta,
        breed.isAcceptableOrUnknown(data['breed']!, _breedMeta),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('herd_id')) {
      context.handle(
        _herdIdMeta,
        herdId.isAcceptableOrUnknown(data['herd_id']!, _herdIdMeta),
      );
    } else if (isInserting) {
      context.missing(_herdIdMeta);
    }
    if (data.containsKey('corral_id')) {
      context.handle(
        _corralIdMeta,
        corralId.isAcceptableOrUnknown(data['corral_id']!, _corralIdMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('age_range')) {
      context.handle(
        _ageRangeMeta,
        ageRange.isAcceptableOrUnknown(data['age_range']!, _ageRangeMeta),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnimalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnimalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      )!,
      breed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      )!,
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birth_date'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      herdId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}herd_id'],
      )!,
      corralId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}corral_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      ageRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_range'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $AnimalsTable createAlias(String alias) {
    return $AnimalsTable(attachedDatabase, alias);
  }
}

class AnimalRow extends DataClass implements Insertable<AnimalRow> {
  final int id;
  final String tag;
  final String name;
  final String species;
  final String breed;
  final String gender;
  final String? birthDate;
  final double weight;
  final String status;
  final int herdId;
  final int? corralId;
  final String? source;
  final String? ageRange;
  final String? imageUrl;

  /// Version of the record on the server, sent back as `If-Match` when it is edited.
  final int version;
  const AnimalRow({
    required this.id,
    required this.tag,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    this.birthDate,
    required this.weight,
    required this.status,
    required this.herdId,
    this.corralId,
    this.source,
    this.ageRange,
    this.imageUrl,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tag'] = Variable<String>(tag);
    map['name'] = Variable<String>(name);
    map['species'] = Variable<String>(species);
    map['breed'] = Variable<String>(breed);
    map['gender'] = Variable<String>(gender);
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<String>(birthDate);
    }
    map['weight'] = Variable<double>(weight);
    map['status'] = Variable<String>(status);
    map['herd_id'] = Variable<int>(herdId);
    if (!nullToAbsent || corralId != null) {
      map['corral_id'] = Variable<int>(corralId);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || ageRange != null) {
      map['age_range'] = Variable<String>(ageRange);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['version'] = Variable<int>(version);
    return map;
  }

  AnimalsCompanion toCompanion(bool nullToAbsent) {
    return AnimalsCompanion(
      id: Value(id),
      tag: Value(tag),
      name: Value(name),
      species: Value(species),
      breed: Value(breed),
      gender: Value(gender),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      weight: Value(weight),
      status: Value(status),
      herdId: Value(herdId),
      corralId: corralId == null && nullToAbsent
          ? const Value.absent()
          : Value(corralId),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      ageRange: ageRange == null && nullToAbsent
          ? const Value.absent()
          : Value(ageRange),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      version: Value(version),
    );
  }

  factory AnimalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnimalRow(
      id: serializer.fromJson<int>(json['id']),
      tag: serializer.fromJson<String>(json['tag']),
      name: serializer.fromJson<String>(json['name']),
      species: serializer.fromJson<String>(json['species']),
      breed: serializer.fromJson<String>(json['breed']),
      gender: serializer.fromJson<String>(json['gender']),
      birthDate: serializer.fromJson<String?>(json['birthDate']),
      weight: serializer.fromJson<double>(json['weight']),
      status: serializer.fromJson<String>(json['status']),
      herdId: serializer.fromJson<int>(json['herdId']),
      corralId: serializer.fromJson<int?>(json['corralId']),
      source: serializer.fromJson<String?>(json['source']),
      ageRange: serializer.fromJson<String?>(json['ageRange']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tag': serializer.toJson<String>(tag),
      'name': serializer.toJson<String>(name),
      'species': serializer.toJson<String>(species),
      'breed': serializer.toJson<String>(breed),
      'gender': serializer.toJson<String>(gender),
      'birthDate': serializer.toJson<String?>(birthDate),
      'weight': serializer.toJson<double>(weight),
      'status': serializer.toJson<String>(status),
      'herdId': serializer.toJson<int>(herdId),
      'corralId': serializer.toJson<int?>(corralId),
      'source': serializer.toJson<String?>(source),
      'ageRange': serializer.toJson<String?>(ageRange),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'version': serializer.toJson<int>(version),
    };
  }

  AnimalRow copyWith({
    int? id,
    String? tag,
    String? name,
    String? species,
    String? breed,
    String? gender,
    Value<String?> birthDate = const Value.absent(),
    double? weight,
    String? status,
    int? herdId,
    Value<int?> corralId = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<String?> ageRange = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    int? version,
  }) => AnimalRow(
    id: id ?? this.id,
    tag: tag ?? this.tag,
    name: name ?? this.name,
    species: species ?? this.species,
    breed: breed ?? this.breed,
    gender: gender ?? this.gender,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    weight: weight ?? this.weight,
    status: status ?? this.status,
    herdId: herdId ?? this.herdId,
    corralId: corralId.present ? corralId.value : this.corralId,
    source: source.present ? source.value : this.source,
    ageRange: ageRange.present ? ageRange.value : this.ageRange,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    version: version ?? this.version,
  );
  AnimalRow copyWithCompanion(AnimalsCompanion data) {
    return AnimalRow(
      id: data.id.present ? data.id.value : this.id,
      tag: data.tag.present ? data.tag.value : this.tag,
      name: data.name.present ? data.name.value : this.name,
      species: data.species.present ? data.species.value : this.species,
      breed: data.breed.present ? data.breed.value : this.breed,
      gender: data.gender.present ? data.gender.value : this.gender,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      weight: data.weight.present ? data.weight.value : this.weight,
      status: data.status.present ? data.status.value : this.status,
      herdId: data.herdId.present ? data.herdId.value : this.herdId,
      corralId: data.corralId.present ? data.corralId.value : this.corralId,
      source: data.source.present ? data.source.value : this.source,
      ageRange: data.ageRange.present ? data.ageRange.value : this.ageRange,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnimalRow(')
          ..write('id: $id, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breed: $breed, ')
          ..write('gender: $gender, ')
          ..write('birthDate: $birthDate, ')
          ..write('weight: $weight, ')
          ..write('status: $status, ')
          ..write('herdId: $herdId, ')
          ..write('corralId: $corralId, ')
          ..write('source: $source, ')
          ..write('ageRange: $ageRange, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tag,
    name,
    species,
    breed,
    gender,
    birthDate,
    weight,
    status,
    herdId,
    corralId,
    source,
    ageRange,
    imageUrl,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnimalRow &&
          other.id == this.id &&
          other.tag == this.tag &&
          other.name == this.name &&
          other.species == this.species &&
          other.breed == this.breed &&
          other.gender == this.gender &&
          other.birthDate == this.birthDate &&
          other.weight == this.weight &&
          other.status == this.status &&
          other.herdId == this.herdId &&
          other.corralId == this.corralId &&
          other.source == this.source &&
          other.ageRange == this.ageRange &&
          other.imageUrl == this.imageUrl &&
          other.version == this.version);
}

class AnimalsCompanion extends UpdateCompanion<AnimalRow> {
  final Value<int> id;
  final Value<String> tag;
  final Value<String> name;
  final Value<String> species;
  final Value<String> breed;
  final Value<String> gender;
  final Value<String?> birthDate;
  final Value<double> weight;
  final Value<String> status;
  final Value<int> herdId;
  final Value<int?> corralId;
  final Value<String?> source;
  final Value<String?> ageRange;
  final Value<String?> imageUrl;
  final Value<int> version;
  const AnimalsCompanion({
    this.id = const Value.absent(),
    this.tag = const Value.absent(),
    this.name = const Value.absent(),
    this.species = const Value.absent(),
    this.breed = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.weight = const Value.absent(),
    this.status = const Value.absent(),
    this.herdId = const Value.absent(),
    this.corralId = const Value.absent(),
    this.source = const Value.absent(),
    this.ageRange = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.version = const Value.absent(),
  });
  AnimalsCompanion.insert({
    this.id = const Value.absent(),
    this.tag = const Value.absent(),
    required String name,
    this.species = const Value.absent(),
    this.breed = const Value.absent(),
    this.gender = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.weight = const Value.absent(),
    this.status = const Value.absent(),
    required int herdId,
    this.corralId = const Value.absent(),
    this.source = const Value.absent(),
    this.ageRange = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.version = const Value.absent(),
  }) : name = Value(name),
       herdId = Value(herdId);
  static Insertable<AnimalRow> custom({
    Expression<int>? id,
    Expression<String>? tag,
    Expression<String>? name,
    Expression<String>? species,
    Expression<String>? breed,
    Expression<String>? gender,
    Expression<String>? birthDate,
    Expression<double>? weight,
    Expression<String>? status,
    Expression<int>? herdId,
    Expression<int>? corralId,
    Expression<String>? source,
    Expression<String>? ageRange,
    Expression<String>? imageUrl,
    Expression<int>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tag != null) 'tag': tag,
      if (name != null) 'name': name,
      if (species != null) 'species': species,
      if (breed != null) 'breed': breed,
      if (gender != null) 'gender': gender,
      if (birthDate != null) 'birth_date': birthDate,
      if (weight != null) 'weight': weight,
      if (status != null) 'status': status,
      if (herdId != null) 'herd_id': herdId,
      if (corralId != null) 'corral_id': corralId,
      if (source != null) 'source': source,
      if (ageRange != null) 'age_range': ageRange,
      if (imageUrl != null) 'image_url': imageUrl,
      if (version != null) 'version': version,
    });
  }

  AnimalsCompanion copyWith({
    Value<int>? id,
    Value<String>? tag,
    Value<String>? name,
    Value<String>? species,
    Value<String>? breed,
    Value<String>? gender,
    Value<String?>? birthDate,
    Value<double>? weight,
    Value<String>? status,
    Value<int>? herdId,
    Value<int?>? corralId,
    Value<String?>? source,
    Value<String?>? ageRange,
    Value<String?>? imageUrl,
    Value<int>? version,
  }) {
    return AnimalsCompanion(
      id: id ?? this.id,
      tag: tag ?? this.tag,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      weight: weight ?? this.weight,
      status: status ?? this.status,
      herdId: herdId ?? this.herdId,
      corralId: corralId ?? this.corralId,
      source: source ?? this.source,
      ageRange: ageRange ?? this.ageRange,
      imageUrl: imageUrl ?? this.imageUrl,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (breed.present) {
      map['breed'] = Variable<String>(breed.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(birthDate.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (herdId.present) {
      map['herd_id'] = Variable<int>(herdId.value);
    }
    if (corralId.present) {
      map['corral_id'] = Variable<int>(corralId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (ageRange.present) {
      map['age_range'] = Variable<String>(ageRange.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnimalsCompanion(')
          ..write('id: $id, ')
          ..write('tag: $tag, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breed: $breed, ')
          ..write('gender: $gender, ')
          ..write('birthDate: $birthDate, ')
          ..write('weight: $weight, ')
          ..write('status: $status, ')
          ..write('herdId: $herdId, ')
          ..write('corralId: $corralId, ')
          ..write('source: $source, ')
          ..write('ageRange: $ageRange, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $HealthEventsTable extends HealthEvents
    with TableInfo<$HealthEventsTable, HealthEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _animalIdMeta = const VerificationMeta(
    'animalId',
  );
  @override
  late final GeneratedColumn<int> animalId = GeneratedColumn<int>(
    'animal_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _veterinarianMeta = const VerificationMeta(
    'veterinarian',
  );
  @override
  late final GeneratedColumn<String> veterinarian = GeneratedColumn<String>(
    'veterinarian',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _diagnosisMeta = const VerificationMeta(
    'diagnosis',
  );
  @override
  late final GeneratedColumn<String> diagnosis = GeneratedColumn<String>(
    'diagnosis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _treatmentMeta = const VerificationMeta(
    'treatment',
  );
  @override
  late final GeneratedColumn<String> treatment = GeneratedColumn<String>(
    'treatment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _prescriptionMeta = const VerificationMeta(
    'prescription',
  );
  @override
  late final GeneratedColumn<String> prescription = GeneratedColumn<String>(
    'prescription',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _followUpMeta = const VerificationMeta(
    'followUp',
  );
  @override
  late final GeneratedColumn<String> followUp = GeneratedColumn<String>(
    'follow_up',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nextDueDateMeta = const VerificationMeta(
    'nextDueDate',
  );
  @override
  late final GeneratedColumn<String> nextDueDate = GeneratedColumn<String>(
    'next_due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    animalId,
    type,
    date,
    description,
    veterinarian,
    diagnosis,
    treatment,
    prescription,
    followUp,
    nextDueDate,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('animal_id')) {
      context.handle(
        _animalIdMeta,
        animalId.isAcceptableOrUnknown(data['animal_id']!, _animalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_animalIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('veterinarian')) {
      context.handle(
        _veterinarianMeta,
        veterinarian.isAcceptableOrUnknown(
          data['veterinarian']!,
          _veterinarianMeta,
        ),
      );
    }
    if (data.containsKey('diagnosis')) {
      context.handle(
        _diagnosisMeta,
        diagnosis.isAcceptableOrUnknown(data['diagnosis']!, _diagnosisMeta),
      );
    }
    if (data.containsKey('treatment')) {
      context.handle(
        _treatmentMeta,
        treatment.isAcceptableOrUnknown(data['treatment']!, _treatmentMeta),
      );
    }
    if (data.containsKey('prescription')) {
      context.handle(
        _prescriptionMeta,
        prescription.isAcceptableOrUnknown(
          data['prescription']!,
          _prescriptionMeta,
        ),
      );
    }
    if (data.containsKey('follow_up')) {
      context.handle(
        _followUpMeta,
        followUp.isAcceptableOrUnknown(data['follow_up']!, _followUpMeta),
      );
    }
    if (data.containsKey('next_due_date')) {
      context.handle(
        _nextDueDateMeta,
        nextDueDate.isAcceptableOrUnknown(
          data['next_due_date']!,
          _nextDueDateMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      animalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}animal_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      veterinarian: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}veterinarian'],
      )!,
      diagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnosis'],
      )!,
      treatment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}treatment'],
      )!,
      prescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prescription'],
      )!,
      followUp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}follow_up'],
      )!,
      nextDueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_due_date'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $HealthEventsTable createAlias(String alias) {
    return $HealthEventsTable(attachedDatabase, alias);
  }
}

class HealthEventRow extends DataClass implements Insertable<HealthEventRow> {
  final int id;
  final int animalId;
  final String type;
  final String date;
  final String description;
  final String veterinarian;
  final String diagnosis;
  final String treatment;
  final String prescription;
  final String followUp;
  final String? nextDueDate;
  final int version;
  const HealthEventRow({
    required this.id,
    required this.animalId,
    required this.type,
    required this.date,
    required this.description,
    required this.veterinarian,
    required this.diagnosis,
    required this.treatment,
    required this.prescription,
    required this.followUp,
    this.nextDueDate,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['animal_id'] = Variable<int>(animalId);
    map['type'] = Variable<String>(type);
    map['date'] = Variable<String>(date);
    map['description'] = Variable<String>(description);
    map['veterinarian'] = Variable<String>(veterinarian);
    map['diagnosis'] = Variable<String>(diagnosis);
    map['treatment'] = Variable<String>(treatment);
    map['prescription'] = Variable<String>(prescription);
    map['follow_up'] = Variable<String>(followUp);
    if (!nullToAbsent || nextDueDate != null) {
      map['next_due_date'] = Variable<String>(nextDueDate);
    }
    map['version'] = Variable<int>(version);
    return map;
  }

  HealthEventsCompanion toCompanion(bool nullToAbsent) {
    return HealthEventsCompanion(
      id: Value(id),
      animalId: Value(animalId),
      type: Value(type),
      date: Value(date),
      description: Value(description),
      veterinarian: Value(veterinarian),
      diagnosis: Value(diagnosis),
      treatment: Value(treatment),
      prescription: Value(prescription),
      followUp: Value(followUp),
      nextDueDate: nextDueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDueDate),
      version: Value(version),
    );
  }

  factory HealthEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthEventRow(
      id: serializer.fromJson<int>(json['id']),
      animalId: serializer.fromJson<int>(json['animalId']),
      type: serializer.fromJson<String>(json['type']),
      date: serializer.fromJson<String>(json['date']),
      description: serializer.fromJson<String>(json['description']),
      veterinarian: serializer.fromJson<String>(json['veterinarian']),
      diagnosis: serializer.fromJson<String>(json['diagnosis']),
      treatment: serializer.fromJson<String>(json['treatment']),
      prescription: serializer.fromJson<String>(json['prescription']),
      followUp: serializer.fromJson<String>(json['followUp']),
      nextDueDate: serializer.fromJson<String?>(json['nextDueDate']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'animalId': serializer.toJson<int>(animalId),
      'type': serializer.toJson<String>(type),
      'date': serializer.toJson<String>(date),
      'description': serializer.toJson<String>(description),
      'veterinarian': serializer.toJson<String>(veterinarian),
      'diagnosis': serializer.toJson<String>(diagnosis),
      'treatment': serializer.toJson<String>(treatment),
      'prescription': serializer.toJson<String>(prescription),
      'followUp': serializer.toJson<String>(followUp),
      'nextDueDate': serializer.toJson<String?>(nextDueDate),
      'version': serializer.toJson<int>(version),
    };
  }

  HealthEventRow copyWith({
    int? id,
    int? animalId,
    String? type,
    String? date,
    String? description,
    String? veterinarian,
    String? diagnosis,
    String? treatment,
    String? prescription,
    String? followUp,
    Value<String?> nextDueDate = const Value.absent(),
    int? version,
  }) => HealthEventRow(
    id: id ?? this.id,
    animalId: animalId ?? this.animalId,
    type: type ?? this.type,
    date: date ?? this.date,
    description: description ?? this.description,
    veterinarian: veterinarian ?? this.veterinarian,
    diagnosis: diagnosis ?? this.diagnosis,
    treatment: treatment ?? this.treatment,
    prescription: prescription ?? this.prescription,
    followUp: followUp ?? this.followUp,
    nextDueDate: nextDueDate.present ? nextDueDate.value : this.nextDueDate,
    version: version ?? this.version,
  );
  HealthEventRow copyWithCompanion(HealthEventsCompanion data) {
    return HealthEventRow(
      id: data.id.present ? data.id.value : this.id,
      animalId: data.animalId.present ? data.animalId.value : this.animalId,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
      veterinarian: data.veterinarian.present
          ? data.veterinarian.value
          : this.veterinarian,
      diagnosis: data.diagnosis.present ? data.diagnosis.value : this.diagnosis,
      treatment: data.treatment.present ? data.treatment.value : this.treatment,
      prescription: data.prescription.present
          ? data.prescription.value
          : this.prescription,
      followUp: data.followUp.present ? data.followUp.value : this.followUp,
      nextDueDate: data.nextDueDate.present
          ? data.nextDueDate.value
          : this.nextDueDate,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthEventRow(')
          ..write('id: $id, ')
          ..write('animalId: $animalId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('veterinarian: $veterinarian, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('treatment: $treatment, ')
          ..write('prescription: $prescription, ')
          ..write('followUp: $followUp, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    animalId,
    type,
    date,
    description,
    veterinarian,
    diagnosis,
    treatment,
    prescription,
    followUp,
    nextDueDate,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthEventRow &&
          other.id == this.id &&
          other.animalId == this.animalId &&
          other.type == this.type &&
          other.date == this.date &&
          other.description == this.description &&
          other.veterinarian == this.veterinarian &&
          other.diagnosis == this.diagnosis &&
          other.treatment == this.treatment &&
          other.prescription == this.prescription &&
          other.followUp == this.followUp &&
          other.nextDueDate == this.nextDueDate &&
          other.version == this.version);
}

class HealthEventsCompanion extends UpdateCompanion<HealthEventRow> {
  final Value<int> id;
  final Value<int> animalId;
  final Value<String> type;
  final Value<String> date;
  final Value<String> description;
  final Value<String> veterinarian;
  final Value<String> diagnosis;
  final Value<String> treatment;
  final Value<String> prescription;
  final Value<String> followUp;
  final Value<String?> nextDueDate;
  final Value<int> version;
  const HealthEventsCompanion({
    this.id = const Value.absent(),
    this.animalId = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.veterinarian = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.treatment = const Value.absent(),
    this.prescription = const Value.absent(),
    this.followUp = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.version = const Value.absent(),
  });
  HealthEventsCompanion.insert({
    this.id = const Value.absent(),
    required int animalId,
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.veterinarian = const Value.absent(),
    this.diagnosis = const Value.absent(),
    this.treatment = const Value.absent(),
    this.prescription = const Value.absent(),
    this.followUp = const Value.absent(),
    this.nextDueDate = const Value.absent(),
    this.version = const Value.absent(),
  }) : animalId = Value(animalId);
  static Insertable<HealthEventRow> custom({
    Expression<int>? id,
    Expression<int>? animalId,
    Expression<String>? type,
    Expression<String>? date,
    Expression<String>? description,
    Expression<String>? veterinarian,
    Expression<String>? diagnosis,
    Expression<String>? treatment,
    Expression<String>? prescription,
    Expression<String>? followUp,
    Expression<String>? nextDueDate,
    Expression<int>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (animalId != null) 'animal_id': animalId,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (veterinarian != null) 'veterinarian': veterinarian,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (treatment != null) 'treatment': treatment,
      if (prescription != null) 'prescription': prescription,
      if (followUp != null) 'follow_up': followUp,
      if (nextDueDate != null) 'next_due_date': nextDueDate,
      if (version != null) 'version': version,
    });
  }

  HealthEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? animalId,
    Value<String>? type,
    Value<String>? date,
    Value<String>? description,
    Value<String>? veterinarian,
    Value<String>? diagnosis,
    Value<String>? treatment,
    Value<String>? prescription,
    Value<String>? followUp,
    Value<String?>? nextDueDate,
    Value<int>? version,
  }) {
    return HealthEventsCompanion(
      id: id ?? this.id,
      animalId: animalId ?? this.animalId,
      type: type ?? this.type,
      date: date ?? this.date,
      description: description ?? this.description,
      veterinarian: veterinarian ?? this.veterinarian,
      diagnosis: diagnosis ?? this.diagnosis,
      treatment: treatment ?? this.treatment,
      prescription: prescription ?? this.prescription,
      followUp: followUp ?? this.followUp,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (animalId.present) {
      map['animal_id'] = Variable<int>(animalId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (veterinarian.present) {
      map['veterinarian'] = Variable<String>(veterinarian.value);
    }
    if (diagnosis.present) {
      map['diagnosis'] = Variable<String>(diagnosis.value);
    }
    if (treatment.present) {
      map['treatment'] = Variable<String>(treatment.value);
    }
    if (prescription.present) {
      map['prescription'] = Variable<String>(prescription.value);
    }
    if (followUp.present) {
      map['follow_up'] = Variable<String>(followUp.value);
    }
    if (nextDueDate.present) {
      map['next_due_date'] = Variable<String>(nextDueDate.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthEventsCompanion(')
          ..write('id: $id, ')
          ..write('animalId: $animalId, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('veterinarian: $veterinarian, ')
          ..write('diagnosis: $diagnosis, ')
          ..write('treatment: $treatment, ')
          ..write('prescription: $prescription, ')
          ..write('followUp: $followUp, ')
          ..write('nextDueDate: $nextDueDate, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $ActivitiesTable extends Activities
    with TableInfo<$ActivitiesTable, ActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _veterinarianIdMeta = const VerificationMeta(
    'veterinarianId',
  );
  @override
  late final GeneratedColumn<int> veterinarianId = GeneratedColumn<int>(
    'veterinarian_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    veterinarianId,
    title,
    type,
    date,
    priority,
    status,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<ActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('veterinarian_id')) {
      context.handle(
        _veterinarianIdMeta,
        veterinarianId.isAcceptableOrUnknown(
          data['veterinarian_id']!,
          _veterinarianIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      ),
      veterinarianId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}veterinarian_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $ActivitiesTable createAlias(String alias) {
    return $ActivitiesTable(attachedDatabase, alias);
  }
}

class ActivityRow extends DataClass implements Insertable<ActivityRow> {
  final int id;
  final int? ownerId;
  final int? veterinarianId;
  final String title;
  final String type;
  final String date;
  final String priority;
  final String status;
  final int version;
  const ActivityRow({
    required this.id,
    this.ownerId,
    this.veterinarianId,
    required this.title,
    required this.type,
    required this.date,
    required this.priority,
    required this.status,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<int>(ownerId);
    }
    if (!nullToAbsent || veterinarianId != null) {
      map['veterinarian_id'] = Variable<int>(veterinarianId);
    }
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['date'] = Variable<String>(date);
    map['priority'] = Variable<String>(priority);
    map['status'] = Variable<String>(status);
    map['version'] = Variable<int>(version);
    return map;
  }

  ActivitiesCompanion toCompanion(bool nullToAbsent) {
    return ActivitiesCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      veterinarianId: veterinarianId == null && nullToAbsent
          ? const Value.absent()
          : Value(veterinarianId),
      title: Value(title),
      type: Value(type),
      date: Value(date),
      priority: Value(priority),
      status: Value(status),
      version: Value(version),
    );
  }

  factory ActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ActivityRow(
      id: serializer.fromJson<int>(json['id']),
      ownerId: serializer.fromJson<int?>(json['ownerId']),
      veterinarianId: serializer.fromJson<int?>(json['veterinarianId']),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      date: serializer.fromJson<String>(json['date']),
      priority: serializer.fromJson<String>(json['priority']),
      status: serializer.fromJson<String>(json['status']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerId': serializer.toJson<int?>(ownerId),
      'veterinarianId': serializer.toJson<int?>(veterinarianId),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'date': serializer.toJson<String>(date),
      'priority': serializer.toJson<String>(priority),
      'status': serializer.toJson<String>(status),
      'version': serializer.toJson<int>(version),
    };
  }

  ActivityRow copyWith({
    int? id,
    Value<int?> ownerId = const Value.absent(),
    Value<int?> veterinarianId = const Value.absent(),
    String? title,
    String? type,
    String? date,
    String? priority,
    String? status,
    int? version,
  }) => ActivityRow(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    veterinarianId: veterinarianId.present
        ? veterinarianId.value
        : this.veterinarianId,
    title: title ?? this.title,
    type: type ?? this.type,
    date: date ?? this.date,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    version: version ?? this.version,
  );
  ActivityRow copyWithCompanion(ActivitiesCompanion data) {
    return ActivityRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      veterinarianId: data.veterinarianId.present
          ? data.veterinarianId.value
          : this.veterinarianId,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      date: data.date.present ? data.date.value : this.date,
      priority: data.priority.present ? data.priority.value : this.priority,
      status: data.status.present ? data.status.value : this.status,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ActivityRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('veterinarianId: $veterinarianId, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    veterinarianId,
    title,
    type,
    date,
    priority,
    status,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ActivityRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.veterinarianId == this.veterinarianId &&
          other.title == this.title &&
          other.type == this.type &&
          other.date == this.date &&
          other.priority == this.priority &&
          other.status == this.status &&
          other.version == this.version);
}

class ActivitiesCompanion extends UpdateCompanion<ActivityRow> {
  final Value<int> id;
  final Value<int?> ownerId;
  final Value<int?> veterinarianId;
  final Value<String> title;
  final Value<String> type;
  final Value<String> date;
  final Value<String> priority;
  final Value<String> status;
  final Value<int> version;
  const ActivitiesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.veterinarianId = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
  });
  ActivitiesCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.veterinarianId = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.date = const Value.absent(),
    this.priority = const Value.absent(),
    this.status = const Value.absent(),
    this.version = const Value.absent(),
  });
  static Insertable<ActivityRow> custom({
    Expression<int>? id,
    Expression<int>? ownerId,
    Expression<int>? veterinarianId,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? date,
    Expression<String>? priority,
    Expression<String>? status,
    Expression<int>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (veterinarianId != null) 'veterinarian_id': veterinarianId,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (date != null) 'date': date,
      if (priority != null) 'priority': priority,
      if (status != null) 'status': status,
      if (version != null) 'version': version,
    });
  }

  ActivitiesCompanion copyWith({
    Value<int>? id,
    Value<int?>? ownerId,
    Value<int?>? veterinarianId,
    Value<String>? title,
    Value<String>? type,
    Value<String>? date,
    Value<String>? priority,
    Value<String>? status,
    Value<int>? version,
  }) {
    return ActivitiesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      veterinarianId: veterinarianId ?? this.veterinarianId,
      title: title ?? this.title,
      type: type ?? this.type,
      date: date ?? this.date,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (veterinarianId.present) {
      map['veterinarian_id'] = Variable<int>(veterinarianId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('veterinarianId: $veterinarianId, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('date: $date, ')
          ..write('priority: $priority, ')
          ..write('status: $status, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $FinancialRecordsTable extends FinancialRecords
    with TableInfo<$FinancialRecordsTable, FinancialRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<int> ownerId = GeneratedColumn<int>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    type,
    category,
    amount,
    date,
    description,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinancialRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owner_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $FinancialRecordsTable createAlias(String alias) {
    return $FinancialRecordsTable(attachedDatabase, alias);
  }
}

class FinancialRecordRow extends DataClass
    implements Insertable<FinancialRecordRow> {
  final int id;
  final int ownerId;
  final String type;
  final String category;
  final double amount;
  final String date;
  final String description;
  final int version;
  const FinancialRecordRow({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_id'] = Variable<int>(ownerId);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<String>(date);
    map['description'] = Variable<String>(description);
    map['version'] = Variable<int>(version);
    return map;
  }

  FinancialRecordsCompanion toCompanion(bool nullToAbsent) {
    return FinancialRecordsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      type: Value(type),
      category: Value(category),
      amount: Value(amount),
      date: Value(date),
      description: Value(description),
      version: Value(version),
    );
  }

  factory FinancialRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialRecordRow(
      id: serializer.fromJson<int>(json['id']),
      ownerId: serializer.fromJson<int>(json['ownerId']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<String>(json['date']),
      description: serializer.fromJson<String>(json['description']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerId': serializer.toJson<int>(ownerId),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<String>(date),
      'description': serializer.toJson<String>(description),
      'version': serializer.toJson<int>(version),
    };
  }

  FinancialRecordRow copyWith({
    int? id,
    int? ownerId,
    String? type,
    String? category,
    double? amount,
    String? date,
    String? description,
    int? version,
  }) => FinancialRecordRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    type: type ?? this.type,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    description: description ?? this.description,
    version: version ?? this.version,
  );
  FinancialRecordRow copyWithCompanion(FinancialRecordsCompanion data) {
    return FinancialRecordRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      description: data.description.present
          ? data.description.value
          : this.description,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialRecordRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    type,
    category,
    amount,
    date,
    description,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialRecordRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.type == this.type &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.description == this.description &&
          other.version == this.version);
}

class FinancialRecordsCompanion extends UpdateCompanion<FinancialRecordRow> {
  final Value<int> id;
  final Value<int> ownerId;
  final Value<String> type;
  final Value<String> category;
  final Value<double> amount;
  final Value<String> date;
  final Value<String> description;
  final Value<int> version;
  const FinancialRecordsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.version = const Value.absent(),
  });
  FinancialRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int ownerId,
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.description = const Value.absent(),
    this.version = const Value.absent(),
  }) : ownerId = Value(ownerId);
  static Insertable<FinancialRecordRow> custom({
    Expression<int>? id,
    Expression<int>? ownerId,
    Expression<String>? type,
    Expression<String>? category,
    Expression<double>? amount,
    Expression<String>? date,
    Expression<String>? description,
    Expression<int>? version,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (description != null) 'description': description,
      if (version != null) 'version': version,
    });
  }

  FinancialRecordsCompanion copyWith({
    Value<int>? id,
    Value<int>? ownerId,
    Value<String>? type,
    Value<String>? category,
    Value<double>? amount,
    Value<String>? date,
    Value<String>? description,
    Value<int>? version,
  }) {
    return FinancialRecordsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      version: version ?? this.version,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<int>(ownerId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialRecordsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('description: $description, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }
}

class $ClientsTable extends Clients with TableInfo<$ClientsTable, ClientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rancherIdMeta = const VerificationMeta(
    'rancherId',
  );
  @override
  late final GeneratedColumn<int> rancherId = GeneratedColumn<int>(
    'rancher_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rancherNameMeta = const VerificationMeta(
    'rancherName',
  );
  @override
  late final GeneratedColumn<String> rancherName = GeneratedColumn<String>(
    'rancher_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _herdsMeta = const VerificationMeta('herds');
  @override
  late final GeneratedColumn<int> herds = GeneratedColumn<int>(
    'herds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _animalsMeta = const VerificationMeta(
    'animals',
  );
  @override
  late final GeneratedColumn<int> animals = GeneratedColumn<int>(
    'animals',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    rancherId,
    rancherName,
    status,
    herds,
    animals,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rancher_id')) {
      context.handle(
        _rancherIdMeta,
        rancherId.isAcceptableOrUnknown(data['rancher_id']!, _rancherIdMeta),
      );
    }
    if (data.containsKey('rancher_name')) {
      context.handle(
        _rancherNameMeta,
        rancherName.isAcceptableOrUnknown(
          data['rancher_name']!,
          _rancherNameMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('herds')) {
      context.handle(
        _herdsMeta,
        herds.isAcceptableOrUnknown(data['herds']!, _herdsMeta),
      );
    }
    if (data.containsKey('animals')) {
      context.handle(
        _animalsMeta,
        animals.isAcceptableOrUnknown(data['animals']!, _animalsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rancherId};
  @override
  ClientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClientRow(
      rancherId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rancher_id'],
      )!,
      rancherName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rancher_name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      herds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}herds'],
      )!,
      animals: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}animals'],
      )!,
    );
  }

  @override
  $ClientsTable createAlias(String alias) {
    return $ClientsTable(attachedDatabase, alias);
  }
}

class ClientRow extends DataClass implements Insertable<ClientRow> {
  final int rancherId;
  final String rancherName;
  final String status;
  final int herds;
  final int animals;
  const ClientRow({
    required this.rancherId,
    required this.rancherName,
    required this.status,
    required this.herds,
    required this.animals,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rancher_id'] = Variable<int>(rancherId);
    map['rancher_name'] = Variable<String>(rancherName);
    map['status'] = Variable<String>(status);
    map['herds'] = Variable<int>(herds);
    map['animals'] = Variable<int>(animals);
    return map;
  }

  ClientsCompanion toCompanion(bool nullToAbsent) {
    return ClientsCompanion(
      rancherId: Value(rancherId),
      rancherName: Value(rancherName),
      status: Value(status),
      herds: Value(herds),
      animals: Value(animals),
    );
  }

  factory ClientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClientRow(
      rancherId: serializer.fromJson<int>(json['rancherId']),
      rancherName: serializer.fromJson<String>(json['rancherName']),
      status: serializer.fromJson<String>(json['status']),
      herds: serializer.fromJson<int>(json['herds']),
      animals: serializer.fromJson<int>(json['animals']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rancherId': serializer.toJson<int>(rancherId),
      'rancherName': serializer.toJson<String>(rancherName),
      'status': serializer.toJson<String>(status),
      'herds': serializer.toJson<int>(herds),
      'animals': serializer.toJson<int>(animals),
    };
  }

  ClientRow copyWith({
    int? rancherId,
    String? rancherName,
    String? status,
    int? herds,
    int? animals,
  }) => ClientRow(
    rancherId: rancherId ?? this.rancherId,
    rancherName: rancherName ?? this.rancherName,
    status: status ?? this.status,
    herds: herds ?? this.herds,
    animals: animals ?? this.animals,
  );
  ClientRow copyWithCompanion(ClientsCompanion data) {
    return ClientRow(
      rancherId: data.rancherId.present ? data.rancherId.value : this.rancherId,
      rancherName: data.rancherName.present
          ? data.rancherName.value
          : this.rancherName,
      status: data.status.present ? data.status.value : this.status,
      herds: data.herds.present ? data.herds.value : this.herds,
      animals: data.animals.present ? data.animals.value : this.animals,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClientRow(')
          ..write('rancherId: $rancherId, ')
          ..write('rancherName: $rancherName, ')
          ..write('status: $status, ')
          ..write('herds: $herds, ')
          ..write('animals: $animals')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rancherId, rancherName, status, herds, animals);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClientRow &&
          other.rancherId == this.rancherId &&
          other.rancherName == this.rancherName &&
          other.status == this.status &&
          other.herds == this.herds &&
          other.animals == this.animals);
}

class ClientsCompanion extends UpdateCompanion<ClientRow> {
  final Value<int> rancherId;
  final Value<String> rancherName;
  final Value<String> status;
  final Value<int> herds;
  final Value<int> animals;
  const ClientsCompanion({
    this.rancherId = const Value.absent(),
    this.rancherName = const Value.absent(),
    this.status = const Value.absent(),
    this.herds = const Value.absent(),
    this.animals = const Value.absent(),
  });
  ClientsCompanion.insert({
    this.rancherId = const Value.absent(),
    this.rancherName = const Value.absent(),
    this.status = const Value.absent(),
    this.herds = const Value.absent(),
    this.animals = const Value.absent(),
  });
  static Insertable<ClientRow> custom({
    Expression<int>? rancherId,
    Expression<String>? rancherName,
    Expression<String>? status,
    Expression<int>? herds,
    Expression<int>? animals,
  }) {
    return RawValuesInsertable({
      if (rancherId != null) 'rancher_id': rancherId,
      if (rancherName != null) 'rancher_name': rancherName,
      if (status != null) 'status': status,
      if (herds != null) 'herds': herds,
      if (animals != null) 'animals': animals,
    });
  }

  ClientsCompanion copyWith({
    Value<int>? rancherId,
    Value<String>? rancherName,
    Value<String>? status,
    Value<int>? herds,
    Value<int>? animals,
  }) {
    return ClientsCompanion(
      rancherId: rancherId ?? this.rancherId,
      rancherName: rancherName ?? this.rancherName,
      status: status ?? this.status,
      herds: herds ?? this.herds,
      animals: animals ?? this.animals,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rancherId.present) {
      map['rancher_id'] = Variable<int>(rancherId.value);
    }
    if (rancherName.present) {
      map['rancher_name'] = Variable<String>(rancherName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (herds.present) {
      map['herds'] = Variable<int>(herds.value);
    }
    if (animals.present) {
      map['animals'] = Variable<int>(animals.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClientsCompanion(')
          ..write('rancherId: $rancherId, ')
          ..write('rancherName: $rancherName, ')
          ..write('status: $status, ')
          ..write('herds: $herds, ')
          ..write('animals: $animals')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, DeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<String> serialNumber = GeneratedColumn<String>(
    'serial_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _herdIdMeta = const VerificationMeta('herdId');
  @override
  late final GeneratedColumn<int> herdId = GeneratedColumn<int>(
    'herd_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _animalIdMeta = const VerificationMeta(
    'animalId',
  );
  @override
  late final GeneratedColumn<int> animalId = GeneratedColumn<int>(
    'animal_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingTypeMeta = const VerificationMeta(
    'readingType',
  );
  @override
  late final GeneratedColumn<String> readingType = GeneratedColumn<String>(
    'reading_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingValueMeta = const VerificationMeta(
    'readingValue',
  );
  @override
  late final GeneratedColumn<double> readingValue = GeneratedColumn<double>(
    'reading_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingUnitMeta = const VerificationMeta(
    'readingUnit',
  );
  @override
  late final GeneratedColumn<String> readingUnit = GeneratedColumn<String>(
    'reading_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingAtMeta = const VerificationMeta(
    'readingAt',
  );
  @override
  late final GeneratedColumn<String> readingAt = GeneratedColumn<String>(
    'reading_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readingCountMeta = const VerificationMeta(
    'readingCount',
  );
  @override
  late final GeneratedColumn<int> readingCount = GeneratedColumn<int>(
    'reading_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    serialNumber,
    status,
    herdId,
    animalId,
    readingType,
    readingValue,
    readingUnit,
    readingAt,
    readingCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceRow> instance, {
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
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('herd_id')) {
      context.handle(
        _herdIdMeta,
        herdId.isAcceptableOrUnknown(data['herd_id']!, _herdIdMeta),
      );
    }
    if (data.containsKey('animal_id')) {
      context.handle(
        _animalIdMeta,
        animalId.isAcceptableOrUnknown(data['animal_id']!, _animalIdMeta),
      );
    }
    if (data.containsKey('reading_type')) {
      context.handle(
        _readingTypeMeta,
        readingType.isAcceptableOrUnknown(
          data['reading_type']!,
          _readingTypeMeta,
        ),
      );
    }
    if (data.containsKey('reading_value')) {
      context.handle(
        _readingValueMeta,
        readingValue.isAcceptableOrUnknown(
          data['reading_value']!,
          _readingValueMeta,
        ),
      );
    }
    if (data.containsKey('reading_unit')) {
      context.handle(
        _readingUnitMeta,
        readingUnit.isAcceptableOrUnknown(
          data['reading_unit']!,
          _readingUnitMeta,
        ),
      );
    }
    if (data.containsKey('reading_at')) {
      context.handle(
        _readingAtMeta,
        readingAt.isAcceptableOrUnknown(data['reading_at']!, _readingAtMeta),
      );
    }
    if (data.containsKey('reading_count')) {
      context.handle(
        _readingCountMeta,
        readingCount.isAcceptableOrUnknown(
          data['reading_count']!,
          _readingCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      herdId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}herd_id'],
      ),
      animalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}animal_id'],
      ),
      readingType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_type'],
      ),
      readingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}reading_value'],
      ),
      readingUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_unit'],
      ),
      readingAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_at'],
      ),
      readingCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reading_count'],
      )!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class DeviceRow extends DataClass implements Insertable<DeviceRow> {
  final int id;
  final String name;
  final String type;
  final String serialNumber;
  final String status;
  final int? herdId;
  final int? animalId;
  final String? readingType;
  final double? readingValue;
  final String? readingUnit;
  final String? readingAt;
  final int readingCount;
  const DeviceRow({
    required this.id,
    required this.name,
    required this.type,
    required this.serialNumber,
    required this.status,
    this.herdId,
    this.animalId,
    this.readingType,
    this.readingValue,
    this.readingUnit,
    this.readingAt,
    required this.readingCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['serial_number'] = Variable<String>(serialNumber);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || herdId != null) {
      map['herd_id'] = Variable<int>(herdId);
    }
    if (!nullToAbsent || animalId != null) {
      map['animal_id'] = Variable<int>(animalId);
    }
    if (!nullToAbsent || readingType != null) {
      map['reading_type'] = Variable<String>(readingType);
    }
    if (!nullToAbsent || readingValue != null) {
      map['reading_value'] = Variable<double>(readingValue);
    }
    if (!nullToAbsent || readingUnit != null) {
      map['reading_unit'] = Variable<String>(readingUnit);
    }
    if (!nullToAbsent || readingAt != null) {
      map['reading_at'] = Variable<String>(readingAt);
    }
    map['reading_count'] = Variable<int>(readingCount);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      serialNumber: Value(serialNumber),
      status: Value(status),
      herdId: herdId == null && nullToAbsent
          ? const Value.absent()
          : Value(herdId),
      animalId: animalId == null && nullToAbsent
          ? const Value.absent()
          : Value(animalId),
      readingType: readingType == null && nullToAbsent
          ? const Value.absent()
          : Value(readingType),
      readingValue: readingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(readingValue),
      readingUnit: readingUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(readingUnit),
      readingAt: readingAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readingAt),
      readingCount: Value(readingCount),
    );
  }

  factory DeviceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      serialNumber: serializer.fromJson<String>(json['serialNumber']),
      status: serializer.fromJson<String>(json['status']),
      herdId: serializer.fromJson<int?>(json['herdId']),
      animalId: serializer.fromJson<int?>(json['animalId']),
      readingType: serializer.fromJson<String?>(json['readingType']),
      readingValue: serializer.fromJson<double?>(json['readingValue']),
      readingUnit: serializer.fromJson<String?>(json['readingUnit']),
      readingAt: serializer.fromJson<String?>(json['readingAt']),
      readingCount: serializer.fromJson<int>(json['readingCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'serialNumber': serializer.toJson<String>(serialNumber),
      'status': serializer.toJson<String>(status),
      'herdId': serializer.toJson<int?>(herdId),
      'animalId': serializer.toJson<int?>(animalId),
      'readingType': serializer.toJson<String?>(readingType),
      'readingValue': serializer.toJson<double?>(readingValue),
      'readingUnit': serializer.toJson<String?>(readingUnit),
      'readingAt': serializer.toJson<String?>(readingAt),
      'readingCount': serializer.toJson<int>(readingCount),
    };
  }

  DeviceRow copyWith({
    int? id,
    String? name,
    String? type,
    String? serialNumber,
    String? status,
    Value<int?> herdId = const Value.absent(),
    Value<int?> animalId = const Value.absent(),
    Value<String?> readingType = const Value.absent(),
    Value<double?> readingValue = const Value.absent(),
    Value<String?> readingUnit = const Value.absent(),
    Value<String?> readingAt = const Value.absent(),
    int? readingCount,
  }) => DeviceRow(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    serialNumber: serialNumber ?? this.serialNumber,
    status: status ?? this.status,
    herdId: herdId.present ? herdId.value : this.herdId,
    animalId: animalId.present ? animalId.value : this.animalId,
    readingType: readingType.present ? readingType.value : this.readingType,
    readingValue: readingValue.present ? readingValue.value : this.readingValue,
    readingUnit: readingUnit.present ? readingUnit.value : this.readingUnit,
    readingAt: readingAt.present ? readingAt.value : this.readingAt,
    readingCount: readingCount ?? this.readingCount,
  );
  DeviceRow copyWithCompanion(DevicesCompanion data) {
    return DeviceRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      status: data.status.present ? data.status.value : this.status,
      herdId: data.herdId.present ? data.herdId.value : this.herdId,
      animalId: data.animalId.present ? data.animalId.value : this.animalId,
      readingType: data.readingType.present
          ? data.readingType.value
          : this.readingType,
      readingValue: data.readingValue.present
          ? data.readingValue.value
          : this.readingValue,
      readingUnit: data.readingUnit.present
          ? data.readingUnit.value
          : this.readingUnit,
      readingAt: data.readingAt.present ? data.readingAt.value : this.readingAt,
      readingCount: data.readingCount.present
          ? data.readingCount.value
          : this.readingCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('status: $status, ')
          ..write('herdId: $herdId, ')
          ..write('animalId: $animalId, ')
          ..write('readingType: $readingType, ')
          ..write('readingValue: $readingValue, ')
          ..write('readingUnit: $readingUnit, ')
          ..write('readingAt: $readingAt, ')
          ..write('readingCount: $readingCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    serialNumber,
    status,
    herdId,
    animalId,
    readingType,
    readingValue,
    readingUnit,
    readingAt,
    readingCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.serialNumber == this.serialNumber &&
          other.status == this.status &&
          other.herdId == this.herdId &&
          other.animalId == this.animalId &&
          other.readingType == this.readingType &&
          other.readingValue == this.readingValue &&
          other.readingUnit == this.readingUnit &&
          other.readingAt == this.readingAt &&
          other.readingCount == this.readingCount);
}

class DevicesCompanion extends UpdateCompanion<DeviceRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> serialNumber;
  final Value<String> status;
  final Value<int?> herdId;
  final Value<int?> animalId;
  final Value<String?> readingType;
  final Value<double?> readingValue;
  final Value<String?> readingUnit;
  final Value<String?> readingAt;
  final Value<int> readingCount;
  const DevicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.herdId = const Value.absent(),
    this.animalId = const Value.absent(),
    this.readingType = const Value.absent(),
    this.readingValue = const Value.absent(),
    this.readingUnit = const Value.absent(),
    this.readingAt = const Value.absent(),
    this.readingCount = const Value.absent(),
  });
  DevicesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.herdId = const Value.absent(),
    this.animalId = const Value.absent(),
    this.readingType = const Value.absent(),
    this.readingValue = const Value.absent(),
    this.readingUnit = const Value.absent(),
    this.readingAt = const Value.absent(),
    this.readingCount = const Value.absent(),
  });
  static Insertable<DeviceRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? serialNumber,
    Expression<String>? status,
    Expression<int>? herdId,
    Expression<int>? animalId,
    Expression<String>? readingType,
    Expression<double>? readingValue,
    Expression<String>? readingUnit,
    Expression<String>? readingAt,
    Expression<int>? readingCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (status != null) 'status': status,
      if (herdId != null) 'herd_id': herdId,
      if (animalId != null) 'animal_id': animalId,
      if (readingType != null) 'reading_type': readingType,
      if (readingValue != null) 'reading_value': readingValue,
      if (readingUnit != null) 'reading_unit': readingUnit,
      if (readingAt != null) 'reading_at': readingAt,
      if (readingCount != null) 'reading_count': readingCount,
    });
  }

  DevicesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String>? serialNumber,
    Value<String>? status,
    Value<int?>? herdId,
    Value<int?>? animalId,
    Value<String?>? readingType,
    Value<double?>? readingValue,
    Value<String?>? readingUnit,
    Value<String?>? readingAt,
    Value<int>? readingCount,
  }) {
    return DevicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      serialNumber: serialNumber ?? this.serialNumber,
      status: status ?? this.status,
      herdId: herdId ?? this.herdId,
      animalId: animalId ?? this.animalId,
      readingType: readingType ?? this.readingType,
      readingValue: readingValue ?? this.readingValue,
      readingUnit: readingUnit ?? this.readingUnit,
      readingAt: readingAt ?? this.readingAt,
      readingCount: readingCount ?? this.readingCount,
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
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<String>(serialNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (herdId.present) {
      map['herd_id'] = Variable<int>(herdId.value);
    }
    if (animalId.present) {
      map['animal_id'] = Variable<int>(animalId.value);
    }
    if (readingType.present) {
      map['reading_type'] = Variable<String>(readingType.value);
    }
    if (readingValue.present) {
      map['reading_value'] = Variable<double>(readingValue.value);
    }
    if (readingUnit.present) {
      map['reading_unit'] = Variable<String>(readingUnit.value);
    }
    if (readingAt.present) {
      map['reading_at'] = Variable<String>(readingAt.value);
    }
    if (readingCount.present) {
      map['reading_count'] = Variable<int>(readingCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('status: $status, ')
          ..write('herdId: $herdId, ')
          ..write('animalId: $animalId, ')
          ..write('readingType: $readingType, ')
          ..write('readingValue: $readingValue, ')
          ..write('readingUnit: $readingUnit, ')
          ..write('readingAt: $readingAt, ')
          ..write('readingCount: $readingCount')
          ..write(')'))
        .toString();
  }
}

class $PendingOperationsTable extends PendingOperations
    with TableInfo<$PendingOperationsTable, PendingOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    kind,
    localId,
    payload,
    createdAt,
    attempts,
    failed,
    lastError,
    idempotencyKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOperationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  PendingOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOperationRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
    );
  }

  @override
  $PendingOperationsTable createAlias(String alias) {
    return $PendingOperationsTable(attachedDatabase, alias);
  }
}

class PendingOperationRow extends DataClass
    implements Insertable<PendingOperationRow> {
  final int seq;
  final String kind;

  /// Negative id of the cached record this change created.
  final int localId;

  /// JSON of the request body.
  final String payload;
  final int createdAt;
  final int attempts;
  final bool failed;
  final String? lastError;

  /// Sent as `Idempotency-Key` on every try of this change.
  final String idempotencyKey;
  const PendingOperationRow({
    required this.seq,
    required this.kind,
    required this.localId,
    required this.payload,
    required this.createdAt,
    required this.attempts,
    required this.failed,
    this.lastError,
    required this.idempotencyKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['kind'] = Variable<String>(kind);
    map['local_id'] = Variable<int>(localId);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<int>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    map['failed'] = Variable<bool>(failed);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    return map;
  }

  PendingOperationsCompanion toCompanion(bool nullToAbsent) {
    return PendingOperationsCompanion(
      seq: Value(seq),
      kind: Value(kind),
      localId: Value(localId),
      payload: Value(payload),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      failed: Value(failed),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      idempotencyKey: Value(idempotencyKey),
    );
  }

  factory PendingOperationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOperationRow(
      seq: serializer.fromJson<int>(json['seq']),
      kind: serializer.fromJson<String>(json['kind']),
      localId: serializer.fromJson<int>(json['localId']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      failed: serializer.fromJson<bool>(json['failed']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'kind': serializer.toJson<String>(kind),
      'localId': serializer.toJson<int>(localId),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<int>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'failed': serializer.toJson<bool>(failed),
      'lastError': serializer.toJson<String?>(lastError),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
    };
  }

  PendingOperationRow copyWith({
    int? seq,
    String? kind,
    int? localId,
    String? payload,
    int? createdAt,
    int? attempts,
    bool? failed,
    Value<String?> lastError = const Value.absent(),
    String? idempotencyKey,
  }) => PendingOperationRow(
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    localId: localId ?? this.localId,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    failed: failed ?? this.failed,
    lastError: lastError.present ? lastError.value : this.lastError,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
  );
  PendingOperationRow copyWithCompanion(PendingOperationsCompanion data) {
    return PendingOperationRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      kind: data.kind.present ? data.kind.value : this.kind,
      localId: data.localId.present ? data.localId.value : this.localId,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      failed: data.failed.present ? data.failed.value : this.failed,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationRow(')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('localId: $localId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('failed: $failed, ')
          ..write('lastError: $lastError, ')
          ..write('idempotencyKey: $idempotencyKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    kind,
    localId,
    payload,
    createdAt,
    attempts,
    failed,
    lastError,
    idempotencyKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOperationRow &&
          other.seq == this.seq &&
          other.kind == this.kind &&
          other.localId == this.localId &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.failed == this.failed &&
          other.lastError == this.lastError &&
          other.idempotencyKey == this.idempotencyKey);
}

class PendingOperationsCompanion extends UpdateCompanion<PendingOperationRow> {
  final Value<int> seq;
  final Value<String> kind;
  final Value<int> localId;
  final Value<String> payload;
  final Value<int> createdAt;
  final Value<int> attempts;
  final Value<bool> failed;
  final Value<String?> lastError;
  final Value<String> idempotencyKey;
  const PendingOperationsCompanion({
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.localId = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.failed = const Value.absent(),
    this.lastError = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
  });
  PendingOperationsCompanion.insert({
    this.seq = const Value.absent(),
    required String kind,
    required int localId,
    required String payload,
    required int createdAt,
    this.attempts = const Value.absent(),
    this.failed = const Value.absent(),
    this.lastError = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
  }) : kind = Value(kind),
       localId = Value(localId),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<PendingOperationRow> custom({
    Expression<int>? seq,
    Expression<String>? kind,
    Expression<int>? localId,
    Expression<String>? payload,
    Expression<int>? createdAt,
    Expression<int>? attempts,
    Expression<bool>? failed,
    Expression<String>? lastError,
    Expression<String>? idempotencyKey,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (kind != null) 'kind': kind,
      if (localId != null) 'local_id': localId,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (failed != null) 'failed': failed,
      if (lastError != null) 'last_error': lastError,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
    });
  }

  PendingOperationsCompanion copyWith({
    Value<int>? seq,
    Value<String>? kind,
    Value<int>? localId,
    Value<String>? payload,
    Value<int>? createdAt,
    Value<int>? attempts,
    Value<bool>? failed,
    Value<String?>? lastError,
    Value<String>? idempotencyKey,
  }) {
    return PendingOperationsCompanion(
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      localId: localId ?? this.localId,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      failed: failed ?? this.failed,
      lastError: lastError ?? this.lastError,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOperationsCompanion(')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('localId: $localId, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('failed: $failed, ')
          ..write('lastError: $lastError, ')
          ..write('idempotencyKey: $idempotencyKey')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HerdsTable herds = $HerdsTable(this);
  late final $CorralsTable corrals = $CorralsTable(this);
  late final $AnimalsTable animals = $AnimalsTable(this);
  late final $HealthEventsTable healthEvents = $HealthEventsTable(this);
  late final $ActivitiesTable activities = $ActivitiesTable(this);
  late final $FinancialRecordsTable financialRecords = $FinancialRecordsTable(
    this,
  );
  late final $ClientsTable clients = $ClientsTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $PendingOperationsTable pendingOperations =
      $PendingOperationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    herds,
    corrals,
    animals,
    healthEvents,
    activities,
    financialRecords,
    clients,
    devices,
    pendingOperations,
  ];
}

typedef $$HerdsTableCreateCompanionBuilder = HerdsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> location,
  Value<String> owner,
  required int ownerId,
  Value<int?> veterinarianId,
  Value<String> mainType,
});
typedef $$HerdsTableUpdateCompanionBuilder = HerdsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> location,
  Value<String> owner,
  Value<int> ownerId,
  Value<int?> veterinarianId,
  Value<String> mainType,
});

class $$HerdsTableFilterComposer extends Composer<_$AppDatabase, $HerdsTable> {
  $$HerdsTableFilterComposer({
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

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mainType => $composableBuilder(
    column: $table.mainType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HerdsTableOrderingComposer
    extends Composer<_$AppDatabase, $HerdsTable> {
  $$HerdsTableOrderingComposer({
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

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainType => $composableBuilder(
    column: $table.mainType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HerdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HerdsTable> {
  $$HerdsTableAnnotationComposer({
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

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mainType =>
      $composableBuilder(column: $table.mainType, builder: (column) => column);
}

class $$HerdsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HerdsTable,
          HerdRow,
          $$HerdsTableFilterComposer,
          $$HerdsTableOrderingComposer,
          $$HerdsTableAnnotationComposer,
          $$HerdsTableCreateCompanionBuilder,
          $$HerdsTableUpdateCompanionBuilder,
          (HerdRow, BaseReferences<_$AppDatabase, $HerdsTable, HerdRow>),
          HerdRow,
          PrefetchHooks Function()
        > {
  $$HerdsTableTableManager(_$AppDatabase db, $HerdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HerdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HerdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HerdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<int> ownerId = const Value.absent(),
                Value<int?> veterinarianId = const Value.absent(),
                Value<String> mainType = const Value.absent(),
              }) => HerdsCompanion(
                id: id,
                name: name,
                location: location,
                owner: owner,
                ownerId: ownerId,
                veterinarianId: veterinarianId,
                mainType: mainType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> location = const Value.absent(),
                Value<String> owner = const Value.absent(),
                required int ownerId,
                Value<int?> veterinarianId = const Value.absent(),
                Value<String> mainType = const Value.absent(),
              }) => HerdsCompanion.insert(
                id: id,
                name: name,
                location: location,
                owner: owner,
                ownerId: ownerId,
                veterinarianId: veterinarianId,
                mainType: mainType,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HerdsTable, HerdRow>(table),
                  BaseReferences<_$AppDatabase, $HerdsTable, HerdRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HerdsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HerdsTable,
      HerdRow,
      $$HerdsTableFilterComposer,
      $$HerdsTableOrderingComposer,
      $$HerdsTableAnnotationComposer,
      $$HerdsTableCreateCompanionBuilder,
      $$HerdsTableUpdateCompanionBuilder,
      (HerdRow, BaseReferences<_$AppDatabase, $HerdsTable, HerdRow>),
      HerdRow,
      PrefetchHooks Function()
    >;
typedef $$CorralsTableCreateCompanionBuilder = CorralsCompanion Function({
  Value<int> id,
  required String name,
  required int herdId,
});
typedef $$CorralsTableUpdateCompanionBuilder = CorralsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> herdId,
});

class $$CorralsTableFilterComposer
    extends Composer<_$AppDatabase, $CorralsTable> {
  $$CorralsTableFilterComposer({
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

  ColumnFilters<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CorralsTableOrderingComposer
    extends Composer<_$AppDatabase, $CorralsTable> {
  $$CorralsTableOrderingComposer({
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

  ColumnOrderings<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CorralsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CorralsTable> {
  $$CorralsTableAnnotationComposer({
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

  GeneratedColumn<int> get herdId =>
      $composableBuilder(column: $table.herdId, builder: (column) => column);
}

class $$CorralsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CorralsTable,
          CorralRow,
          $$CorralsTableFilterComposer,
          $$CorralsTableOrderingComposer,
          $$CorralsTableAnnotationComposer,
          $$CorralsTableCreateCompanionBuilder,
          $$CorralsTableUpdateCompanionBuilder,
          (CorralRow, BaseReferences<_$AppDatabase, $CorralsTable, CorralRow>),
          CorralRow,
          PrefetchHooks Function()
        > {
  $$CorralsTableTableManager(_$AppDatabase db, $CorralsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorralsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorralsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorralsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> herdId = const Value.absent(),
          }) => CorralsCompanion(id: id, name: name, herdId: herdId),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required int herdId,
          }) => CorralsCompanion.insert(id: id, name: name, herdId: herdId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CorralsTable, CorralRow>(table),
                  BaseReferences<_$AppDatabase, $CorralsTable, CorralRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CorralsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CorralsTable,
      CorralRow,
      $$CorralsTableFilterComposer,
      $$CorralsTableOrderingComposer,
      $$CorralsTableAnnotationComposer,
      $$CorralsTableCreateCompanionBuilder,
      $$CorralsTableUpdateCompanionBuilder,
      (CorralRow, BaseReferences<_$AppDatabase, $CorralsTable, CorralRow>),
      CorralRow,
      PrefetchHooks Function()
    >;
typedef $$AnimalsTableCreateCompanionBuilder = AnimalsCompanion Function({
  Value<int> id,
  Value<String> tag,
  required String name,
  Value<String> species,
  Value<String> breed,
  Value<String> gender,
  Value<String?> birthDate,
  Value<double> weight,
  Value<String> status,
  required int herdId,
  Value<int?> corralId,
  Value<String?> source,
  Value<String?> ageRange,
  Value<String?> imageUrl,
  Value<int> version,
});
typedef $$AnimalsTableUpdateCompanionBuilder = AnimalsCompanion Function({
  Value<int> id,
  Value<String> tag,
  Value<String> name,
  Value<String> species,
  Value<String> breed,
  Value<String> gender,
  Value<String?> birthDate,
  Value<double> weight,
  Value<String> status,
  Value<int> herdId,
  Value<int?> corralId,
  Value<String?> source,
  Value<String?> ageRange,
  Value<String?> imageUrl,
  Value<int> version,
});

class $$AnimalsTableFilterComposer
    extends Composer<_$AppDatabase, $AnimalsTable> {
  $$AnimalsTableFilterComposer({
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

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get corralId => $composableBuilder(
    column: $table.corralId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageRange => $composableBuilder(
    column: $table.ageRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnimalsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnimalsTable> {
  $$AnimalsTableOrderingComposer({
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

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breed => $composableBuilder(
    column: $table.breed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get corralId => $composableBuilder(
    column: $table.corralId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageRange => $composableBuilder(
    column: $table.ageRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnimalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnimalsTable> {
  $$AnimalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get breed =>
      $composableBuilder(column: $table.breed, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get herdId =>
      $composableBuilder(column: $table.herdId, builder: (column) => column);

  GeneratedColumn<int> get corralId =>
      $composableBuilder(column: $table.corralId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get ageRange =>
      $composableBuilder(column: $table.ageRange, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$AnimalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnimalsTable,
          AnimalRow,
          $$AnimalsTableFilterComposer,
          $$AnimalsTableOrderingComposer,
          $$AnimalsTableAnnotationComposer,
          $$AnimalsTableCreateCompanionBuilder,
          $$AnimalsTableUpdateCompanionBuilder,
          (AnimalRow, BaseReferences<_$AppDatabase, $AnimalsTable, AnimalRow>),
          AnimalRow,
          PrefetchHooks Function()
        > {
  $$AnimalsTableTableManager(_$AppDatabase db, $AnimalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnimalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnimalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnimalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tag = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> species = const Value.absent(),
                Value<String> breed = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> birthDate = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> herdId = const Value.absent(),
                Value<int?> corralId = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> ageRange = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => AnimalsCompanion(
                id: id,
                tag: tag,
                name: name,
                species: species,
                breed: breed,
                gender: gender,
                birthDate: birthDate,
                weight: weight,
                status: status,
                herdId: herdId,
                corralId: corralId,
                source: source,
                ageRange: ageRange,
                imageUrl: imageUrl,
                version: version,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tag = const Value.absent(),
                required String name,
                Value<String> species = const Value.absent(),
                Value<String> breed = const Value.absent(),
                Value<String> gender = const Value.absent(),
                Value<String?> birthDate = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<String> status = const Value.absent(),
                required int herdId,
                Value<int?> corralId = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> ageRange = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => AnimalsCompanion.insert(
                id: id,
                tag: tag,
                name: name,
                species: species,
                breed: breed,
                gender: gender,
                birthDate: birthDate,
                weight: weight,
                status: status,
                herdId: herdId,
                corralId: corralId,
                source: source,
                ageRange: ageRange,
                imageUrl: imageUrl,
                version: version,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnimalsTable, AnimalRow>(table),
                  BaseReferences<_$AppDatabase, $AnimalsTable, AnimalRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnimalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnimalsTable,
      AnimalRow,
      $$AnimalsTableFilterComposer,
      $$AnimalsTableOrderingComposer,
      $$AnimalsTableAnnotationComposer,
      $$AnimalsTableCreateCompanionBuilder,
      $$AnimalsTableUpdateCompanionBuilder,
      (AnimalRow, BaseReferences<_$AppDatabase, $AnimalsTable, AnimalRow>),
      AnimalRow,
      PrefetchHooks Function()
    >;
typedef $$HealthEventsTableCreateCompanionBuilder =
    HealthEventsCompanion Function({
      Value<int> id,
      required int animalId,
      Value<String> type,
      Value<String> date,
      Value<String> description,
      Value<String> veterinarian,
      Value<String> diagnosis,
      Value<String> treatment,
      Value<String> prescription,
      Value<String> followUp,
      Value<String?> nextDueDate,
      Value<int> version,
    });
typedef $$HealthEventsTableUpdateCompanionBuilder =
    HealthEventsCompanion Function({
      Value<int> id,
      Value<int> animalId,
      Value<String> type,
      Value<String> date,
      Value<String> description,
      Value<String> veterinarian,
      Value<String> diagnosis,
      Value<String> treatment,
      Value<String> prescription,
      Value<String> followUp,
      Value<String?> nextDueDate,
      Value<int> version,
    });

class $$HealthEventsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthEventsTable> {
  $$HealthEventsTableFilterComposer({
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

  ColumnFilters<int> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get veterinarian => $composableBuilder(
    column: $table.veterinarian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get treatment => $composableBuilder(
    column: $table.treatment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prescription => $composableBuilder(
    column: $table.prescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get followUp => $composableBuilder(
    column: $table.followUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthEventsTable> {
  $$HealthEventsTableOrderingComposer({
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

  ColumnOrderings<int> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get veterinarian => $composableBuilder(
    column: $table.veterinarian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosis => $composableBuilder(
    column: $table.diagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get treatment => $composableBuilder(
    column: $table.treatment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prescription => $composableBuilder(
    column: $table.prescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get followUp => $composableBuilder(
    column: $table.followUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthEventsTable> {
  $$HealthEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get veterinarian => $composableBuilder(
    column: $table.veterinarian,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diagnosis =>
      $composableBuilder(column: $table.diagnosis, builder: (column) => column);

  GeneratedColumn<String> get treatment =>
      $composableBuilder(column: $table.treatment, builder: (column) => column);

  GeneratedColumn<String> get prescription => $composableBuilder(
    column: $table.prescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get followUp =>
      $composableBuilder(column: $table.followUp, builder: (column) => column);

  GeneratedColumn<String> get nextDueDate => $composableBuilder(
    column: $table.nextDueDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$HealthEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthEventsTable,
          HealthEventRow,
          $$HealthEventsTableFilterComposer,
          $$HealthEventsTableOrderingComposer,
          $$HealthEventsTableAnnotationComposer,
          $$HealthEventsTableCreateCompanionBuilder,
          $$HealthEventsTableUpdateCompanionBuilder,
          (
            HealthEventRow,
            BaseReferences<_$AppDatabase, $HealthEventsTable, HealthEventRow>,
          ),
          HealthEventRow,
          PrefetchHooks Function()
        > {
  $$HealthEventsTableTableManager(_$AppDatabase db, $HealthEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> animalId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> veterinarian = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<String> treatment = const Value.absent(),
                Value<String> prescription = const Value.absent(),
                Value<String> followUp = const Value.absent(),
                Value<String?> nextDueDate = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => HealthEventsCompanion(
                id: id,
                animalId: animalId,
                type: type,
                date: date,
                description: description,
                veterinarian: veterinarian,
                diagnosis: diagnosis,
                treatment: treatment,
                prescription: prescription,
                followUp: followUp,
                nextDueDate: nextDueDate,
                version: version,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int animalId,
                Value<String> type = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> veterinarian = const Value.absent(),
                Value<String> diagnosis = const Value.absent(),
                Value<String> treatment = const Value.absent(),
                Value<String> prescription = const Value.absent(),
                Value<String> followUp = const Value.absent(),
                Value<String?> nextDueDate = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => HealthEventsCompanion.insert(
                id: id,
                animalId: animalId,
                type: type,
                date: date,
                description: description,
                veterinarian: veterinarian,
                diagnosis: diagnosis,
                treatment: treatment,
                prescription: prescription,
                followUp: followUp,
                nextDueDate: nextDueDate,
                version: version,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthEventsTable, HealthEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthEventsTable,
                    HealthEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthEventsTable,
      HealthEventRow,
      $$HealthEventsTableFilterComposer,
      $$HealthEventsTableOrderingComposer,
      $$HealthEventsTableAnnotationComposer,
      $$HealthEventsTableCreateCompanionBuilder,
      $$HealthEventsTableUpdateCompanionBuilder,
      (
        HealthEventRow,
        BaseReferences<_$AppDatabase, $HealthEventsTable, HealthEventRow>,
      ),
      HealthEventRow,
      PrefetchHooks Function()
    >;
typedef $$ActivitiesTableCreateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  Value<int?> ownerId,
  Value<int?> veterinarianId,
  Value<String> title,
  Value<String> type,
  Value<String> date,
  Value<String> priority,
  Value<String> status,
  Value<int> version,
});
typedef $$ActivitiesTableUpdateCompanionBuilder = ActivitiesCompanion Function({
  Value<int> id,
  Value<int?> ownerId,
  Value<int?> veterinarianId,
  Value<String> title,
  Value<String> type,
  Value<String> date,
  Value<String> priority,
  Value<String> status,
  Value<int> version,
});

class $$ActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableFilterComposer({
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

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableOrderingComposer({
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

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ActivitiesTable> {
  $$ActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<int> get veterinarianId => $composableBuilder(
    column: $table.veterinarianId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$ActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ActivitiesTable,
          ActivityRow,
          $$ActivitiesTableFilterComposer,
          $$ActivitiesTableOrderingComposer,
          $$ActivitiesTableAnnotationComposer,
          $$ActivitiesTableCreateCompanionBuilder,
          $$ActivitiesTableUpdateCompanionBuilder,
          (
            ActivityRow,
            BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
          ),
          ActivityRow,
          PrefetchHooks Function()
        > {
  $$ActivitiesTableTableManager(_$AppDatabase db, $ActivitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<int?> veterinarianId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => ActivitiesCompanion(
                id: id,
                ownerId: ownerId,
                veterinarianId: veterinarianId,
                title: title,
                type: type,
                date: date,
                priority: priority,
                status: status,
                version: version,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> ownerId = const Value.absent(),
                Value<int?> veterinarianId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => ActivitiesCompanion.insert(
                id: id,
                ownerId: ownerId,
                veterinarianId: veterinarianId,
                title: title,
                type: type,
                date: date,
                priority: priority,
                status: status,
                version: version,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ActivitiesTable, ActivityRow>(table),
                  BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ActivitiesTable,
      ActivityRow,
      $$ActivitiesTableFilterComposer,
      $$ActivitiesTableOrderingComposer,
      $$ActivitiesTableAnnotationComposer,
      $$ActivitiesTableCreateCompanionBuilder,
      $$ActivitiesTableUpdateCompanionBuilder,
      (
        ActivityRow,
        BaseReferences<_$AppDatabase, $ActivitiesTable, ActivityRow>,
      ),
      ActivityRow,
      PrefetchHooks Function()
    >;
typedef $$FinancialRecordsTableCreateCompanionBuilder =
    FinancialRecordsCompanion Function({
      Value<int> id,
      required int ownerId,
      Value<String> type,
      Value<String> category,
      Value<double> amount,
      Value<String> date,
      Value<String> description,
      Value<int> version,
    });
typedef $$FinancialRecordsTableUpdateCompanionBuilder =
    FinancialRecordsCompanion Function({
      Value<int> id,
      Value<int> ownerId,
      Value<String> type,
      Value<String> category,
      Value<double> amount,
      Value<String> date,
      Value<String> description,
      Value<int> version,
    });

class $$FinancialRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $FinancialRecordsTable> {
  $$FinancialRecordsTableFilterComposer({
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

  ColumnFilters<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FinancialRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancialRecordsTable> {
  $$FinancialRecordsTableOrderingComposer({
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

  ColumnOrderings<int> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancialRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancialRecordsTable> {
  $$FinancialRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);
}

class $$FinancialRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinancialRecordsTable,
          FinancialRecordRow,
          $$FinancialRecordsTableFilterComposer,
          $$FinancialRecordsTableOrderingComposer,
          $$FinancialRecordsTableAnnotationComposer,
          $$FinancialRecordsTableCreateCompanionBuilder,
          $$FinancialRecordsTableUpdateCompanionBuilder,
          (
            FinancialRecordRow,
            BaseReferences<
              _$AppDatabase,
              $FinancialRecordsTable,
              FinancialRecordRow
            >,
          ),
          FinancialRecordRow,
          PrefetchHooks Function()
        > {
  $$FinancialRecordsTableTableManager(
    _$AppDatabase db,
    $FinancialRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ownerId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => FinancialRecordsCompanion(
                id: id,
                ownerId: ownerId,
                type: type,
                category: category,
                amount: amount,
                date: date,
                description: description,
                version: version,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ownerId,
                Value<String> type = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> version = const Value.absent(),
              }) => FinancialRecordsCompanion.insert(
                id: id,
                ownerId: ownerId,
                type: type,
                category: category,
                amount: amount,
                date: date,
                description: description,
                version: version,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancialRecordsTable, FinancialRecordRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $FinancialRecordsTable,
                    FinancialRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FinancialRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinancialRecordsTable,
      FinancialRecordRow,
      $$FinancialRecordsTableFilterComposer,
      $$FinancialRecordsTableOrderingComposer,
      $$FinancialRecordsTableAnnotationComposer,
      $$FinancialRecordsTableCreateCompanionBuilder,
      $$FinancialRecordsTableUpdateCompanionBuilder,
      (
        FinancialRecordRow,
        BaseReferences<
          _$AppDatabase,
          $FinancialRecordsTable,
          FinancialRecordRow
        >,
      ),
      FinancialRecordRow,
      PrefetchHooks Function()
    >;
typedef $$ClientsTableCreateCompanionBuilder = ClientsCompanion Function({
  Value<int> rancherId,
  Value<String> rancherName,
  Value<String> status,
  Value<int> herds,
  Value<int> animals,
});
typedef $$ClientsTableUpdateCompanionBuilder = ClientsCompanion Function({
  Value<int> rancherId,
  Value<String> rancherName,
  Value<String> status,
  Value<int> herds,
  Value<int> animals,
});

class $$ClientsTableFilterComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rancherId => $composableBuilder(
    column: $table.rancherId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rancherName => $composableBuilder(
    column: $table.rancherName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get herds => $composableBuilder(
    column: $table.herds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get animals => $composableBuilder(
    column: $table.animals,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rancherId => $composableBuilder(
    column: $table.rancherId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rancherName => $composableBuilder(
    column: $table.rancherName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get herds => $composableBuilder(
    column: $table.herds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get animals => $composableBuilder(
    column: $table.animals,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClientsTable> {
  $$ClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rancherId =>
      $composableBuilder(column: $table.rancherId, builder: (column) => column);

  GeneratedColumn<String> get rancherName => $composableBuilder(
    column: $table.rancherName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get herds =>
      $composableBuilder(column: $table.herds, builder: (column) => column);

  GeneratedColumn<int> get animals =>
      $composableBuilder(column: $table.animals, builder: (column) => column);
}

class $$ClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClientsTable,
          ClientRow,
          $$ClientsTableFilterComposer,
          $$ClientsTableOrderingComposer,
          $$ClientsTableAnnotationComposer,
          $$ClientsTableCreateCompanionBuilder,
          $$ClientsTableUpdateCompanionBuilder,
          (ClientRow, BaseReferences<_$AppDatabase, $ClientsTable, ClientRow>),
          ClientRow,
          PrefetchHooks Function()
        > {
  $$ClientsTableTableManager(_$AppDatabase db, $ClientsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rancherId = const Value.absent(),
                Value<String> rancherName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> herds = const Value.absent(),
                Value<int> animals = const Value.absent(),
              }) => ClientsCompanion(
                rancherId: rancherId,
                rancherName: rancherName,
                status: status,
                herds: herds,
                animals: animals,
              ),
          createCompanionCallback:
              ({
                Value<int> rancherId = const Value.absent(),
                Value<String> rancherName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> herds = const Value.absent(),
                Value<int> animals = const Value.absent(),
              }) => ClientsCompanion.insert(
                rancherId: rancherId,
                rancherName: rancherName,
                status: status,
                herds: herds,
                animals: animals,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClientsTable, ClientRow>(table),
                  BaseReferences<_$AppDatabase, $ClientsTable, ClientRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClientsTable,
      ClientRow,
      $$ClientsTableFilterComposer,
      $$ClientsTableOrderingComposer,
      $$ClientsTableAnnotationComposer,
      $$ClientsTableCreateCompanionBuilder,
      $$ClientsTableUpdateCompanionBuilder,
      (ClientRow, BaseReferences<_$AppDatabase, $ClientsTable, ClientRow>),
      ClientRow,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
  Value<String> serialNumber,
  Value<String> status,
  Value<int?> herdId,
  Value<int?> animalId,
  Value<String?> readingType,
  Value<double?> readingValue,
  Value<String?> readingUnit,
  Value<String?> readingAt,
  Value<int> readingCount,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
  Value<String> serialNumber,
  Value<String> status,
  Value<int?> herdId,
  Value<int?> animalId,
  Value<String?> readingType,
  Value<double?> readingValue,
  Value<String?> readingUnit,
  Value<String?> readingAt,
  Value<int> readingCount,
});

class $$DevicesTableFilterComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingType => $composableBuilder(
    column: $table.readingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readingValue => $composableBuilder(
    column: $table.readingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingUnit => $composableBuilder(
    column: $table.readingUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingAt => $composableBuilder(
    column: $table.readingAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readingCount => $composableBuilder(
    column: $table.readingCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DevicesTableOrderingComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get herdId => $composableBuilder(
    column: $table.herdId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingType => $composableBuilder(
    column: $table.readingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readingValue => $composableBuilder(
    column: $table.readingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingUnit => $composableBuilder(
    column: $table.readingUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingAt => $composableBuilder(
    column: $table.readingAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readingCount => $composableBuilder(
    column: $table.readingCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DevicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({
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

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get herdId =>
      $composableBuilder(column: $table.herdId, builder: (column) => column);

  GeneratedColumn<int> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => column);

  GeneratedColumn<String> get readingType => $composableBuilder(
    column: $table.readingType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readingValue => $composableBuilder(
    column: $table.readingValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readingUnit => $composableBuilder(
    column: $table.readingUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get readingAt =>
      $composableBuilder(column: $table.readingAt, builder: (column) => column);

  GeneratedColumn<int> get readingCount => $composableBuilder(
    column: $table.readingCount,
    builder: (column) => column,
  );
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          DeviceRow,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
          DeviceRow,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> serialNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> herdId = const Value.absent(),
                Value<int?> animalId = const Value.absent(),
                Value<String?> readingType = const Value.absent(),
                Value<double?> readingValue = const Value.absent(),
                Value<String?> readingUnit = const Value.absent(),
                Value<String?> readingAt = const Value.absent(),
                Value<int> readingCount = const Value.absent(),
              }) => DevicesCompanion(
                id: id,
                name: name,
                type: type,
                serialNumber: serialNumber,
                status: status,
                herdId: herdId,
                animalId: animalId,
                readingType: readingType,
                readingValue: readingValue,
                readingUnit: readingUnit,
                readingAt: readingAt,
                readingCount: readingCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> serialNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> herdId = const Value.absent(),
                Value<int?> animalId = const Value.absent(),
                Value<String?> readingType = const Value.absent(),
                Value<double?> readingValue = const Value.absent(),
                Value<String?> readingUnit = const Value.absent(),
                Value<String?> readingAt = const Value.absent(),
                Value<int> readingCount = const Value.absent(),
              }) => DevicesCompanion.insert(
                id: id,
                name: name,
                type: type,
                serialNumber: serialNumber,
                status: status,
                herdId: herdId,
                animalId: animalId,
                readingType: readingType,
                readingValue: readingValue,
                readingUnit: readingUnit,
                readingAt: readingAt,
                readingCount: readingCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DevicesTable, DeviceRow>(table),
                  BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      DeviceRow,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
      DeviceRow,
      PrefetchHooks Function()
    >;
typedef $$PendingOperationsTableCreateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> seq,
      required String kind,
      required int localId,
      required String payload,
      required int createdAt,
      Value<int> attempts,
      Value<bool> failed,
      Value<String?> lastError,
      Value<String> idempotencyKey,
    });
typedef $$PendingOperationsTableUpdateCompanionBuilder =
    PendingOperationsCompanion Function({
      Value<int> seq,
      Value<String> kind,
      Value<int> localId,
      Value<String> payload,
      Value<int> createdAt,
      Value<int> attempts,
      Value<bool> failed,
      Value<String?> lastError,
      Value<String> idempotencyKey,
    });

class $$PendingOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingOperationsTable> {
  $$PendingOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );
}

class $$PendingOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperationRow,
          $$PendingOperationsTableFilterComposer,
          $$PendingOperationsTableOrderingComposer,
          $$PendingOperationsTableAnnotationComposer,
          $$PendingOperationsTableCreateCompanionBuilder,
          $$PendingOperationsTableUpdateCompanionBuilder,
          (
            PendingOperationRow,
            BaseReferences<
              _$AppDatabase,
              $PendingOperationsTable,
              PendingOperationRow
            >,
          ),
          PendingOperationRow,
          PrefetchHooks Function()
        > {
  $$PendingOperationsTableTableManager(
    _$AppDatabase db,
    $PendingOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> localId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
              }) => PendingOperationsCompanion(
                seq: seq,
                kind: kind,
                localId: localId,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                failed: failed,
                lastError: lastError,
                idempotencyKey: idempotencyKey,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String kind,
                required int localId,
                required String payload,
                required int createdAt,
                Value<int> attempts = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
              }) => PendingOperationsCompanion.insert(
                seq: seq,
                kind: kind,
                localId: localId,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                failed: failed,
                lastError: lastError,
                idempotencyKey: idempotencyKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOperationsTable, PendingOperationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingOperationsTable,
                    PendingOperationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingOperationsTable,
      PendingOperationRow,
      $$PendingOperationsTableFilterComposer,
      $$PendingOperationsTableOrderingComposer,
      $$PendingOperationsTableAnnotationComposer,
      $$PendingOperationsTableCreateCompanionBuilder,
      $$PendingOperationsTableUpdateCompanionBuilder,
      (
        PendingOperationRow,
        BaseReferences<
          _$AppDatabase,
          $PendingOperationsTable,
          PendingOperationRow
        >,
      ),
      PendingOperationRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HerdsTableTableManager get herds =>
      $$HerdsTableTableManager(_db, _db.herds);
  $$CorralsTableTableManager get corrals =>
      $$CorralsTableTableManager(_db, _db.corrals);
  $$AnimalsTableTableManager get animals =>
      $$AnimalsTableTableManager(_db, _db.animals);
  $$HealthEventsTableTableManager get healthEvents =>
      $$HealthEventsTableTableManager(_db, _db.healthEvents);
  $$ActivitiesTableTableManager get activities =>
      $$ActivitiesTableTableManager(_db, _db.activities);
  $$FinancialRecordsTableTableManager get financialRecords =>
      $$FinancialRecordsTableTableManager(_db, _db.financialRecords);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db, _db.clients);
  $$DevicesTableTableManager get devices =>
      $$DevicesTableTableManager(_db, _db.devices);
  $$PendingOperationsTableTableManager get pendingOperations =>
      $$PendingOperationsTableTableManager(_db, _db.pendingOperations);
}
