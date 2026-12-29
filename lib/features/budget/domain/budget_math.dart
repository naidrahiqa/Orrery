import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';

/// Category order used by the monthly budget editor and breakdown.
const List<String> budgetCategoryKeys = <String>[
  'cat_bills',
  'cat_food',
  'cat_transport',
  'cat_home',
  'cat_shopping',
  'cat_health',
  'cat_fun',
  'cat_other',
];

const String billRepeatMonthly = 'monthly';

enum BudgetHealth { normal, warning, reached, over }

bool isMonthKey(String value) =>
    RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(value);

DateTime monthFromKey(String month) {
  final List<String> parts = month.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]));
}

MonthlyBudget? monthlyBudgetOf(Iterable<MonthlyBudget> budgets, String month) {
  for (final MonthlyBudget budget in budgets) {
    if (budget.month == month) return budget;
  }
  return null;
}

List<BudgetAllocation> allocationsForMonth(
  Iterable<BudgetAllocation> allocations,
  String month,
) {
  final List<BudgetAllocation> result = allocations
      .where((BudgetAllocation a) => a.month == month && a.limitMinor > 0)
      .toList();
  result.sort((BudgetAllocation a, BudgetAllocation b) {
    final int ai = budgetCategoryKeys.indexOf(a.category);
    final int bi = budgetCategoryKeys.indexOf(b.category);
    final int orderA = ai < 0 ? budgetCategoryKeys.length : ai;
    final int orderB = bi < 0 ? budgetCategoryKeys.length : bi;
    final int byOrder = orderA.compareTo(orderB);
    return byOrder != 0 ? byOrder : a.category.compareTo(b.category);
  });
  return result;
}

Map<String, int> allocationLimitsOf(Iterable<BudgetAllocation> allocations) =>
    <String, int>{
      for (final BudgetAllocation allocation in allocations)
        allocation.category: allocation.limitMinor,
    };

int allocationTotalMinor(Iterable<BudgetAllocation> allocations) {
  int total = 0;
  for (final BudgetAllocation allocation in allocations) {
    total = addMinor(total, allocation.limitMinor);
  }
  return total;
}

/// Actual non-voided expenses in [month], grouped by category. Only spending
/// counts toward a monthly budget; income and transfers are ignored.
Map<String, int> budgetSpentByCategory(Iterable<Entry> entries, String month) {
  final Map<String, int> totals = <String, int>{};
  for (final Entry entry in entries) {
    if (entry.voidedAt != null) continue;
    if (entry.kind != kindExpense || !entry.day.startsWith(month)) continue;
    totals[entry.category] = addMinor(
      totals[entry.category] ?? 0,
      entry.amountMinor,
    );
  }
  return totals;
}

int budgetTotalSpentMinor(Iterable<Entry> entries, String month) =>
    monthTotalsMinor(entries, monthFromKey(month)).expenseMinor;

int budgetAvailableMinor({
  required int totalLimitMinor,
  required int spentMinor,
}) => subtractMinor(totalLimitMinor, spentMinor);

double budgetUsageRatio({required int spentMinor, required int limitMinor}) {
  if (limitMinor <= 0 || spentMinor <= 0) return 0;
  if (spentMinor >= limitMinor) return 1;
  return spentMinor / limitMinor;
}

int budgetUsagePercent({required int spentMinor, required int limitMinor}) {
  if (limitMinor <= 0) return 0;
  final BigInt percent =
      (BigInt.from(spentMinor) * BigInt.from(100)) ~/ BigInt.from(limitMinor);
  return percent.toInt();
}

BudgetHealth budgetHealth({required int spentMinor, required int limitMinor}) {
  if (limitMinor <= 0) return BudgetHealth.normal;
  if (spentMinor > limitMinor) return BudgetHealth.over;
  if (spentMinor == limitMinor) return BudgetHealth.reached;
  if (spentMinor * 100 >= limitMinor * 80) return BudgetHealth.warning;
  return BudgetHealth.normal;
}

