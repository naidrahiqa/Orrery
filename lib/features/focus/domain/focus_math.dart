import '../../../core/formatting/dates.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_exceptions.dart';
import '../../ledger/domain/ledger_math.dart';

const String focusStatusCompleted = 'completed';
const String focusStatusEndedEarly = 'ended_early';
const List<int> focusPresetMinutes = <int>[25, 50, 15];

int focusTotalSeconds(Iterable<FocusSession> sessions) {
  int total = 0;
  for (final FocusSession session in sessions) {
    if (session.focusedSeconds <= 0) continue;
    total = addMinor(total, session.focusedSeconds);
  }
  return total;
}

int focusTotalMinutes(Iterable<FocusSession> sessions) =>
    focusTotalSeconds(sessions) ~/ 60;

int focusAverageMinutes(Iterable<FocusSession> sessions) {
  int count = 0;
  for (final FocusSession session in sessions) {
    if (session.focusedSeconds > 0) count++;
  }
  if (count == 0) return 0;
  return focusTotalSeconds(sessions) ~/ count ~/ 60;
}

/// Seven calendar days ending today, oldest first.
List<DateTime> focusWeekDays(DateTime today) {
  final DateTime base = dateOnly(today);
  return <DateTime>[
    for (int offset = 6; offset >= 0; offset--)
      DateTime(base.year, base.month, base.day - offset),
  ];
}

/// Seconds focused per calendar day, keyed by `YYYY-MM-DD`.
Map<String, int> focusSecondsByDay(Iterable<FocusSession> sessions) {
  final Map<String, int> totals = <String, int>{};
  for (final FocusSession session in sessions) {
    if (session.focusedSeconds <= 0) continue;
    final String key = dayKey(session.endedAt);
    totals[key] = addMinor(totals[key] ?? 0, session.focusedSeconds);
  }
  return totals;
}

int focusMinutesOnDay(Iterable<FocusSession> sessions, String day) {
  int seconds = 0;
  for (final FocusSession session in sessions) {
    if (session.focusedSeconds <= 0) continue;
    if (dayKey(session.endedAt) != day) continue;
    seconds = addMinor(seconds, session.focusedSeconds);
  }
  return seconds ~/ 60;
}

List<FocusSession> focusSessionsNewestFirst(Iterable<FocusSession> sessions) {
  final List<FocusSession> result = sessions.toList()
    ..sort((FocusSession a, FocusSession b) {
      final int byEnd = b.endedAt.compareTo(a.endedAt);
      return byEnd != 0 ? byEnd : b.createdAt.compareTo(a.createdAt);
    });
  return result;
}

/// Groups sessions into "today", "yesterday" and older buckets.
({
  List<FocusSession> today,
  List<FocusSession> yesterday,
  List<FocusSession> older,
})
groupFocusSessions(Iterable<FocusSession> sessions, DateTime today) {
  final String todayKey = dayKey(today);
  final String yesterdayKey = dayKey(
    DateTime(today.year, today.month, today.day - 1),
  );
  final List<FocusSession> sorted = focusSessionsNewestFirst(sessions);
  return (
    today: sorted
        .where((FocusSession s) => dayKey(s.endedAt) == todayKey)
        .toList(),
    yesterday: sorted
        .where((FocusSession s) => dayKey(s.endedAt) == yesterdayKey)
        .toList(),
    older: sorted
        .where(
          (FocusSession s) =>
              dayKey(s.endedAt) != todayKey &&
              dayKey(s.endedAt) != yesterdayKey,
        )
        .toList(),
  );
}

void validateFocusSession({
  required String title,
  required int plannedMinutes,
  required int focusedSeconds,
}) {
  if (title.trim().isEmpty) {
    throw const InvalidLedgerInputException('focus title required');
  }
  if (plannedMinutes <= 0 || plannedMinutes > 600) {
    throw const InvalidLedgerInputException('invalid focus duration');
  }
  if (focusedSeconds < 0 || focusedSeconds > plannedMinutes * 60 * 4) {
    throw const InvalidLedgerInputException('invalid focus seconds');
  }
}
