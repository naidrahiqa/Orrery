import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

enum OriIntent { budget, spending, agenda, general }

/// Deterministic, on-device responses for Ori. Cloud AI (TokenRouter via a
/// secure backend) is a later phase; nothing here performs network I/O.
abstract final class LocalOriResponder {
  static OriIntent classify(String input) {
    final String text = input.trim().toLowerCase();
    if (text.isEmpty) return OriIntent.general;
    bool has(List<String> words) => words.any(text.contains);
    if (has(<String>[
      'anggaran',
      'budget',
      'sisa',
      'tersisa',
      'available',
      'left today',
    ])) {
      return OriIntent.budget;
    }
    if (has(<String>[
      'ke mana',
      'kemana',
      'pengeluaran',
      'spending',
      'spent',
      'where did',
      'keluar',
      'boros',
    ])) {
      return OriIntent.spending;
    }
    if (has(<String>[
      'agenda',
      'jadwal',
      'berikutnya',
      'selanjutnya',
      'next',
      'schedule',
    ])) {
      return OriIntent.agenda;
    }
    return OriIntent.general;
  }

  static String reply({
    required OriIntent intent,
    required LedgerSnapshot snapshot,
    required DateTime now,
    required String languageCode,
    required AppLocalizations l10n,
    required bool privacy,
  }) {
    String money(int minor) =>
        privacy ? l10n.amountMasked : Money.format(minor, languageCode);
    final String today = dayKey(now);

    switch (intent) {
      case OriIntent.budget:
        if (snapshot.dailyLimitMinor <= 0) {
          return l10n.oriReplyBudgetUnset;
        }
        return l10n.oriReplyBudget(
          money(snapshot.availableForDay(now)),
          money(snapshot.spentOn(now)),
          money(snapshot.reservedMinor),
        );
      case OriIntent.spending:
        final ({int incomeMinor, int expenseMinor}) totals = monthTotalsMinor(
          snapshot.entries,
          now,
        );
        if (totals.expenseMinor <= 0) return l10n.oriReplySpendingEmpty;
        final Map<String, int> byCategory = categoryTotalsMinor(
          snapshot.entries,
          now,
        );
        final MapEntry<String, int> top = byCategory.entries.first;
        return l10n.oriReplySpending(
          money(totals.expenseMinor),
          localizedCategory(l10n, top.key),
          money(top.value),
        );
      case OriIntent.agenda:
        final List<Agenda> todayAgendas = snapshot.agendasOn(today);
        final List<Agenda> upcoming = todayAgendas
            .where(
              (Agenda a) => a.stage == stagePlanned || a.stage == stageRunning,
            )
            .toList();
        if (upcoming.isEmpty) return l10n.oriReplyAgendaNone;
        final Agenda next = upcoming.first;
        return l10n.oriReplyAgenda(
          formatTime(next.startsAt, languageCode),
          localizedSeedText(l10n, next.title),
        );
      case OriIntent.general:
        final List<Agenda> todayAgendas = snapshot.agendasOn(today);
        final int total = todayAgendas
            .where((Agenda a) => a.stage != stageCancelled)
            .length;
        final int done = doneAgendaCount(snapshot.agendas, today);
        final int available = snapshot.dailyLimitMinor <= 0
            ? 0
            : snapshot.availableForDay(now);
        return l10n.oriReplyFallback(money(available), done, total);
    }
  }
}
