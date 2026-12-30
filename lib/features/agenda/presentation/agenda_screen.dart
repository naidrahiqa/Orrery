import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../home/presentation/home_widgets.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import 'agenda_dialogs.dart';
import 'agenda_widgets.dart';

class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  final Set<String> _busy = <String>{};
  int _weekOffset = 0;
  DateTime? _selectedDay;

  Future<void> _run(
    String agendaId,
    Future<void> Function() action,
    AppLocalizations l10n,
  ) async {
    if (_busy.contains(agendaId)) return;
    setState(() => _busy.add(agendaId));
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        showOrrerySnackBar(context, ledgerErrorText(l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(agendaId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final double inset = OrreryLayout.horizontalInset(context);

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: ledger.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object error, StackTrace stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.ledgerLoadError,
                    textAlign: TextAlign.center,
                    style: OrreryTypography.body(colors.muted),
                  ),
                  const SizedBox(height: 16),
                  OrreryPrimaryButton(
                    label: l10n.actionRetry,
                    expanded: false,
                    onPressed: () => ref.invalidate(ledgerProvider),
                  ),
                ],
              ),
            ),
          ),
          data: (LedgerSnapshot snapshot) {
            final DateTime now = ref.watch(clockProvider)();
            final DateTime today = dateOnly(now);
            final DateTime baseWeekStart = today.subtract(
              Duration(days: today.weekday % 7),
            );
            final DateTime weekStart = baseWeekStart.add(
              Duration(days: _weekOffset * 7),
            );
            final DateTime selectedDay = _selectedDay ?? today;
            final String selectedKey = dayKey(selectedDay);
            final List<Agenda> allDayAgendas = snapshot.agendasOn(selectedKey)
              ..sort((Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt));
            final List<Agenda> agendas = allDayAgendas
                .where((Agenda a) => a.stage != stageCancelled)
                .toList();
            final int total = agendas.length;
            final int done = agendas
                .where((Agenda a) => a.stage == stageDone)
                .length;
            final bool anyRunning = agendas.any(
              (Agenda a) => a.stage == stageRunning,
            );
            final int remaining = total - done;
            final String summaryTitle = total == 0 || remaining <= 0
                ? l10n.agendaAllDone
                : remaining == 1
                ? l10n.agendaRemainingOne
                : l10n.agendaRemainingMany(remaining);
            String? highlightedPlannedId;
            if (!anyRunning) {
              for (final Agenda item in agendas) {
                if (item.stage == stagePlanned) {
                  highlightedPlannedId = item.id;
                  break;
                }
              }
            }

            Future<void> addAgenda() async {
              await showAddAgendaDialog(
                context,
                repository: ref.read(activeLedgerRepositoryProvider),
                snapshot: snapshot,
                now: now,
              );
            }

            void shiftWeek(int delta) {
              setState(() {
                _weekOffset += delta;
                final DateTime nextWeek = baseWeekStart.add(
                  Duration(days: _weekOffset * 7),
                );
                _selectedDay = nextWeek.add(Duration(days: today.weekday % 7));
              });
            }

            final DateFormat weekdayFormat = DateFormat(
              'EEE',
              localeCodeFor(languageCode),
            );

            return CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 8, inset, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        StaggeredEntrance(
                          index: 0,
                          offset: 8,
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    l10n.agendaTitle,
                                    style: OrreryTypography.screenTitle(
                                      colors.ink,
                                    ),
                                  ),
                                ),
                              ),
                              OrreryIconButton(
                                key: const Key('agenda-add'),
                                icon: OrrerySymbols.calendar_month_rounded,
                                label: l10n.agendaAdd,
                                background: colors.surface,
                                onTap: () => unawaited(addAgenda()),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        StaggeredEntrance(
                          index: 1,
                          offset: 8,
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  formatMonthYear(selectedDay, languageCode),
                                  style: OrreryTypography.sectionTitle(
                                    colors.ink,
                                  ).copyWith(fontSize: 19),
                                ),
                              ),
                              OrreryPressable(
                                onTap: () => shiftWeek(-1),
                                semanticLabel: l10n.financePeriodPrev,
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    OrrerySymbols.chevron_left_rounded,
                                  ),
                                ),
                              ),
                              OrreryPressable(
                                onTap: () => shiftWeek(1),
                                semanticLabel: l10n.financePeriodNext,
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    OrrerySymbols.chevron_right_rounded,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 77,
                          child: Row(
                            children: <Widget>[
                              for (int i = 0; i < 7; i++) ...<Widget>[
                                if (i > 0) const SizedBox(width: 4),
                                Expanded(
                                  child: StaggeredEntrance(
                                    key: ValueKey<String>(
                                      'agenda-day-${dayKey(weekStart.add(Duration(days: i)))}',
                                    ),
                                    index: i,
                                    offset: 8,
                                    scaleFrom: 0.94,
                                    child: _DayPill(
                                      date: weekStart.add(Duration(days: i)),
                                      weekdayLabel: weekdayFormat.format(
                                        weekStart.add(Duration(days: i)),
                                      ),
                                      selected:
                                          dayKey(
                                            weekStart.add(Duration(days: i)),
                                          ) ==
                                          selectedKey,
                                      onTap: () => setState(
                                        () => _selectedDay = weekStart.add(
                                          Duration(days: i),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          index: 3,
                          offset: 10,
                          scaleFrom: 0.98,
                          child: OrreryCard(
                            color: colors.mint,
                            borderRadius: BorderRadius.circular(26),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: <Widget>[
                                AgendaRing(
                                  done: done,
                                  total: total,
                                  size: 62,
                                  stroke: 6,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        summaryTitle,
                                        style: OrreryTypography.sectionTitle(
                                          colors.onMint,
                                        ).copyWith(fontSize: 19),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.agendaProgressCount(done, total),
                                        style: OrreryTypography.bodySmall(
                                          colors.muted,
                                        ).copyWith(fontWeight: FontWeight.w500),
                                      ),
                                      if (anyRunning) ...<Widget>[
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.agendaRunningHint,
                                          style: OrreryTypography.labelSmall(
                                            colors.good,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  OrrerySymbols.north_east_rounded,
                                  color: colors.good,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                if (allDayAgendas.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: inset),
                      child: OrreryEmptyState(
                        icon: OrrerySymbols.event_available_rounded,
                        title: l10n.agendaEmpty,
                        body: l10n.agendaEmptyHint,
                        actionLabel: l10n.agendaAdd,
                        onAction: () => unawaited(addAgenda()),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: inset),
                    sliver: SliverList.builder(
                      itemCount: allDayAgendas.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Agenda agenda = allDayAgendas[index];
                        final bool busy = _busy.contains(agenda.id);
                        final bool highlighted =
                            agenda.id == highlightedPlannedId;
                        return StaggeredEntrance(
                          key: ValueKey<String>('agenda-entrance-${agenda.id}'),
                          index: index.clamp(0, 4),
                          offset: 10,
                          scaleFrom: 0.98,
                          child: AnimatedSwitcher(
                            duration: OrreryMotion.of(
                              context,
                              OrreryMotion.normal,
                            ),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.97,
                                        end: 1,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                            child: KeyedSubtree(
                              key: ValueKey<String>(
                                '${agenda.id}-${agenda.stage}-$highlighted',
                              ),
                              child: AgendaCard(
                                key: ValueKey<String>(
                                  'agenda-card-${agenda.id}',
                                ),
                                agenda: agenda,
                                languageCode: languageCode,
                                privacy: privacy,
                                busy: busy,
                                highlighted: highlighted,
                                onStart: () => unawaited(
                                  _run(
                                    agenda.id,
                                    () => ref
                                        .read(activeLedgerRepositoryProvider)
                                        .startAgenda(agenda.id),
                                    l10n,
                                  ),
                                ),
                                onPause: () => unawaited(
                                  _run(
                                    agenda.id,
                                    () => ref
                                        .read(activeLedgerRepositoryProvider)
                                        .pauseAgenda(agenda.id),
                                    l10n,
                                  ),
                                ),
                                onComplete: () => unawaited(
                                  showAgendaPaymentSheet(
                                    context,
                                    repository: ref.read(
                                      activeLedgerRepositoryProvider,
                                    ),
                                    snapshot: snapshot,
                                    agenda: agenda,
                                    now: now,
                                    privacy: privacy,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: OrreryLayout.bottomClearance(context) + 8,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.date,
    required this.weekdayLabel,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final String weekdayLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color fg = selected ? colors.onBrand : colors.ink;
    final Color muted = selected
        ? colors.onBrand.withValues(alpha: 0.86)
        : colors.muted;
    final bool weekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final Duration speed = OrreryMotion.of(context, OrreryMotion.fast);
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: '$weekdayLabel ${date.day}',
      child: AnimatedContainer(
        duration: speed,
        curve: OrreryMotion.enterCurve,
        height: 77,
        decoration: BoxDecoration(
          color: selected ? colors.brand : colors.soft,
          borderRadius: BorderRadius.circular(32),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        alignment: Alignment.center,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.1,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                weekdayLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.labelSmall(muted),
              ),
              const SizedBox(height: 4),
              Text(
                '${date.day}',
                maxLines: 1,
                style: OrreryTypography.label(fg)
                    .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: speed,
                curve: OrreryMotion.enterCurve,
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: weekend
                      ? Colors.transparent
                      : (selected ? colors.onBrand : colors.brand),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