/// Due date for a bill in a calendar month. Days beyond the end of a short
/// month clamp to its last day (for example day 31 in February).
DateTime billDueDate(Bill bill, DateTime month) {
  final int lastDay = DateTime(month.year, month.month + 1, 0).day;
  final int day = bill.dueDay < 1
      ? 1
      : (bill.dueDay > lastDay ? lastDay : bill.dueDay);
  return DateTime(month.year, month.month, day);
}

BillPayment? billPaymentFor(
  String billId,
  String month,
  Iterable<BillPayment> payments,
) {
  for (final BillPayment payment in payments) {
    if (payment.billId == billId && payment.month == month) return payment;
  }
  return null;
}

bool isBillPaid(String billId, String month, Iterable<BillPayment> payments) =>
    billPaymentFor(billId, month, payments) != null;

List<Bill> activeBills(Iterable<Bill> bills) {
  final List<Bill> result = bills.where((Bill bill) => !bill.archived).toList();
  result.sort((Bill a, Bill b) {
    final int byDay = a.dueDay.compareTo(b.dueDay);
    return byDay != 0 ? byDay : a.createdAt.compareTo(b.createdAt);
  });
  return result;
}

List<Bill> billsForMonth({
  required Iterable<Bill> bills,
  required DateTime month,
  required Iterable<BillPayment> payments,
  bool paid = false,
}) {
  final String key = monthKey(month);
  return activeBills(bills)
      .where((Bill bill) => isBillPaid(bill.id, key, payments) == paid)
      .toList();
}

int billPaidTotalMinor({
  required Iterable<Bill> bills,
  required String month,
  required Iterable<BillPayment> payments,
}) {
  int total = 0;
  for (final Bill bill in bills) {
    if (bill.archived) continue;
    final BillPayment? payment = billPaymentFor(bill.id, month, payments);
    if (payment == null) continue;
    total = addMinor(total, payment.amountMinor);
  }
  return total;
}

int billUnpaidTotalMinor({
  required Iterable<Bill> bills,
  required String month,
  required Iterable<BillPayment> payments,
}) {
  int total = 0;
  for (final Bill bill in bills) {
    if (bill.archived) continue;
    if (isBillPaid(bill.id, month, payments)) continue;
    total = addMinor(total, bill.amountMinor);
  }
  return total;
}

int billDueThisMonthMinor({
  required Iterable<Bill> bills,
  required String month,
  required Iterable<BillPayment> payments,
}) {
  int total = 0;
  for (final Bill bill in bills) {
    if (bill.archived) continue;
    total = addMinor(total, bill.amountMinor);
  }
  return total;
}

/// Remaining bills budget for a month. Uses the `cat_bills` allocation when
/// present; otherwise falls back to the total of all active bills.
int billBudgetLimitMinor({
  required Iterable<BudgetAllocation> allocations,
  required String month,
  required Iterable<Bill> bills,
  required Iterable<BillPayment> payments,
}) {
  for (final BudgetAllocation allocation in allocations) {
    if (allocation.month == month && allocation.category == 'cat_bills') {
      return allocation.limitMinor;
    }
  }
  return billDueThisMonthMinor(bills: bills, month: month, payments: payments);
}

class WishlistProjection {
  const WishlistProjection({
    required this.availableBeforeMinor,
    required this.availableAfterMinor,
    required this.daysLeft,
    required this.perDayAfterMinor,
  });

  final int availableBeforeMinor;
  final int availableAfterMinor;
  final int daysLeft;
  final int perDayAfterMinor;
}

WishlistProjection wishlistProjection({
  required int availableBeforeMinor,
  required int priceMinor,
  required DateTime today,
}) {
  final int availableAfter = subtractMinor(availableBeforeMinor, priceMinor);
  final int lastDay = DateTime(today.year, today.month + 1, 0).day;
  final int rawDays = lastDay - today.day;
  final int daysLeft = rawDays < 1 ? 1 : rawDays;
  return WishlistProjection(
    availableBeforeMinor: availableBeforeMinor,
    availableAfterMinor: availableAfter,
    daysLeft: daysLeft,
    perDayAfterMinor: availableAfter ~/ daysLeft,
  );
}

int? wholeDigitsToMinor(String raw) {
  final String clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (clean.isEmpty) return null;
  final int? minor = Money.wholeDigitsToMinor(clean);
  if (minor == null || minor <= 0) return null;
  return minor;
}
