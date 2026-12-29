import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../data/orrery_database.dart';
import 'ledger_exceptions.dart';

const String stagePlanned = 'planned';
const String stageRunning = 'running';
const String stageDone = 'done';
const String stageCancelled = 'cancelled';

const String kindExpense = 'expense';
const String kindIncome = 'income';
const String kindTransferOut = 'transfer_out';
const String kindTransferIn = 'transfer_in';
const String transferCategory = 'cat_transfer';
const String transferSourcePrefix = 'transfer:';

/// Transfer legs are paired through `Entries.source` (`transfer:<groupId>`),
/// so both legs stay linked without a schema migration.
bool isTransferSource(String source) => source.startsWith(transferSourcePrefix);

bool isTransferKind(String kind) =>
    kind == kindTransferOut || kind == kindTransferIn;

enum AgendaPaymentMode { newPayment, existing, none }

const List<String> walletTypes = <String>['bank', 'ewallet', 'cash'];
const List<String> walletColorKeys = <String>[
  'ocean',
  'violet',
  'forest',
  'sunset',
];

const List<String> expenseCategoryKeys = <String>[
  'cat_food',
  'cat_transport',
  'cat_shopping',
  'cat_bills',
  'cat_home',
  'cat_health',
  'cat_fun',
  'cat_other',
];

const List<String> incomeCategoryKeys = <String>[
  'cat_salary',
  'cat_bonus',
  'cat_gift',
  'cat_investment',
  'cat_other',
];

/// Bounds-checked addition. Dart integers are 64-bit on the VM, so Orrery
/// keeps authoritative values inside a documented safe range and rejects
/// anything that could overflow or lose precision.
int addMinor(int a, int b) {
  if (!Money.isValidMinor(a) || !Money.isValidMinor(b)) {
    throw const InvalidLedgerInputException('amount out of range');
  }
  final int result = a + b;
  if (!Money.isValidMinor(result)) {
    throw const InvalidLedgerInputException('amount overflow');
  }
  return result;
}

int subtractMinor(int a, int b) {
  if (!Money.isValidMinor(a) || !Money.isValidMinor(b)) {
    throw const InvalidLedgerInputException('amount out of range');
  }
  final int result = a - b;
  if (!Money.isValidMinor(result)) {
    throw const InvalidLedgerInputException('amount overflow');
  }
  return result;
}

int multiplyMinor(int amountMinor, int factor) {
  if (!Money.isValidMinor(amountMinor) || factor < 0) {
    throw const InvalidLedgerInputException('invalid multiplier');
  }
  final BigInt result = BigInt.from(amountMinor) * BigInt.from(factor);
  if (result.abs() > BigInt.from(Money.maxMinorUnits)) {
    throw const InvalidLedgerInputException('amount overflow');
  }
  return result.toInt();
}

int walletBalanceMinor(Wallet wallet, Iterable<Entry> entries) {
  int balance = wallet.openingMinor;
  for (final Entry entry in entries) {
    if (entry.walletId != wallet.id || entry.voidedAt != null) continue;
    if (entry.kind == kindIncome || entry.kind == kindTransferIn) {
      balance = addMinor(balance, entry.amountMinor);
    } else if (entry.kind == kindExpense || entry.kind == kindTransferOut) {
      balance = subtractMinor(balance, entry.amountMinor);
    }
  }
  return balance;
}

int totalBalanceMinor(Iterable<Wallet> wallets, Iterable<Entry> entries) {
  int total = 0;
  for (final Wallet wallet in wallets) {
    if (wallet.archived) continue;
    total = addMinor(total, walletBalanceMinor(wallet, entries));
  }
  return total;
}

int spentOnDayMinor(Iterable<Entry> entries, String day) {
  int spent = 0;
  for (final Entry entry in entries) {
    if (entry.voidedAt != null) continue;
    if (entry.kind != kindExpense || entry.day != day) continue;
    spent = addMinor(spent, entry.amountMinor);
  }
  return spent;
}

int reservedMinor(Iterable<Agenda> agendas) {
  int reserved = 0;
  for (final Agenda agenda in agendas) {
    if (agenda.stage != stageRunning) continue;
    reserved = addMinor(reserved, agenda.estimateMinor);
  }
  return reserved;
}

/// Smart daily budget:
/// available = daily limit − actual spending today − active reservations.
int availableMinor({
  required int dailyLimitMinor,
  required int spentMinor,
  required int reservedMinor,
}) {
  return subtractMinor(
    subtractMinor(dailyLimitMinor, spentMinor),
    reservedMinor,
  );
}

/// Pure budget transition used when completing an agenda, mirroring the native
/// `Budget.afterPayment` rule. `actual` is added to spending only when it was
/// not already recorded as an existing expense.
({int spentMinor, int reservedMinor}) budgetAfterAgendaPayment({
  required int spentMinor,
  required int reservedMinor,
  required int estimateMinor,
  required int actualMinor,
  bool alreadyRecorded = false,
}) {
  if (estimateMinor < 0 || estimateMinor > reservedMinor || actualMinor < 0) {
    throw const InvalidLedgerInputException('invalid agenda payment');
  }
  final int nextReserved = subtractMinor(reservedMinor, estimateMinor);
  final int nextSpent = alreadyRecorded
      ? spentMinor
      : addMinor(spentMinor, actualMinor);
  return (spentMinor: nextSpent, reservedMinor: nextReserved);
}

