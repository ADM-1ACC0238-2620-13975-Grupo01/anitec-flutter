// Feature context: local cache schema (TS-006). It mirrors the Room schema of the Android app.

import 'package:drift/drift.dart';

/// Cached farms. Only the farms the signed-in user may see are stored.
@DataClassName('HerdRow')
class Herds extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get owner => text().withDefault(const Constant(''))();
  IntColumn get ownerId => integer()();
  IntColumn get veterinarianId => integer().nullable()();
  TextColumn get mainType => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CorralRow')
class Corrals extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get herdId => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cached animals. A negative id is an animal created offline that the server does not know yet.
@DataClassName('AnimalRow')
class Animals extends Table {
  IntColumn get id => integer()();
  TextColumn get tag => text().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get species => text().withDefault(const Constant(''))();
  TextColumn get breed => text().withDefault(const Constant(''))();
  TextColumn get gender => text().withDefault(const Constant(''))();
  TextColumn get birthDate => text().nullable()();
  RealColumn get weight => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant(''))();
  IntColumn get herdId => integer()();
  IntColumn get corralId => integer().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get ageRange => text().nullable()();
  TextColumn get imageUrl => text().nullable()();

  /// Version of the record on the server, sent back as `If-Match` when it is edited.
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HealthEventRow')
class HealthEvents extends Table {
  IntColumn get id => integer()();
  IntColumn get animalId => integer()();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get date => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get veterinarian => text().withDefault(const Constant(''))();
  TextColumn get diagnosis => text().withDefault(const Constant(''))();
  TextColumn get treatment => text().withDefault(const Constant(''))();
  TextColumn get prescription => text().withDefault(const Constant(''))();
  TextColumn get followUp => text().withDefault(const Constant(''))();
  TextColumn get nextDueDate => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ActivityRow')
class Activities extends Table {
  IntColumn get id => integer()();
  IntColumn get ownerId => integer().nullable()();
  IntColumn get veterinarianId => integer().nullable()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get date => text().withDefault(const Constant(''))();
  TextColumn get priority => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant(''))();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FinancialRecordRow')
class FinancialRecords extends Table {
  IntColumn get id => integer()();
  IntColumn get ownerId => integer()();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get category => text().withDefault(const Constant(''))();
  RealColumn get amount => real().withDefault(const Constant(0))();
  TextColumn get date => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Clients of a veterinarian, with the state of each access request.
@DataClassName('ClientRow')
class Clients extends Table {
  IntColumn get rancherId => integer()();
  TextColumn get rancherName => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant(''))();
  IntColumn get herds => integer().withDefault(const Constant(0))();
  IntColumn get animals => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {rancherId};
}

/// IoT devices with their latest reading.
@DataClassName('DeviceRow')
class Devices extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get serialNumber => text().withDefault(const Constant(''))();
  TextColumn get status => text().withDefault(const Constant(''))();
  IntColumn get herdId => integer().nullable()();
  IntColumn get animalId => integer().nullable()();
  TextColumn get readingType => text().nullable()();
  RealColumn get readingValue => real().nullable()();
  TextColumn get readingUnit => text().nullable()();
  TextColumn get readingAt => text().nullable()();
  IntColumn get readingCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One change made offline that waits to be sent, in the order it was made.
@DataClassName('PendingOperationRow')
class PendingOperations extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get kind => text()();

  /// Negative id of the cached record this change created.
  IntColumn get localId => integer()();

  /// JSON of the request body.
  TextColumn get payload => text()();
  IntColumn get createdAt => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  BoolColumn get failed => boolean().withDefault(const Constant(false))();
  TextColumn get lastError => text().nullable()();

  /// Sent as `Idempotency-Key` on every try of this change.
  TextColumn get idempotencyKey => text().withDefault(const Constant(''))();
}
