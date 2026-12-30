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
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../domain/planning_math.dart';
import 'planning_frame.dart';
import 'planning_widgets.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  final Set<String> _busy = <String>{};

  Future<void> _addHabit() async {
    final bool added =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _HabitDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
          ),
        ) ??
        false;
    if (added && mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.planSavedToast);
    }
  }

  Future<void> _toggle(Habit habit, DateTime day) async {
    final String key = '${habit.id}:${dayKey(day)}';
    if (_busy.contains(key)) return;
    setState(() => _busy.add(key));
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .toggleHabitLog(habit.id, dayKey(day));
    } on Object catch (error) {
      if (mounted) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        showOrrerySnackBar(context, ledgerErrorText(l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy.remove(key));
    }
  }

  Future<void> _delete(Habit habit) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, habit.name);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteHabit(habit.id);
      if (mounted) showOrrerySnackBar(context, l10n.planDeletedToast);
    } on Object catch (error) {
      if (mounted) showOrrerySnackBar(context, ledgerErrorText(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final DateTime now = ref.watch(clockProvider)();
    final String today = dayKey(now);
    final List<DateTime> weekDays = habitWeekDays(now);
    final DateFormat weekdayFormat = DateFormat(
      'E',
      localeCodeFor(languageCode),
    );

    return PlanningScreenFrame(
      title: l10n.habitsTitle,
      backKey: const Key('habits-back'),
      addKey: const Key('habits-add'),
      addLabel: l10n.actionAdd,
      onAdd: () => unawaited(_addHabit()),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<Habit> habits = snapshot.habits;
        final int doneToday = habits
            .where((Habit habit) => snapshot.isHabitDone(habit.id, today))
            .length;

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            OrreryCard(
              key: const Key('habits-summary'),
              color: colors.mint,
              borderRadius: OrreryRadius.mintCard,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      PlanIconBadge(
                        icon: OrrerySymbols.repeat_rounded,
                        background: colors.surface,
                        foreground: colors.good,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.habitsTodayLabel,
                              style: OrreryTypography.labelSmall(colors.muted),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.habitsTodayProgress(
                                doneToday,
                                habits.length,
                              ),
                              style: OrreryTypography.cardTitle(colors.ink),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (habits.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    OrreryProgressBar(
                      value: habits.isEmpty ? 0 : doneToday / habits.length,
                      color: colors.good,
                      trackColor: colors.surface,
                      height: 8,
                      semanticLabel: l10n.habitsTodayProgress(
                        doneToday,
                        habits.length,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (habits.isEmpty)
              OrreryEmptyState(
                icon: OrrerySymbols.repeat_rounded,
                title: l10n.habitsEmptyTitle,
                body: l10n.habitsEmptyBody,
                actionLabel: l10n.habitsAddTitle,
                onAction: () => unawaited(_addHabit()),
              )
            else
              for (final Habit habit in habits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HabitCard(
                    habit: habit,
                    days: weekDays,
                    logs: snapshot.habitDaysFor(habit.id),
                    today: today,
                    languageCode: languageCode,
                    l10n: l10n,
                    weekdayFormat: weekdayFormat,
                    busy: _busy.any(
                      (String key) => key.startsWith('${habit.id}:'),
                    ),
                    onToggle: (DateTime day) => unawaited(_toggle(habit, day)),
                    onDelete: () => unawaited(_delete(habit)),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.days,
    required this.logs,
    required this.today,
    required this.languageCode,
    required this.l10n,
    required this.weekdayFormat,
    required this.busy,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final List<DateTime> days;
  final Set<String> logs;
  final String today;
  final String languageCode;
  final AppLocalizations l10n;
  final DateFormat weekdayFormat;
  final bool busy;
  final ValueChanged<DateTime> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color accent = colors.walletColor(habit.colorKey);
    final String name = localizedSeedText(l10n, habit.name);
    final int streak = habitStreakForDays(logs, DateTime.parse(today));
    final bool doneToday = logs.contains(today);

    return OrreryCard(
      key: ValueKey<String>('habit-card-${habit.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              PlanIconBadge(
                icon: OrrerySymbols.repeat_rounded,
                background: accent.withValues(alpha: 0.16),
                foreground: accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 3),
                    Text(
                      streak == 0
                          ? l10n.habitsStreakZero
                          : l10n.habitsStreak(streak),
                      style: OrreryTypography.labelSmall(
                        streak == 0 ? colors.muted : colors.brand,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doneToday
                          ? l10n.habitsDoneToday
                          : l10n.habitsNotDoneToday,
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
                  ],
                ),
              ),
              OrreryIconButton(
                key: ValueKey<String>('habit-delete-${habit.id}'),
                icon: OrrerySymbols.delete_outline_rounded,
                label: l10n.actionDelete,
                size: 40,
                iconSize: 19,
                background: colors.soft,
                foreground: colors.muted,
                onTap: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (final DateTime day in days)
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SizedBox(
                        height: 18,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            weekdayFormat.format(day),
                            style: OrreryTypography.caption(colors.muted),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      _HabitDayToggle(
                        key: ValueKey<String>(
                          'habit-day-${habit.id}-${dayKey(day)}',
                        ),
                        day: day,
                        done: logs.contains(dayKey(day)),
                        isToday: dayKey(day) == today,
                        accent: accent,
                        languageCode: languageCode,
                        l10n: l10n,
                        habitName: name,
                        disabled: busy,
                        onTap: () => onToggle(day),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitDayToggle extends StatelessWidget {
  const _HabitDayToggle({
    super.key,
    required this.day,
    required this.done,
    required this.isToday,
    required this.accent,
    required this.languageCode,
    required this.l10n,
    required this.habitName,
    required this.disabled,
    required this.onTap,
  });

  final DateTime day;
  final bool done;
  final bool isToday;
  final Color accent;
  final String languageCode;
  final AppLocalizations l10n;
  final String habitName;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Center(
      child: Semantics(
        toggled: done,
        child: OrreryPressable(
          onTap: disabled ? null : onTap,
          enabled: !disabled,
          semanticLabel: l10n.habitsCheckDay(
            habitName,
            formatShortDate(day, languageCode),
          ),
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.fast),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: done
                  ? accent
                  : isToday
                  ? accent.withValues(alpha: 0.12)
                  : colors.soft,
              shape: BoxShape.circle,
              border: Border.all(
                color: done
                    ? accent
                    : isToday
                    ? accent
                    : colors.outline,
                width: isToday || done ? 2 : 1,
              ),
            ),
            child: done
                ? Icon(
                    OrrerySymbols.check_rounded,
                    size: 18,
                    color: colors.onWallet,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

enum _HabitFormError { none, name }

class _HabitDialog extends StatefulWidget {
  const _HabitDialog({required this.repository});

  final LedgerRepository repository;

  @override
  State<_HabitDialog> createState() => _HabitDialogState();
}

class _HabitDialogState extends State<_HabitDialog> {
  final TextEditingController _name = TextEditingController();
  String _colorKey = 'violet';
  _HabitFormError _nameError = _HabitFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = _HabitFormError.name;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      await widget.repository.addHabit(name: name, colorKey: _colorKey);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    return OrreryDialog(
      title: l10n.habitsAddTitle,
      icon: OrrerySymbols.repeat_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('habit-save'),
          label: l10n.actionSave,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrreryTextField(
            controller: _name,
            fieldKey: const Key('habit-name-field'),
            label: l10n.habitsNameLabel,
            hint: l10n.habitsNameHint,
            autofocus: true,
            textInputAction: TextInputAction.done,
            errorText: _nameError == _HabitFormError.name
                ? l10n.planInvalidName
                : null,
            onChanged: (_) {
              if (_nameError != _HabitFormError.none) {
                setState(() => _nameError = _HabitFormError.none);
              }
            },
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.habitsColorLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          PlanColorPicker(
            selected: _colorKey,
            keyPrefix: 'habit-color',
            onChanged: (String key) => setState(() => _colorKey = key),
          ),
          if (_formError) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              l10n.errorGeneric,
              style: OrreryTypography.labelSmall(colors.bad),
            ),
          ],
        ],
      ),
    );
  }
}