/// Today’s non-voided expenses from the agenda’s wallet that are not already
/// linked to another settlement.
List<Entry> agendaLinkCandidates({
  required Agenda agenda,
  required Iterable<Entry> entries,
  required Iterable<Settlement> settlements,
}) {
  final Set<String> linked = <String>{
    for (final Settlement s in settlements)
      if (s.entryId != null) s.entryId!,
  };
  final List<Entry> result = entries
      .where(
        (Entry e) =>
            e.voidedAt == null &&
            e.kind == kindExpense &&
            e.walletId == agenda.walletId &&
            e.day == agenda.day &&
            !linked.contains(e.id),
      )
      .toList();
  result.sort((Entry a, Entry b) => b.occurredAt.compareTo(a.occurredAt));
  return result;
}

/// `0..1` progress ratio for display only. All authoritative arithmetic stays
/// in integer minor units.
double usageRatio({required int usedMinor, required int limitMinor}) {
  if (limitMinor <= 0 || usedMinor <= 0) return 0;
  if (usedMinor >= limitMinor) return 1;
  return usedMinor / limitMinor;
}

class CashFlowBucket {
  const CashFlowBucket({
    required this.index,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  final int index;
  final int incomeMinor;
  final int expenseMinor;
}

/// Four cash-flow buckets for a month: 1–7, 8–14, 15–21, 22–end.
List<CashFlowBucket> cashFlowBuckets(Iterable<Entry> entries, DateTime month) {
  final String prefix = monthKey(month);
  final int lastDay = DateTime(month.year, month.month + 1, 0).day;
  final List<int> income = List<int>.filled(4, 0);
  final List<int> expense = List<int>.filled(4, 0);
  for (final Entry entry in entries) {
    if (entry.voidedAt != null) continue;
    if (!entry.day.startsWith(prefix)) continue;
    final int day = int.tryParse(entry.day.substring(8, 10)) ?? 0;
    if (day < 1) continue;
    final int index;
    if (day <= 7) {
      index = 0;
    } else if (day <= 14) {
      index = 1;
    } else if (day <= 21) {
      index = 2;
    } else if (day <= lastDay) {
      index = 3;
    } else {
      continue;
    }
    if (entry.kind == kindIncome) {
      income[index] = addMinor(income[index], entry.amountMinor);
    } else if (entry.kind == kindExpense) {
      expense[index] = addMinor(expense[index], entry.amountMinor);
    }
  }
  return <CashFlowBucket>[
    for (int i = 0; i < 4; i++)
      CashFlowBucket(
        index: i,
        incomeMinor: income[i],
        expenseMinor: expense[i],
      ),
  ];
}

({int incomeMinor, int expenseMinor}) monthTotalsMinor(
  Iterable<Entry> entries,
  DateTime month,
) {
  final String prefix = monthKey(month);
  int income = 0;
  int expense = 0;
  for (final Entry entry in entries) {
    if (entry.voidedAt != null || !entry.day.startsWith(prefix)) continue;
    if (entry.kind == kindIncome) {
      income = addMinor(income, entry.amountMinor);
    } else if (entry.kind == kindExpense) {
      expense = addMinor(expense, entry.amountMinor);
    }
  }
  return (incomeMinor: income, expenseMinor: expense);
}

/// Category totals for non-voided expenses in a month, sorted descending by
/// amount. Ties are ordered by category key so charts are deterministic.
Map<String, int> categoryTotalsMinor(Iterable<Entry> entries, DateTime month) {
  final String prefix = monthKey(month);
  final Map<String, int> totals = <String, int>{};
  for (final Entry entry in entries) {
    if (entry.voidedAt != null) continue;
    if (entry.kind != kindExpense || !entry.day.startsWith(prefix)) continue;
    totals[entry.category] = addMinor(
      totals[entry.category] ?? 0,
      entry.amountMinor,
    );
  }
  final List<MapEntry<String, int>> sorted = totals.entries.toList()
    ..sort((MapEntry<String, int> a, MapEntry<String, int> b) {
      final int byAmount = b.value.compareTo(a.value);
      return byAmount != 0 ? byAmount : a.key.compareTo(b.key);
    });
  return <String, int>{
    for (final MapEntry<String, int> e in sorted) e.key: e.value,
  };
}

/// Per-day expense totals for [month], indexed by day − 1. Voided entries
/// and transfers are ignored so the chart matches monthly spending totals.
List<int> dailyExpenseTotalsMinor(Iterable<Entry> entries, DateTime month) {
  final int days = DateTime(month.year, month.month + 1, 0).day;
  final List<int> totals = List<int>.filled(days, 0);
  final String prefix = monthKey(month);
  for (final Entry entry in entries) {
    if (entry.voidedAt != null) continue;
    if (entry.kind != kindExpense || !entry.day.startsWith(prefix)) continue;
    final int day = int.tryParse(entry.day.substring(8, 10)) ?? 0;
    if (day < 1 || day > days) continue;
    totals[day - 1] = addMinor(totals[day - 1], entry.amountMinor);
  }
  return totals;
}

/// Number of non-cancelled agendas that still need attention today.
int remainingAgendaCount(Iterable<Agenda> agendas, String day) => agendas
    .where(
      (Agenda a) =>
          a.day == day && (a.stage == stagePlanned || a.stage == stageRunning),
    )
    .length;

int doneAgendaCount(Iterable<Agenda> agendas, String day) =>
    agendas.where((Agenda a) => a.day == day && a.stage == stageDone).length;
