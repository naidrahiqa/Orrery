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

class SavingsGoals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get targetMinor => integer()();
  IntColumn get savedMinor => integer().withDefault(const Constant(0))();
  TextColumn get colorKey => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Debts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get direction => text()();
  IntColumn get totalMinor => integer()();
  IntColumn get paidMinor => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get colorKey => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class HabitLogs extends Table {
  TextColumn get id => text()();
  TextColumn get habitId => text()();
  TextColumn get day => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Investments extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  IntColumn get costMinor => integer()();
  IntColumn get valueMinor => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Trades extends Table {
  TextColumn get id => text()();
  TextColumn get symbol => text()();
  TextColumn get direction => text()();
  IntColumn get quantity => integer()();
  IntColumn get entryPriceMinor => integer()();
  IntColumn get exitPriceMinor => integer().nullable()();
  IntColumn get feeMinor => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class MonthlyBudgets extends Table {
  TextColumn get month => text()();
  IntColumn get totalLimitMinor => integer()();
  BoolColumn get warnAt80 => boolean().withDefault(const Constant(true))();
  BoolColumn get warnAtLimit => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{month};
}

class BudgetAllocations extends Table {
  TextColumn get id => text()();
  TextColumn get month => text()();
  TextColumn get category => text()();
  IntColumn get limitMinor => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class Bills extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get amountMinor => integer()();
  IntColumn get dueDay => integer()();
  TextColumn get repeatRule => text().withDefault(const Constant('monthly'))();
  TextColumn get walletId => text().nullable()();
  IntColumn get reminderDays => integer().withDefault(const Constant(2))();
  TextColumn get iconKey => text().withDefault(const Constant('receipt'))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class BillPayments extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text()();
  TextColumn get month => text()();
  TextColumn get entryId => text().nullable()();
  IntColumn get amountMinor => integer()();
  DateTimeColumn get paidAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class WishlistItems extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get priceMinor => integer()();
  TextColumn get iconKey => text().withDefault(const Constant('shopping'))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get plannedMinutes => integer()();
  IntColumn get focusedSeconds => integer()();
  TextColumn get status => text()();
  TextColumn get iconKey => text().withDefault(const Constant('timer'))();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

@DriftDatabase(
  tables: <Type>[
    Profiles,
    Wallets,
    Agendas,
    Entries,
    Settlements,
    SavingsGoals,
    Debts,
    Habits,
    HabitLogs,
    Investments,
    Trades,
    MonthlyBudgets,
    BudgetAllocations,
    Bills,
    BillPayments,
    WishlistItems,
    FocusSessions,
  ],
)
class OrreryDatabase extends _$OrreryDatabase {
  OrreryDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(savingsGoals);
        await m.createTable(debts);
        await m.createTable(habits);
        await m.createTable(habitLogs);
        await m.createTable(investments);
        await m.createTable(trades);
      }
      if (from < 3) {
        await m.createTable(monthlyBudgets);
        await m.createTable(budgetAllocations);
        await m.createTable(bills);
        await m.createTable(billPayments);
        await m.createTable(wishlistItems);
        await m.createTable(focusSessions);
      }
    },
  );
}
