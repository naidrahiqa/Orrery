import '../../../core/formatting/dates.dart';
import '../data/orrery_database.dart';
import 'ledger_math.dart';

/// Immutable view of every ledger table for one local profile.
class LedgerSnapshot {
  const LedgerSnapshot({
    required this.profile,
    required this.wallets,
    required this.agendas,
    required this.entries,
    required this.settlements,
    required this.savingsGoals,
    required this.debts,
    required this.habits,
    required this.habitLogs,
    required this.investments,
    required this.trades,
    required this.monthlyBudgets,
    required this.budgetAllocations,
    required this.bills,
    required this.billPayments,
    required this.wishlistItems,
    required this.focusSessions,
  });

  final Profile? profile;
  final List<Wallet> wallets;
  final List<Agenda> agendas;
  final List<Entry> entries;
  final List<Settlement> settlements;
  final List<SavingsGoal> savingsGoals;
  final List<Debt> debts;
  final List<Habit> habits;
  final List<HabitLog> habitLogs;
  final List<Investment> investments;
  final List<Trade> trades;
  final List<MonthlyBudget> monthlyBudgets;
  final List<BudgetAllocation> budgetAllocations;
  final List<Bill> bills;
  final List<BillPayment> billPayments;
  final List<WishlistItem> wishlistItems;
  final List<FocusSession> focusSessions;

  String get currency => profile?.currency ?? 'IDR';
  int get dailyLimitMinor => profile?.dailyLimitMinor ?? 0;
  int get totalBalanceMinor => totalBalanceMinorOf(wallets, entries);

  Wallet? walletById(String? id) {
    if (id == null) return null;
    for (final Wallet wallet in wallets) {
      if (wallet.id == id) return wallet;
    }
    return null;
  }

  int balanceOfWallet(String walletId) {
    final Wallet? wallet = walletById(walletId);
    if (wallet == null) return 0;
    return walletBalanceMinor(wallet, entries);
  }

  List<Agenda> agendasOn(String day) {
    final List<Agenda> result =
        agendas.where((Agenda a) => a.day == day).toList()
          ..sort((Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt));
    return result;
  }

  bool isAgendaRunning(Agenda agenda) => agenda.stage == stageRunning;

  int spentOn(DateTime day) => spentOnDayMinor(entries, dayKey(day));

  int get reservedMinor => reservedMinorOf(agendas);

  int availableForDay(DateTime day, {int? limitOverride}) {
    return availableMinor(
      dailyLimitMinor: limitOverride ?? dailyLimitMinor,
      spentMinor: spentOn(day),
      reservedMinor: reservedMinor,
    );
  }

  Settlement? settlementForAgenda(String agendaId) {
    for (final Settlement settlement in settlements) {
      if (settlement.agendaId == agendaId) return settlement;
    }
    return null;
  }

  bool isEntryLinked(String entryId) =>
      settlements.any((Settlement settlement) => settlement.entryId == entryId);

  Entry? entryById(String id) {
    for (final Entry entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  List<Entry> get activeEntries =>
      entries.where((Entry entry) => entry.voidedAt == null).toList();

  List<Entry> entriesInMonth(DateTime month) {
    final String prefix = monthKey(month);
    return entries.where((Entry entry) => entry.day.startsWith(prefix)).toList()
      ..sort((Entry a, Entry b) => b.occurredAt.compareTo(a.occurredAt));
  }

  List<Entry> recentEntries({int limit = 8}) {
    final List<Entry> active = activeEntries
      ..sort((Entry a, Entry b) => b.occurredAt.compareTo(a.occurredAt));
    return active.take(limit).toList();
  }

  List<Entry> linkCandidatesFor(Agenda agenda) => agendaLinkCandidates(
    agenda: agenda,
    entries: entries,
    settlements: settlements,
  );

  Set<String> habitDaysFor(String habitId) => <String>{
    for (final HabitLog log in habitLogs)
      if (log.habitId == habitId) log.day,
  };

  bool isHabitDone(String habitId, String day) =>
      habitLogs.any((HabitLog log) => log.habitId == habitId && log.day == day);
}

int totalBalanceMinorOf(Iterable<Wallet> wallets, Iterable<Entry> entries) =>
    totalBalanceMinor(wallets, entries);

int reservedMinorOf(Iterable<Agenda> agendas) => reservedMinor(agendas);
