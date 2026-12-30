import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

/// Minimal, privacy-aware ledger summary sent to a user-configured cloud AI.
/// Amounts are masked whenever privacy mode is active.
String buildOriSystemPrompt({
  required LedgerSnapshot snapshot,
  required DateTime now,
  required String languageCode,
  required AppLocalizations l10n,
  required bool privacy,
}) {
  String money(int minor) =>
      privacy ? l10n.amountMasked : Money.format(minor, languageCode);
  final String today = dayKey(now);
  final ({int incomeMinor, int expenseMinor}) totals = monthTotalsMinor(
    snapshot.entries,
    now,
  );
  final StringBuffer buffer = StringBuffer()
    ..writeln(
      'You are Ori, a concise personal finance and agenda assistant inside '
      'Orrery. Reply in ${languageCode == 'id' ? 'Bahasa Indonesia' : 'English'}. '
      'Use only the summary below for facts; if data is missing, say so. '
      'Keep replies short and practical, no markdown tables.',
    )
    ..writeln(
      'Date: ${dayKey(now)}. Currency: ${snapshot.currency}. '
      'Privacy mode: ${privacy ? 'ON — never reveal exact amounts; use ${l10n.amountMasked}' : 'off'}.',
    );
  final String name = snapshot.profile?.name.trim() ?? '';
  if (name.isNotEmpty) buffer.writeln('User name: $name.');
  buffer
    ..writeln(
      'Daily budget: ${money(snapshot.dailyLimitMinor)}; '
      'available today: ${money(snapshot.dailyLimitMinor <= 0 ? 0 : snapshot.availableForDay(now))}; '
      'spent today: ${money(snapshot.spentOn(now))}; '
      'reserved for agendas: ${money(snapshot.reservedMinor)}.',
    )
    ..writeln('Total wallet balance: ${money(snapshot.totalBalanceMinor)}.')
    ..writeln(
      'This month income: ${money(totals.incomeMinor)}; '
      'spending: ${money(totals.expenseMinor)}.',
    );
  final Map<String, int> byCategory = categoryTotalsMinor(
    snapshot.entries,
    now,
  );
  if (byCategory.isNotEmpty) {
    final List<MapEntry<String, int>> top = byCategory.entries.toList()
      ..sort(
        (MapEntry<String, int> a, MapEntry<String, int> b) =>
            b.value.compareTo(a.value),
      );
    buffer.writeln(
      'Top spending categories: ${top.take(3).map((MapEntry<String, int> e) => '${localizedCategory(l10n, e.key)} ${money(e.value)}').join(', ')}.',
    );
  }
  final List<Agenda> todayAgendas = snapshot.agendasOn(today)
    ..sort((Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt));
  if (todayAgendas.isEmpty) {
    buffer.writeln('Agendas today: none.');
  } else {
    buffer.writeln('Agendas today:');
    for (final Agenda agenda in todayAgendas) {
      if (agenda.stage == stageCancelled) continue;
      buffer.writeln(
        '- ${formatTime(agenda.startsAt, languageCode)} '
        '${localizedSeedText(l10n, agenda.title)} '
        '(${agendaStageLabel(l10n, agenda.stage)})',
      );
    }
  }
  final DateTime todayDate = dateOnly(now);
  final List<Agenda> upcoming =
      snapshot.agendas
          .where(
            (Agenda a) =>
                a.stage != stageCancelled &&
                !a.startsAt.isBefore(todayDate) &&
                dayKey(a.startsAt) != today,
          )
          .toList()
        ..sort((Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt));
  if (upcoming.isNotEmpty) {
    buffer.writeln('Upcoming agendas:');
    for (final Agenda agenda in upcoming.take(4)) {
      buffer.writeln(
        '- ${dayKey(agenda.startsAt)} ${formatTime(agenda.startsAt, languageCode)} '
        '${localizedSeedText(l10n, agenda.title)} '
        '(${agendaStageLabel(l10n, agenda.stage)})',
      );
    }
  }
  return buffer.toString();
}
