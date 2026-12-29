import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_exceptions.dart';
import '../../ledger/domain/ledger_math.dart';

const String debtOwedByMe = 'owed_by_me';
const String debtOwedToMe = 'owed_to_me';
const List<String> debtDirections = <String>[debtOwedByMe, debtOwedToMe];

const String investmentTypeStock = 'stock';
const String investmentTypeFund = 'fund';
const String investmentTypeBond = 'bond';
const String investmentTypeGold = 'gold';
const String investmentTypeCrypto = 'crypto';
const String investmentTypeOther = 'other';
const List<String> investmentTypes = <String>[
  investmentTypeStock,
  investmentTypeFund,
  investmentTypeBond,
  investmentTypeGold,
  investmentTypeCrypto,
  investmentTypeOther,
];

const String tradeDirectionLong = 'long';
const String tradeDirectionShort = 'short';
const List<String> tradeDirections = <String>[
  tradeDirectionLong,
  tradeDirectionShort,
];

/// `0..1` bar ratio for a savings goal. Values above the target clamp at 1.
double savingsRatio({required int savedMinor, required int targetMinor}) {
  if (targetMinor <= 0 || savedMinor <= 0) return 0;
  if (savedMinor >= targetMinor) return 1;
  return savedMinor / targetMinor;
}

/// Whole percent progress for a savings goal; can exceed 100 when overfunded.
int savingsPercent({required int savedMinor, required int targetMinor}) {
  if (targetMinor <= 0) return 0;
  final BigInt percent =
      (BigInt.from(savedMinor) * BigInt.from(100)) ~/ BigInt.from(targetMinor);
  return percent.toInt();
}

int totalSavingsSaved(Iterable<SavingsGoal> goals) {
  int total = 0;
  for (final SavingsGoal goal in goals) {
    total = addMinor(total, goal.savedMinor);
  }
  return total;
}

int totalSavingsTarget(Iterable<SavingsGoal> goals) {
  int total = 0;
  for (final SavingsGoal goal in goals) {
    total = addMinor(total, goal.targetMinor);
  }
  return total;
}

int debtRemainingMinor(Debt debt) =>
    subtractMinor(debt.totalMinor, debt.paidMinor);

int debtRemainingByDirection(Iterable<Debt> debts, String direction) {
  int total = 0;
  for (final Debt debt in debts) {
    if (debt.direction != direction) continue;
    total = addMinor(total, debtRemainingMinor(debt));
  }
  return total;
}

double debtRatio({required int paidMinor, required int totalMinor}) {
  if (totalMinor <= 0 || paidMinor <= 0) return 0;
  if (paidMinor >= totalMinor) return 1;
  return paidMinor / totalMinor;
}

/// Current consecutive-day streak ending today (or yesterday when today has
/// not been checked in yet).
int habitStreakForDays(Set<String> days, DateTime today) {
  DateTime cursor = dateOnly(today);
  if (!days.contains(dayKey(cursor))) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    if (!days.contains(dayKey(cursor))) return 0;
  }
  int streak = 0;
  while (days.contains(dayKey(cursor))) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}

/// Seven calendar days ending today, oldest first.
List<DateTime> habitWeekDays(DateTime today) {
  final DateTime base = dateOnly(today);
  return <DateTime>[
    for (int offset = 6; offset >= 0; offset--)
      DateTime(base.year, base.month, base.day - offset),
  ];
}

int investmentGainMinor(int costMinor, int valueMinor) =>
    subtractMinor(valueMinor, costMinor);

int totalInvestedMinor(Iterable<Investment> items) {
  int total = 0;
  for (final Investment item in items) {
    total = addMinor(total, item.costMinor);
  }
  return total;
}

int totalPortfolioValueMinor(Iterable<Investment> items) {
  int total = 0;
  for (final Investment item in items) {
    total = addMinor(total, item.valueMinor);
  }
  return total;
}

double investmentReturnRatio({
  required int costMinor,
  required int valueMinor,
}) {
  if (costMinor <= 0) return 0;
  return (valueMinor - costMinor) / costMinor;
}

Map<String, int> investmentValuesByType(Iterable<Investment> items) {
  final Map<String, int> totals = <String, int>{};
  for (final Investment item in items) {
    totals[item.type] = addMinor(totals[item.type] ?? 0, item.valueMinor);
  }
  return totals;
}

/// Realized profit/loss in integer minor units:
/// `(exit − entry) × quantity − fees` for long trades, inverted for shorts.
int tradePnlMinor({
  required String direction,
  required int quantity,
  required int entryPriceMinor,
  required int exitPriceMinor,
  required int feeMinor,
}) {
  if (direction != tradeDirectionLong && direction != tradeDirectionShort) {
    throw const InvalidLedgerInputException('invalid trade direction');
  }
  if (quantity <= 0 || quantity > 1000000000) {
    throw const InvalidLedgerInputException('invalid trade quantity');
  }
  if (entryPriceMinor <= 0 ||
      exitPriceMinor <= 0 ||
      feeMinor < 0 ||
      !Money.isValidMinor(entryPriceMinor) ||
      !Money.isValidMinor(exitPriceMinor) ||
      !Money.isValidMinor(feeMinor)) {
    throw const InvalidLedgerInputException('invalid trade price');
  }
  final BigInt difference = direction == tradeDirectionLong
      ? BigInt.from(exitPriceMinor) - BigInt.from(entryPriceMinor)
      : BigInt.from(entryPriceMinor) - BigInt.from(exitPriceMinor);
  final BigInt gross = difference * BigInt.from(quantity);
  final BigInt net = gross - BigInt.from(feeMinor);
  if (net.abs() > BigInt.from(Money.maxMinorUnits)) {
    throw const InvalidLedgerInputException('trade pnl overflow');
  }
  return net.toInt();
}

int? tradePnlOf(Trade trade) {
  final int? exit = trade.exitPriceMinor;
  if (exit == null) return null;
  return tradePnlMinor(
    direction: trade.direction,
    quantity: trade.quantity,
    entryPriceMinor: trade.entryPriceMinor,
    exitPriceMinor: exit,
    feeMinor: trade.feeMinor,
  );
}

int realizedTradePnlMinor(Iterable<Trade> trades) {
  int total = 0;
  for (final Trade trade in trades) {
    final int? pnl = tradePnlOf(trade);
    if (pnl == null) continue;
    total = addMinor(total, pnl);
  }
  return total;
}

({int wins, int losses, int closed, int open}) tradeStats(
  Iterable<Trade> trades,
) {
  int wins = 0;
  int losses = 0;
  int closed = 0;
  int open = 0;
  for (final Trade trade in trades) {
    final int? pnl = tradePnlOf(trade);
    if (pnl == null) {
      open++;
      continue;
    }
    closed++;
    if (pnl > 0) {
      wins++;
    } else if (pnl < 0) {
      losses++;
    }
  }
  return (wins: wins, losses: losses, closed: closed, open: open);
}
