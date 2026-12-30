import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_elevation.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_exceptions.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../domain/planning_math.dart';
import 'planning_frame.dart';
import 'planning_widgets.dart';

class SavingsScreen extends ConsumerWidget {
  const SavingsScreen({super.key});

  Future<void> _addGoal(BuildContext context, WidgetRef ref) async {
    final bool added =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _SavingsGoalDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
          ),
        ) ??
        false;
    if (added && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.planSavedToast);
    }
  }

  Future<void> _deposit(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final bool deposited =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _SavingsDepositDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
            goal: goal,
          ),
        ) ??
        false;
    if (deposited && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.savingsDeposited);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, goal.name);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteSavingsGoal(goal.id);
      if (context.mounted) showOrrerySnackBar(context, l10n.planDeletedToast);
    } on Object catch (error) {
      if (context.mounted) {
        showOrrerySnackBar(context, ledgerErrorText(l10n, error));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );

    return PlanningScreenFrame(
      title: l10n.savingsTitle,
      backKey: const Key('savings-back'),
      addKey: const Key('savings-add'),
      addLabel: l10n.actionAdd,
      onAdd: () => unawaited(_addGoal(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<SavingsGoal> goals = snapshot.savingsGoals;
        final int totalSaved = totalSavingsSaved(goals);
        final int totalTarget = totalSavingsTarget(goals);
        final double overallRatio = savingsRatio(
          savedMinor: totalSaved,
          targetMinor: totalTarget,
        );

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            Container(
              key: const Key('savings-summary'),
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
                        l10n.savingsTotalSaved,
                        style: OrreryTypography.label(colors.heroMuted),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          privacy
                              ? l10n.amountMasked
                              : Money.format(totalSaved, languageCode),
                          style: OrreryTypography.heroAmount(colors.onHero),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        privacy
                            ? l10n.amountHidden
                            : l10n.savingsTotalTarget(
                                Money.format(totalTarget, languageCode),
                              ),
                        style: OrreryTypography.bodySmall(colors.heroMuted),
                      ),
                      const SizedBox(height: 14),
                      OrreryProgressBar(
                        value: overallRatio,
                        color: colors.onHero,
                        trackColor: colors.onHero.withValues(alpha: 0.22),
                        height: 8,
                        hidden: privacy,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.savingsGoalCount(goals.length),
                        style: OrreryTypography.labelSmall(colors.heroMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (goals.isEmpty)
              OrreryEmptyState(
                icon: OrrerySymbols.savings_rounded,
                title: l10n.savingsEmptyTitle,
                body: l10n.savingsEmptyBody,
                actionLabel: l10n.savingsAddTitle,
                onAction: () => unawaited(_addGoal(context, ref)),
              )
            else
              for (final SavingsGoal goal in goals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SavingsGoalCard(
                    goal: goal,
                    languageCode: languageCode,
                    privacy: privacy,
                    l10n: l10n,
                    onDeposit: () => unawaited(_deposit(context, ref, goal)),
                    onDelete: () => unawaited(_delete(context, ref, goal)),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  const _SavingsGoalCard({
    required this.goal,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onDeposit,
    required this.onDelete,
  });

  final SavingsGoal goal;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback onDeposit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final int percent = savingsPercent(
      savedMinor: goal.savedMinor,
      targetMinor: goal.targetMinor,
    );
    final double ratio = savingsRatio(
      savedMinor: goal.savedMinor,
      targetMinor: goal.targetMinor,
    );
    final Color accent = colors.walletColor(goal.colorKey);
    return OrreryCard(
      key: ValueKey<String>('savings-goal-${goal.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              PlanIconBadge(
                icon: OrrerySymbols.savings_rounded,
                background: accent.withValues(alpha: 0.16),
                foreground: accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      localizedSeedText(l10n, goal.name),
                      style: OrreryTypography.cardTitle(colors.ink),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      privacy
                          ? l10n.amountMasked
                          : l10n.savingsProgressLabel(
                              Money.format(goal.savedMinor, languageCode),
                              Money.format(goal.targetMinor, languageCode),
                            ),
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OrreryBadge(
                label: l10n.savingsPercent(percent),
                background: colors.tint,
                foreground: colors.brand,
              ),
            ],
          ),
          const SizedBox(height: 12),
          OrreryProgressBar(
            value: ratio,
            color: accent,
            trackColor: colors.soft,
            height: 8,
            hidden: privacy,
            semanticLabel: localizedSeedText(l10n, goal.name),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OrreryPill(
                    key: ValueKey<String>('savings-deposit-${goal.id}'),
                    label: l10n.savingsAddFunds,
                    icon: OrrerySymbols.add_rounded,
                    background: colors.tint,
                    foreground: colors.brand,
                    onTap: onDeposit,
                  ),
                ),
              ),
              OrreryIconButton(
                key: ValueKey<String>('savings-delete-${goal.id}'),
                icon: OrrerySymbols.delete_outline_rounded,
                label: l10n.actionDelete,
                size: 42,
                iconSize: 20,
                background: colors.soft,
                foreground: colors.muted,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _GoalFormError { none, name, target, saved, savedTooHigh }

class _SavingsGoalDialog extends StatefulWidget {
  const _SavingsGoalDialog({required this.repository});

  final LedgerRepository repository;

  @override
  State<_SavingsGoalDialog> createState() => _SavingsGoalDialogState();
}

class _SavingsGoalDialogState extends State<_SavingsGoalDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _target = TextEditingController();
  final TextEditingController _saved = TextEditingController();
  String _colorKey = 'violet';
  _GoalFormError _nameError = _GoalFormError.none;
  _GoalFormError _targetError = _GoalFormError.none;
  _GoalFormError _savedError = _GoalFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _saved.dispose();
    super.dispose();
  }

  int? _parsePositive(TextEditingController controller) {
    final String raw = controller.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  int? _parseOptional(TextEditingController controller) {
    final String raw = controller.text.trim();
    if (raw.isEmpty) return 0;
    return Money.wholeDigitsToMinor(raw);
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final int? target = _parsePositive(_target);
    final int? saved = _parseOptional(_saved);
    _GoalFormError nameError = _GoalFormError.none;
    _GoalFormError targetError = _GoalFormError.none;
    _GoalFormError savedError = _GoalFormError.none;
    if (name.isEmpty) nameError = _GoalFormError.name;
    if (target == null) targetError = _GoalFormError.target;
    if (saved == null) {
      savedError = _GoalFormError.saved;
    } else if (target != null && saved > target) {
      savedError = _GoalFormError.savedTooHigh;
    }
    if (nameError != _GoalFormError.none ||
        targetError != _GoalFormError.none ||
        savedError != _GoalFormError.none) {
      setState(() {
        _nameError = nameError;
        _targetError = targetError;
        _savedError = savedError;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      await widget.repository.addSavingsGoal(
        name: name,
        targetMinor: target!,
        savedMinor: saved!,
        colorKey: _colorKey,
      );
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
      title: l10n.savingsAddTitle,
      icon: OrrerySymbols.savings_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('savings-save'),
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
            fieldKey: const Key('savings-name-field'),
            label: l10n.savingsNameLabel,
            hint: l10n.savingsNameHint,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _GoalFormError.name
                ? l10n.planInvalidName
                : null,
            onChanged: (_) {
              if (_nameError != _GoalFormError.none) {
                setState(() => _nameError = _GoalFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _target,
            fieldKey: const Key('savings-target-field'),
            label: l10n.savingsTargetLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _targetError == _GoalFormError.target
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) => setState(() {
              _targetError = _GoalFormError.none;
              _savedError = _GoalFormError.none;
            }),
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _saved,
            fieldKey: const Key('savings-saved-field'),
            label: l10n.savingsInitialLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.done,
            errorText: _savedError == _GoalFormError.saved
                ? l10n.planInvalidAmount
                : _savedError == _GoalFormError.savedTooHigh
                ? l10n.savingsInitialTooHigh
                : null,
            onChanged: (_) => setState(() {
              _savedError = _GoalFormError.none;
            }),
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.walletColorLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          PlanColorPicker(
            selected: _colorKey,
            keyPrefix: 'savings-color',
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

enum _DepositError { none, invalid, generic }

class _SavingsDepositDialog extends StatefulWidget {
  const _SavingsDepositDialog({required this.repository, required this.goal});

  final LedgerRepository repository;
  final SavingsGoal goal;

  @override
  State<_SavingsDepositDialog> createState() => _SavingsDepositDialogState();
}

class _SavingsDepositDialogState extends State<_SavingsDepositDialog> {
  final TextEditingController _amount = TextEditingController();
  _DepositError _error = _DepositError.none;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? get _parsedMinor {
    final String raw = _amount.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final int? minor = _parsedMinor;
    if (minor == null) {
      setState(() => _error = _DepositError.invalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = _DepositError.none;
    });
    try {
      await widget.repository.depositToSavings(widget.goal.id, minor);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on LedgerException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _DepositError.invalid;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _DepositError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    return OrreryDialog(
      title: l10n.savingsDepositTitle(
        localizedSeedText(l10n, widget.goal.name),
      ),
      icon: OrrerySymbols.add_card_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('savings-deposit-save'),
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
            controller: _amount,
            fieldKey: const Key('savings-deposit-field'),
            label: l10n.savingsDepositField,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            autofocus: true,
            errorText: _error == _DepositError.invalid
                ? l10n.planInvalidAmount
                : _error == _DepositError.generic
                ? l10n.errorGeneric
                : null,
            onChanged: (_) => setState(() => _error = _DepositError.none),
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 10),
          PlanPreviewAmount(
            minorUnits: _parsedMinor ?? 0,
            languageCode: languageCode,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.savingsProgressLabel(
              Money.format(widget.goal.savedMinor, languageCode),
              Money.format(widget.goal.targetMinor, languageCode),
            ),
            style: OrreryTypography.bodySmall(colors.muted),
          ),
        ],
      ),
    );
  }
}
