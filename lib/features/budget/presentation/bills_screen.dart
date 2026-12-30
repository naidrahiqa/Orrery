import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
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
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../../planning/presentation/planning_frame.dart';
import '../../planning/presentation/planning_widgets.dart';
import '../domain/budget_math.dart';
import 'budget_labels.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  Future<void> _openBillDialog(
    BuildContext context,
    WidgetRef ref, {
    Bill? bill,
  }) async {
    final bool? saved = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => _BillDialog(
        repository: ref.read(activeLedgerRepositoryProvider),
        wallets:
            ref
                .read(ledgerProvider)
                .value
                ?.wallets
                .where((Wallet w) => !w.archived)
                .toList() ??
            const <Wallet>[],
        bill: bill,
      ),
    );
    if (saved == true && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.billsSavedToast);
    }
  }

  Future<void> _recordPayment(
    BuildContext context,
    WidgetRef ref,
    Bill bill,
    LedgerSnapshot snapshot,
    DateTime now,
  ) async {
    final bool? paid = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => _BillPaymentDialog(
        repository: ref.read(activeLedgerRepositoryProvider),
        bill: bill,
        wallets: snapshot.wallets.where((Wallet w) => !w.archived).toList(),
        month: monthKey(now),
        paidTotalMinor: billPaidTotalMinor(
          bills: snapshot.bills,
          month: monthKey(now),
          payments: snapshot.billPayments,
        ),
        budgetLimitMinor: billBudgetLimitMinor(
          allocations: snapshot.budgetAllocations,
          month: monthKey(now),
          bills: snapshot.bills,
          payments: snapshot.billPayments,
        ),
      ),
    );
    if (paid == true && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.billsPaymentRecorded);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Bill bill) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String confirmedName = localizedSeedText(l10n, bill.name);
    final bool confirmed = await showPlanDeleteConfirm(
      context,
      name: confirmedName,
    );
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteBill(bill.id);
      if (context.mounted) {
        showOrrerySnackBar(context, l10n.billsDeletedToast);
      }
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
    final DateTime now = ref.watch(clockProvider)();
    final String month = monthKey(now);

    return PlanningScreenFrame(
      title: l10n.billsTitle,
      backKey: const Key('bills-back'),
      addKey: const Key('bills-add'),
      addLabel: l10n.actionAdd,
      fallbackLocation: '/budget',
      onAdd: () => unawaited(_openBillDialog(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<Bill> active = activeBills(snapshot.bills);
        final List<Bill> unpaid = billsForMonth(
          bills: snapshot.bills,
          month: now,
          payments: snapshot.billPayments,
          paid: false,
        );
        final List<Bill> paid = billsForMonth(
          bills: snapshot.bills,
          month: now,
          payments: snapshot.billPayments,
          paid: true,
        );
        final int unpaidTotal = billUnpaidTotalMinor(
          bills: snapshot.bills,
          month: month,
          payments: snapshot.billPayments,
        );
        final int paidTotal = billPaidTotalMinor(
          bills: snapshot.bills,
          month: month,
          payments: snapshot.billPayments,
        );
        final int total = unpaidTotal + paidTotal;
        final double ratio = total <= 0 ? 0 : paidTotal / total;

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            Container(
              key: const Key('bills-summary'),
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
                        l10n.billsRemainingMonth(
                          formatMonthName(now, languageCode),
                        ),
                        style: OrreryTypography.label(colors.heroMuted),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          privacy
                              ? l10n.amountMasked
                              : Money.format(unpaidTotal, languageCode),
                          style: OrreryTypography.heroAmount(colors.onHero),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        privacy
                            ? l10n.amountHidden
                            : l10n.billsPaidOfTotal(
                                Money.format(paidTotal, languageCode),
                                Money.format(total, languageCode),
                              ),
                        style: OrreryTypography.bodySmall(colors.heroMuted),
                      ),
                      const SizedBox(height: 14),
                      OrreryProgressBar(
                        value: ratio,
                        color: colors.onHero,
                        trackColor: colors.onHero.withValues(alpha: 0.22),
                        height: 8,
                        hidden: privacy,
                        semanticLabel: l10n.billsTitle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (active.isEmpty)
              OrreryEmptyState(
                key: const Key('bills-empty'),
                icon: OrrerySymbols.receipt_long_rounded,
                title: l10n.billsEmptyTitle,
                body: l10n.billsEmptyBody,
                actionLabel: l10n.billsAddAction,
                onAction: () => unawaited(_openBillDialog(context, ref)),
              )
            else ...<Widget>[
              if (unpaid.isEmpty)
                OrreryCard(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.billsNoBillsMonth,
                    style: OrreryTypography.bodySmall(colors.muted),
                  ),
                )
              else ...<Widget>[
                _SectionLabel(label: l10n.billsUnpaidSection),
                const SizedBox(height: 8),
                for (final Bill bill in unpaid)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BillCard(
                      bill: bill,
                      month: now,
                      now: now,
                      paid: false,
                      payment: null,
                      languageCode: languageCode,
                      privacy: privacy,
                      l10n: l10n,
                      onPay: () => unawaited(
                        _recordPayment(context, ref, bill, snapshot, now),
                      ),
                      onEdit: () =>
                          unawaited(_openBillDialog(context, ref, bill: bill)),
                      onDelete: () => unawaited(_delete(context, ref, bill)),
                    ),
                  ),
              ],
              if (paid.isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                _SectionLabel(label: l10n.billsPaidSection),
                const SizedBox(height: 8),
                for (final Bill bill in paid)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _BillCard(
                      bill: bill,
                      month: now,
                      now: now,
                      paid: true,
                      payment: billPaymentFor(
                        bill.id,
                        month,
                        snapshot.billPayments,
                      ),
                      languageCode: languageCode,
                      privacy: privacy,
                      l10n: l10n,
                      onPay: null,
                      onEdit: () =>
                          unawaited(_openBillDialog(context, ref, bill: bill)),
                      onDelete: () => unawaited(_delete(context, ref, bill)),
                    ),
                  ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      header: true,
      child: Text(label, style: OrreryTypography.sectionTitle(colors.ink)),
    );
  }
}

class _BillCard extends StatelessWidget {
  const _BillCard({
    required this.bill,
    required this.month,
    required this.now,
    required this.paid,
    required this.payment,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onPay,
    required this.onEdit,
    required this.onDelete,
  });

  final Bill bill;
  final DateTime month;
  final DateTime now;
  final bool paid;
  final BillPayment? payment;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback? onPay;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final DateTime due = billDueDate(bill, month);
    final bool overdue = !paid && due.isBefore(dateOnly(now));
    final int daysUntil = due.difference(dateOnly(now)).inDays;
    final bool dueSoon =
        !paid && daysUntil >= 0 && daysUntil <= bill.reminderDays;
    final String name = localizedSeedText(l10n, bill.name);
    final bool stacked = planStackedLayout(context);
    final Widget badge = paid
        ? OrreryBadge(
            label: l10n.billsPaidBadge,
            background: colors.mint,
            foreground: colors.good,
            icon: OrrerySymbols.check_circle_rounded,
          )
        : overdue
        ? OrreryBadge(
            label: l10n.billsOverdueBadge,
            background: colors.peach,
            foreground: colors.bad,
          )
        : OrreryBadge(
            label: l10n.billsUnpaidBadge,
            background: colors.soft,
            foreground: colors.muted,
          );
    final String dueLine = paid && payment != null
        ? l10n.billsPaidOn(formatShortDate(payment!.paidAt, languageCode))
        : l10n.billsDueOn(formatShortDate(due, languageCode));
    final String? reminderLine = !dueSoon
        ? null
        : bill.reminderDays == 0
        ? l10n.billsReminderSameDay
        : l10n.billsReminderLabelDays(bill.reminderDays);

    return OrreryCard(
      key: ValueKey<String>('bill-card-${bill.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PlanIconBadge(
                icon: billIcon(bill.iconKey),
                background: paid ? colors.mint : colors.tint,
                foreground: paid ? colors.good : colors.brand,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                    const SizedBox(height: 3),
                    Text(
                      dueLine,
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
                    if (reminderLine != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            OrrerySymbols.notifications_active_rounded,
                            size: 14,
                            color: colors.brand,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              reminderLine,
                              style: OrreryTypography.caption(colors.brand),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (stacked) ...<Widget>[const SizedBox(height: 8), badge],
                  ],
                ),
              ),
              if (!stacked) ...<Widget>[const SizedBox(width: 8), badge],
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  privacy
                      ? l10n.amountMasked
                      : Money.format(bill.amountMinor, languageCode),
                  style: OrreryTypography.amountMedium(
                    paid ? colors.muted : colors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (onPay != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OrreryPill(
                key: ValueKey<String>('bill-pay-${bill.id}'),
                label: l10n.billsPayAction,
                icon: OrrerySymbols.check_circle_rounded,
                background: colors.tint,
                foreground: colors.brand,
                onTap: onPay,
              ),
            ),
          Row(
            children: <Widget>[
              const Spacer(),
              OrreryIconButton(
                key: ValueKey<String>('bill-edit-${bill.id}'),
                icon: OrrerySymbols.edit_rounded,
                label: l10n.billsEditAction,
                size: 42,
                iconSize: 20,
                background: colors.soft,
                foreground: colors.muted,
                onTap: onEdit,
              ),
              const SizedBox(width: 8),
              OrreryIconButton(
                key: ValueKey<String>('bill-delete-${bill.id}'),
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

enum _BillFormError { none, name, amount, dueDay }

class _BillDialog extends StatefulWidget {
  const _BillDialog({
    required this.repository,
    required this.wallets,
    this.bill,
  });

  final LedgerRepository repository;
  final List<Wallet> wallets;
  final Bill? bill;

  @override
  State<_BillDialog> createState() => _BillDialogState();
}

class _BillDialogState extends State<_BillDialog> {
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late final TextEditingController _dueDay;
  String? _walletId;
  late int _reminderDays;
  late String _iconKey;
  _BillFormError _nameError = _BillFormError.none;
  _BillFormError _amountError = _BillFormError.none;
  _BillFormError _dueDayError = _BillFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final Bill? bill = widget.bill;
    _name = TextEditingController();
    _amount = TextEditingController();
    _dueDay = TextEditingController();
    _walletId = bill?.walletId;
    _reminderDays = bill?.reminderDays ?? 2;
    _iconKey = bill?.iconKey ?? 'receipt';
  }

  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    _prefilled = true;
    final Bill? bill = widget.bill;
    if (bill == null) return;
    _name.text = localizedSeedText(AppLocalizations.of(context), bill.name);
    _amount.text = Money.minorToEditableWhole(bill.amountMinor);
    _dueDay.text = '${bill.dueDay}';
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _dueDay.dispose();
    super.dispose();
  }

  int? get _parsedAmount {
    final String raw = _amount.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  int? get _parsedDueDay {
    final int? day = int.tryParse(_dueDay.text.trim());
    if (day == null || day < 1 || day > 31) return null;
    return day;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final int? amount = _parsedAmount;
    final int? dueDay = _parsedDueDay;
    final _BillFormError nameError = name.isEmpty
        ? _BillFormError.name
        : _BillFormError.none;
    final _BillFormError amountError = amount == null
        ? _BillFormError.amount
        : _BillFormError.none;
    final _BillFormError dueDayError = dueDay == null
        ? _BillFormError.dueDay
        : _BillFormError.none;
    if (nameError != _BillFormError.none ||
        amountError != _BillFormError.none ||
        dueDayError != _BillFormError.none) {
      setState(() {
        _nameError = nameError;
        _amountError = amountError;
        _dueDayError = dueDayError;
        _formError = false;
      });
      return;
    }
    // Keep seed keys seedable when unchanged so switching language still
    // localizes the sample bill.
    final Bill? existing = widget.bill;
    final String storedName =
        existing != null &&
            existing.name.startsWith('@seed:') &&
            name ==
                localizedSeedText(AppLocalizations.of(context), existing.name)
        ? existing.name
        : name;
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      if (existing == null) {
        await widget.repository.addBill(
          name: storedName,
          amountMinor: amount!,
          dueDay: dueDay!,
          walletId: _walletId,
          reminderDays: _reminderDays,
          iconKey: _iconKey,
        );
      } else {
        await widget.repository.updateBill(
          billId: existing.id,
          name: storedName,
          amountMinor: amount!,
          dueDay: dueDay!,
          walletId: _walletId,
          reminderDays: _reminderDays,
          iconKey: _iconKey,
        );
      }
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
    final bool editing = widget.bill != null;
    final List<int> reminders = <int>[0, 1, 2, 3, 7];
    return OrreryDialog(
      title: editing ? l10n.billsEditTitle : l10n.billsAddTitle,
      icon: OrrerySymbols.receipt_long_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('bill-save'),
          label: l10n.billsSave,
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
            fieldKey: const Key('bill-name-field'),
            label: l10n.billsNameLabel,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _BillFormError.name
                ? l10n.billsNameRequired
                : null,
            onChanged: (_) {
              if (_nameError != _BillFormError.none) {
                setState(() => _nameError = _BillFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _amount,
            fieldKey: const Key('bill-amount-field'),
            label: l10n.billsAmountLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _amountError == _BillFormError.amount
                ? l10n.billsAmountInvalid
                : null,
            onChanged: (_) {
              if (_amountError != _BillFormError.none) {
                setState(() => _amountError = _BillFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _dueDay,
            fieldKey: const Key('bill-day-field'),
            label: l10n.billsDueDayLabel,
            hint: '1-31',
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.done,
            errorText: _dueDayError == _BillFormError.dueDay
                ? l10n.billsDueDayInvalid
                : null,
            onChanged: (_) {
              if (_dueDayError != _BillFormError.none) {
                setState(() => _dueDayError = _BillFormError.none);
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.billsWalletLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              OrreryChoiceChip(
                key: const Key('bill-wallet-none'),
                label: l10n.billsNoWallet,
                selected: _walletId == null,
                onTap: () => setState(() => _walletId = null),
              ),
              for (final Wallet wallet in widget.wallets)
                OrreryChoiceChip(
                  key: ValueKey<String>('bill-wallet-${wallet.id}'),
                  label: localizedSeedText(l10n, wallet.name),
                  selected: _walletId == wallet.id,
                  onTap: () => setState(() => _walletId = wallet.id),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.billsReminderLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final int days in reminders)
                OrreryChoiceChip(
                  key: ValueKey<String>('bill-reminder-$days'),
                  label: days == 0
                      ? l10n.billsReminderSameDay
                      : l10n.billsReminderDays(days),
                  selected: _reminderDays == days,
                  onTap: () => setState(() => _reminderDays = days),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.billsRepeatLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.billsRepeatMonthly,
            style: OrreryTypography.bodySmall(colors.muted),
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

class _BillPaymentDialog extends StatefulWidget {
  const _BillPaymentDialog({
    required this.repository,
    required this.bill,
    required this.wallets,
    required this.month,
    required this.paidTotalMinor,
    required this.budgetLimitMinor,
  });

  final LedgerRepository repository;
  final Bill bill;
  final List<Wallet> wallets;
  final String month;
  final int paidTotalMinor;
  final int budgetLimitMinor;

  @override
  State<_BillPaymentDialog> createState() => _BillPaymentDialogState();
}

class _BillPaymentDialogState extends State<_BillPaymentDialog> {
  String? _walletId;
  String? _errorText;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.bill.walletId != null &&
        widget.wallets.any((Wallet w) => w.id == widget.bill.walletId)) {
      _walletId = widget.bill.walletId;
    } else if (widget.wallets.isNotEmpty) {
      _walletId = widget.wallets.first.id;
    }
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final String? walletId = _walletId;
    if (walletId == null) {
      setState(
        () => _errorText = AppLocalizations.of(context).billsWalletRequired,
      );
      return;
    }
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await widget.repository.recordBillPayment(
        billId: widget.bill.id,
        month: widget.month,
        walletIdOverride: walletId,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      final AppLocalizations l10n = AppLocalizations.of(context);
      setState(() {
        _busy = false;
        _errorText = ledgerErrorText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final String name = localizedSeedText(l10n, widget.bill.name);
    final int nextPaid = widget.paidTotalMinor + widget.bill.amountMinor;
    final int overAmount = nextPaid - widget.budgetLimitMinor;
    return OrreryDialog(
      title: l10n.billsPayConfirmTitle,
      icon: OrrerySymbols.check_circle_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('bill-pay-confirm'),
          label: l10n.billsPayConfirmAction,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _confirm,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(name, style: OrreryTypography.cardTitle(colors.ink)),
          const SizedBox(height: 4),
          Text(
            Money.format(widget.bill.amountMinor, languageCode),
            style: OrreryTypography.amountMedium(colors.ink),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.billsPayConfirmBody,
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.billsWalletLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          if (widget.wallets.isEmpty)
            Text(
              l10n.billsWalletRequired,
              style: OrreryTypography.bodySmall(colors.bad),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final Wallet wallet in widget.wallets)
                  OrreryChoiceChip(
                    key: ValueKey<String>('bill-pay-wallet-${wallet.id}'),
                    label: localizedSeedText(l10n, wallet.name),
                    selected: _walletId == wallet.id,
                    onTap: _busy
                        ? null
                        : () => setState(() => _walletId = wallet.id),
                  ),
              ],
            ),
          if (overAmount > 0) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.peach,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    OrrerySymbols.warning_amber_rounded,
                    size: 18,
                    color: colors.bad,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.billsOverBudgetNote(
                        Money.format(overAmount, languageCode),
                      ),
                      style: OrreryTypography.bodySmall(colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(_errorText!, style: OrreryTypography.labelSmall(colors.bad)),
          ],
        ],
      ),
    );
  }
}
