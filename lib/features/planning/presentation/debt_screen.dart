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
import 'planning_labels.dart';
import 'planning_widgets.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  Future<void> _addDebt(BuildContext context, WidgetRef ref) async {
    final bool added =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) =>
              _DebtDialog(repository: ref.read(activeLedgerRepositoryProvider)),
        ) ??
        false;
    if (added && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.planSavedToast);
    }
  }

  Future<void> _recordPayment(
    BuildContext context,
    WidgetRef ref,
    Debt debt,
    LedgerSnapshot snapshot,
    bool privacy,
  ) async {
    final bool recorded =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _DebtPaymentDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
            debt: debt,
            wallets: snapshot.wallets,
            privacy: privacy,
          ),
        ) ??
        false;
    if (recorded && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.debtsPaymentRecorded);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Debt debt) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = localizedSeedText(l10n, debt.name);
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteDebt(debt.id);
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
      title: l10n.debtsTitle,
      backKey: const Key('debts-back'),
      addKey: const Key('debts-add'),
      addLabel: l10n.actionAdd,
      onAdd: () => unawaited(_addDebt(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<Debt> debts = snapshot.debts;
        final int owedByMe = debtRemainingByDirection(debts, debtOwedByMe);
        final int owedToMe = debtRemainingByDirection(debts, debtOwedToMe);
        final int net = owedToMe - owedByMe;

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            Container(
              key: const Key('debts-summary'),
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
                        l10n.debtsNetLabel,
                        style: OrreryTypography.label(colors.heroMuted),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          privacy
                              ? l10n.amountMasked
                              : Money.format(net, languageCode, showPlus: true),
                          style: OrreryTypography.heroAmount(colors.onHero),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          _DebtSummaryChip(
                            label: l10n.debtsOwedByMe,
                            value: privacy
                                ? l10n.amountMasked
                                : Money.format(owedByMe, languageCode),
                          ),
                          _DebtSummaryChip(
                            label: l10n.debtsOwedToMe,
                            value: privacy
                                ? l10n.amountMasked
                                : Money.format(owedToMe, languageCode),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (debts.isEmpty)
              OrreryEmptyState(
                icon: OrrerySymbols.handshake_rounded,
                title: l10n.debtsEmptyTitle,
                body: l10n.debtsEmptyBody,
                actionLabel: l10n.debtsAddTitle,
                onAction: () => unawaited(_addDebt(context, ref)),
              )
            else
              for (final Debt debt in debts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DebtCard(
                    debt: debt,
                    languageCode: languageCode,
                    privacy: privacy,
                    l10n: l10n,
                    onPay: () => unawaited(
                      _recordPayment(context, ref, debt, snapshot, privacy),
                    ),
                    onDelete: () => unawaited(_delete(context, ref, debt)),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _DebtSummaryChip extends StatelessWidget {
  const _DebtSummaryChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.onHero.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label, style: OrreryTypography.caption(colors.heroMuted)),
          const SizedBox(height: 2),
          Text(value, style: OrreryTypography.amountSmall(colors.onHero)),
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({
    required this.debt,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onPay,
    required this.onDelete,
  });

  final Debt debt;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback onPay;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool payable = debt.direction == debtOwedByMe;
    final int remaining = debtRemainingMinor(debt);
    final bool settled = remaining <= 0;
    final String name = localizedSeedText(l10n, debt.name);
    final String note = localizedSeedText(l10n, debt.note);
    final Color accent = payable ? colors.bad : colors.good;
    final Color soft = payable ? colors.peach : colors.mint;
    final bool stacked = planStackedLayout(context);
    final Widget directionBadge = OrreryBadge(
      label: debtDirectionLabel(l10n, debt.direction),
      background: soft,
      foreground: accent,
    );

    return OrreryCard(
      key: ValueKey<String>('debt-card-${debt.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PlanIconBadge(
                icon: payable
                    ? OrrerySymbols.credit_card_rounded
                    : OrrerySymbols.handshake_rounded,
                background: soft,
                foreground: accent,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    if (note.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        note,
                        style: OrreryTypography.bodySmall(colors.muted),
                      ),
                    ],
                    if (stacked) ...<Widget>[
                      const SizedBox(height: 8),
                      directionBadge,
                    ],
                  ],
                ),
              ),
              if (!stacked) ...<Widget>[
                const SizedBox(width: 8),
                directionBadge,
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.debtsRemainingLabel,
                      style: OrreryTypography.labelSmall(colors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      privacy
                          ? l10n.amountMasked
                          : Money.format(remaining, languageCode),
                      style: OrreryTypography.amountMedium(
                        settled ? colors.good : colors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (settled && !stacked)
                OrreryBadge(
                  label: l10n.debtsSettledBadge,
                  background: colors.mint,
                  foreground: colors.good,
                ),
            ],
          ),
          if (settled && stacked) ...<Widget>[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OrreryBadge(
                label: l10n.debtsSettledBadge,
                background: colors.mint,
                foreground: colors.good,
              ),
            ),
          ],
          const SizedBox(height: 10),
          OrreryProgressBar(
            value: debtRatio(
              paidMinor: debt.paidMinor,
              totalMinor: debt.totalMinor,
            ),
            color: accent,
            trackColor: colors.soft,
            height: 8,
            hidden: privacy,
            semanticLabel: name,
          ),
          const SizedBox(height: 8),
          Text(
            privacy
                ? l10n.amountHidden
                : l10n.debtsPaidLabel(
                    Money.format(debt.paidMinor, languageCode),
                    Money.format(debt.totalMinor, languageCode),
                  ),
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              if (!settled)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OrreryPill(
                      key: ValueKey<String>('debt-pay-${debt.id}'),
                      label: l10n.debtsRecordPayment,
                      icon: OrrerySymbols.payments_rounded,
                      background: colors.tint,
                      foreground: colors.brand,
                      onTap: onPay,
                    ),
                  ),
                )
              else
                const Spacer(),
              OrreryIconButton(
                key: ValueKey<String>('debt-delete-${debt.id}'),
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

enum _DebtFormError { none, name, total }

class _DebtDialog extends StatefulWidget {
  const _DebtDialog({required this.repository});

  final LedgerRepository repository;

  @override
  State<_DebtDialog> createState() => _DebtDialogState();
}

class _DebtDialogState extends State<_DebtDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _total = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String _direction = debtOwedByMe;
  _DebtFormError _nameError = _DebtFormError.none;
  _DebtFormError _totalError = _DebtFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _total.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _parsedTotal {
    final String raw = _total.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final int? total = _parsedTotal;
    _DebtFormError nameError = _DebtFormError.none;
    _DebtFormError totalError = _DebtFormError.none;
    if (name.isEmpty) nameError = _DebtFormError.name;
    if (total == null) totalError = _DebtFormError.total;
    if (nameError != _DebtFormError.none || totalError != _DebtFormError.none) {
      setState(() {
        _nameError = nameError;
        _totalError = totalError;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      await widget.repository.addDebt(
        name: name,
        direction: _direction,
        totalMinor: total!,
        note: _note.text,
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
      title: l10n.debtsAddTitle,
      icon: OrrerySymbols.handshake_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('debt-save'),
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
            fieldKey: const Key('debt-name-field'),
            label: l10n.debtsNameLabel,
            hint: l10n.debtsNameHint,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _DebtFormError.name
                ? l10n.planInvalidName
                : null,
            onChanged: (_) {
              if (_nameError != _DebtFormError.none) {
                setState(() => _nameError = _DebtFormError.none);
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.debtsDirectionLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String direction in debtDirections)
                OrreryChoiceChip(
                  key: ValueKey<String>('debt-direction-$direction'),
                  label: debtDirectionLabel(l10n, direction),
                  selected: _direction == direction,
                  onTap: () => setState(() => _direction = direction),
                ),
            ],
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _total,
            fieldKey: const Key('debt-total-field'),
            label: l10n.debtsTotalLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _totalError == _DebtFormError.total
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) {
              if (_totalError != _DebtFormError.none) {
                setState(() => _totalError = _DebtFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _note,
            fieldKey: const Key('debt-note-field'),
            label: l10n.debtsNoteLabel,
            hint: l10n.planOptionalHint,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => unawaited(_save()),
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

enum _PaymentError { none, invalid, tooLarge, insufficient, generic }

class _DebtPaymentDialog extends StatefulWidget {
  const _DebtPaymentDialog({
    required this.repository,
    required this.debt,
    required this.wallets,
    required this.privacy,
  });

  final LedgerRepository repository;
  final Debt debt;
  final List<Wallet> wallets;
  final bool privacy;

  @override
  State<_DebtPaymentDialog> createState() => _DebtPaymentDialogState();
}

class _DebtPaymentDialogState extends State<_DebtPaymentDialog> {
  late final TextEditingController _amount;
  String? _walletId;
  _PaymentError _error = _PaymentError.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final int remaining = debtRemainingMinor(widget.debt);
    _amount = TextEditingController(
      text: Money.minorToEditableWhole(remaining),
    );
  }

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
      setState(() => _error = _PaymentError.invalid);
      return;
    }
    if (minor > debtRemainingMinor(widget.debt)) {
      setState(() => _error = _PaymentError.tooLarge);
      return;
    }
    setState(() {
      _busy = true;
      _error = _PaymentError.none;
    });
    try {
      await widget.repository.recordDebtPayment(
        debtId: widget.debt.id,
        amountMinor: minor,
        walletId: _walletId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on InsufficientFundsException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _PaymentError.insufficient;
      });
    } on InvalidLedgerInputException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _PaymentError.tooLarge;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _PaymentError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final String? errorText = switch (_error) {
      _PaymentError.none => null,
      _PaymentError.invalid => l10n.planInvalidAmount,
      _PaymentError.tooLarge => l10n.debtsPaymentTooLarge,
      _PaymentError.insufficient => l10n.composerInsufficient,
      _PaymentError.generic => l10n.errorGeneric,
    };
    return OrreryDialog(
      title: l10n.debtsPaymentTitle(localizedSeedText(l10n, widget.debt.name)),
      icon: OrrerySymbols.payments_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('debt-payment-save'),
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
            fieldKey: const Key('debt-payment-field'),
            label: l10n.debtsPaymentField,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            autofocus: true,
            errorText: errorText,
            onChanged: (_) => setState(() => _error = _PaymentError.none),
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 10),
          PlanPreviewAmount(
            minorUnits: _parsedMinor ?? 0,
            languageCode: languageCode,
          ),
          if (widget.wallets.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              l10n.debtsPaymentWallet,
              style: OrreryTypography.label(colors.ink),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OrreryChoiceChip(
                  key: const Key('debt-payment-wallet-none'),
                  label: l10n.debtsPaymentNoWallet,
                  selected: _walletId == null,
                  onTap: () => setState(() => _walletId = null),
                ),
                for (final Wallet wallet in widget.wallets)
                  OrreryChoiceChip(
                    key: ValueKey<String>('debt-payment-wallet-${wallet.id}'),
                    label: localizedSeedText(l10n, wallet.name),
                    selected: _walletId == wallet.id,
                    onTap: () => setState(() => _walletId = wallet.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
