import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_elevation.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../planning/presentation/planning_frame.dart';
import '../../planning/presentation/planning_widgets.dart';
import '../domain/focus_math.dart';

class FocusStatsScreen extends ConsumerWidget {
  const FocusStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final DateTime now = ref.watch(clockProvider)();

    return PlanningScreenFrame(
      title: l10n.focusStatsTitle,
      backKey: const Key('focus-stats-back'),
      fallbackLocation: '/focus',
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<FocusSession> sessions = snapshot.focusSessions;
        final List<DateTime> days = focusWeekDays(now);
        final List<int> minutesByDay = <int>[
          for (final DateTime day in days)
            focusMinutesOnDay(sessions, dayKey(day)),
        ];
        final int weekMinutes = minutesByDay.fold<int>(
          0,
          (int previous, int value) => previous + value,
        );
        final int maxMinutes = minutesByDay.fold<int>(
          0,
          (int previous, int value) => math.max(previous, value),
        );
        final int activeDays = focusSecondsByDay(sessions).length;
        final int average = focusAverageMinutes(sessions);
        final DateFormat weekdayFormat = DateFormat(
          'E',
          localeCodeFor(languageCode),
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            Container(
              key: const Key('focus-stats-summary'),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.8, -0.8),
                  radius: 1.6,
                  colors: <Color>[colors.heroStart, colors.heroEnd],
                ),
                borderRadius: OrreryRadius.heroShape,
                boxShadow: OrreryElevation.card(context),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: OrreryStarfieldPainter(
                          color: colors.onHero,
                          count: 14,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.focusSevenDayMinutes,
                        style: OrreryTypography.label(colors.heroMuted),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.focusSevenDayValue(weekMinutes),
                          style: OrreryTypography.amountLarge(colors.onHero),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.focusSessionsDone(sessions.length),
                        style: OrreryTypography.bodySmall(colors.heroMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            OrreryCard(
              key: const Key('focus-stats-chart'),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.focusSevenDayMinutes,
                      style: OrreryTypography.cardTitle(colors.ink),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _WeekChart(
                    days: days,
                    minutes: minutesByDay,
                    maxMinutes: maxMinutes,
                    weekdayFormat: weekdayFormat,
                    languageCode: languageCode,
                    l10n: l10n,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double factor =
                    MediaQuery.textScalerOf(context).scale(14) / 14;
                final bool oneColumn =
                    factor >= 1.5 || constraints.maxWidth < 320;
                final List<Widget> tiles = <Widget>[
                  _StatTile(
                    key: const Key('focus-stat-total'),
                    icon: OrrerySymbols.check_circle_rounded,
                    label: l10n.focusStatTotal,
                    value: '${sessions.length}',
                  ),
                  _StatTile(
                    key: const Key('focus-stat-minutes'),
                    icon: OrrerySymbols.timer_rounded,
                    label: l10n.focusStatMinutes,
                    value: l10n.focusMinutesCount(focusTotalMinutes(sessions)),
                  ),
                  _StatTile(
                    key: const Key('focus-stat-days'),
                    icon: OrrerySymbols.calendar_month_rounded,
                    label: l10n.focusStatDays,
                    value: '$activeDays',
                  ),
                  _StatTile(
                    key: const Key('focus-stat-average'),
                    icon: OrrerySymbols.show_chart_rounded,
                    label: l10n.focusAverageLabel,
                    value: l10n.focusAverageValue(average),
                  ),
                ];
                if (oneColumn) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int i = 0; i < tiles.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: i == tiles.length - 1 ? 0 : 10,
                          ),
                          child: tiles[i],
                        ),
                    ],
                  );
                }
                return Column(
                  children: <Widget>[
                    for (int row = 0; row < tiles.length; row += 2)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: row + 2 < tiles.length ? 10 : 0,
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(child: tiles[row]),
                              const SizedBox(width: 10),
                              Expanded(child: tiles[row + 1]),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            OrreryPrimaryButton(
              key: const Key('focus-stats-start'),
              label: l10n.focusStartAction,
              icon: OrrerySymbols.play_arrow_rounded,
              onPressed: () => context.push('/focus'),
            ),
          ],
        );
      },
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.minutes,
    required this.maxMinutes,
    required this.weekdayFormat,
    required this.languageCode,
    required this.l10n,
  });

  final List<DateTime> days;
  final List<int> minutes;
  final int maxMinutes;
  final DateFormat weekdayFormat;
  final String languageCode;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;
    final double chartHeight = 170 + (factor - 1).clamp(0.0, 1.0) * 30;
    final String summary = l10n.focusSevenDayValue(
      minutes.fold<int>(0, (int previous, int value) => previous + value),
    );
    return Semantics(
      label: summary,
      child: SizedBox(
        height: chartHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < days.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: (factor * 14) + 6,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${minutes[i]}',
                            style: OrreryTypography.caption(colors.muted),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: LayoutBuilder(
                          builder:
                              (
                                BuildContext context,
                                BoxConstraints constraints,
                              ) {
                                final double available = constraints.maxHeight;
                                final double ratio = maxMinutes <= 0
                                    ? 0
                                    : minutes[i] / maxMinutes;
                                final double height = minutes[i] <= 0
                                    ? 0
                                    : math.max(6, available * ratio);
                                return Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: 18,
                                    height: height,
                                    decoration: BoxDecoration(
                                      color: i == days.length - 1
                                          ? colors.brand
                                          : colors.brand.withValues(
                                              alpha: 0.55,
                                            ),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                  ),
                                );
                              },
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: (factor * 14) + 4,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            weekdayFormat.format(days[i]),
                            maxLines: 1,
                            style: OrreryTypography.caption(colors.muted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PlanIconBadge(
            icon: icon,
            background: colors.tint,
            foreground: colors.brand,
            size: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: OrreryTypography.labelSmall(colors.muted)),
                const SizedBox(height: 4),
                Text(value, style: OrreryTypography.amountSmall(colors.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
