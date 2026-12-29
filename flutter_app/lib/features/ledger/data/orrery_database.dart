import 'package:drift/drift.dart';

part 'orrery_database.g.dart';

/// One local profile per database. Demo and local profiles live in separate
/// database files, mirroring the native app’s separation.
class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get dailyLimitMinor => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('IDR'))();
  TextColumn get dataMode => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Wallets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get openingMinor => integer()();
  TextColumn get type => text()();
  TextColumn get colorKey => text()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Agendas extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get day => text()();
  DateTimeColumn get startsAt => dateTime()();
  IntColumn get estimateMinor => integer().withDefault(const Constant(0))();
  TextColumn get walletId => text().nullable()();
  TextColumn get stage => text().withDefault(const Constant('planned'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Entries extends Table {
  TextColumn get id => text()();
  TextColumn get walletId => text()();
  TextColumn get title => text()();
  TextColumn get category => text()();
  IntColumn get amountMinor => integer()();
  TextColumn get kind => text()();
  TextColumn get day => text()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  DateTimeColumn get voidedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Settlements extends Table {
  TextColumn get agendaId => text()();
  TextColumn get entryId => text().nullable()();
  DateTimeColumn get completedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{agendaId};
}

@DriftDatabase(tables: <Type>[Profiles, Wallets, Agendas, Entries, Settlements])
class OrreryDatabase extends _$OrreryDatabase {
  OrreryDatabase(super.executor);

  @override
  int get schemaVersion => 1;
}
