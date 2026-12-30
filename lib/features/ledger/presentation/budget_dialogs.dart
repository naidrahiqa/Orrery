import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ledger_repository.dart';
import '../domain/ledger_exceptions.dart';

enum _BudgetError { none, invalid, generic }

Future<void> showDailyBudgetDialog(
  BuildContext context, {
  required LedgerRepository repository,
  required int initialLimitMinor,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) => _DailyBudgetDialog(
      repository: repository,
      initialLimitMinor: initialLimitMinor,
    ),
  );
}

class _DailyBudgetDialog extends StatefulWidget {
  const _DailyBudgetDialog({
    required this.repository,
    required this.initialLimitMinor,
  });

  final LedgerRepository repository;
  final int initialLimitMinor;

  @override
  State<_DailyBudgetDialog> createState() => _DailyBudgetDialogState();
}

class _DailyBudgetDialogState extends State<_DailyBudgetDialog> {
  late final TextEditingController _controller;
  _BudgetError _error = _BudgetError.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialLimitMinor > 0
          ? Money.minorToEditableWhole(widget.initialLimitMinor)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _parsedMinor {
    final String raw = _controller.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final int? minor = _parsedMinor;
    if (minor == null) {
      setState(() => _error = _BudgetError.invalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = _BudgetError.none;
    });
    try {
      await widget.repository.setDailyLimit(minor);
      if (!mounted) return;
      Navigator.of(context).pop();
    } on LedgerException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _BudgetError.generic;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _BudgetError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final int? previewMinor = _parsedMinor;
    return OrreryDialog(
      title: l10n.homeBudgetSetTitle,
      icon: OrrerySymbols.savings_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
        ),
        OrreryPrimaryButton(
          label: l10n.actionSave,
          onPressed: _busy ? null : _save,
          busy: _busy,
          expanded: false,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.homeBudgetSetBody,
            style: OrreryTypography.bodySmall(context.colors.muted),
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _controller,
            fieldKey: const Key('daily-budget-field'),
            label: l10n.homeBudgetField,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            autofocus: true,
            errorText: _error == _BudgetError.invalid
                ? l10n.homeBudgetInvalid
                : _error == _BudgetError.generic
                ? l10n.errorGeneric
                : null,
            onChanged: (_) {
              if (_error != _BudgetError.none) {
                setState(() => _error = _BudgetError.none);
              } else {
                setState(() {});
              }
            },
            onSubmitted: (_) => unawaited(_save()),
          ),
          const SizedBox(height: 10),
          if (previewMinor != null)
            Text(
              Money.format(previewMinor, languageCode),
              style: OrreryTypography.amountMedium(context.colors.brand),
            ),
        ],
      ),
    );
  }
}

/// Read-only breakdown of the smart daily budget calculation. The edit
/// callback is invoked after this sheet closes.
class BudgetBreakdownSheet extends StatelessWidget {
  const BudgetBreakdownSheet({
    super.key,
    required this.dailyLimitMinor,
    required this.spentMinor,
    required this.reservedMinor,
    required this.availableMinor,
    required this.languageCode,
    required this.privacy,
    required this.onEdit,
  });

  final int dailyLimitMinor;
  final int spentMinor;
  final int reservedMinor;
  final int availableMinor;
  final String languageCode;
  final bool privacy;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    String amount(int minor) =>
        privacy ? l10n.amountMasked : Money.format(minor, languageCode);
    Widget row(String label, String value, {bool strong = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: strong
                    ? OrreryTypography.bodyStrong(colors.ink)
                    : OrreryTypography.body(colors.muted),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: strong
                    ? OrreryTypography.amountMedium(colors.brand)
                    : OrreryTypography.bodyStrong(colors.ink),
              ),
            ),
          ],
        ),
      );
    }

    return OrrerySheetFrame(
      title: l10n.budgetBreakdownTitle,
      onClose: () => Navigator.of(context).pop(),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          row(l10n.homeBudgetField, amount(dailyLimitMinor)),
          row(l10n.budgetSpentToday, amount(spentMinor)),
          row(l10n.budgetReserved, amount(reservedMinor)),
          Divider(color: colors.outline, height: 20),
          row(l10n.budgetAvailable, amount(availableMinor), strong: true),
          const SizedBox(height: 14),
          OrreryPrimaryButton(
            label: l10n.budgetEdit,
            icon: OrrerySymbols.edit_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              onEdit();
            },
          ),
        ],
      ),
    );
  }
}

/// Small bottom sheet shown for features that are intentionally deferred to a
/// later migration phase. Honest copy, no fake success.
Future<void> showUnavailableSheet(
  BuildContext context, {
  required String title,
  required String body,
}) {
  return showOrrerySheet<void>(
    context: context,
    builder: (BuildContext sheetContext) {
      final AppLocalizations l10n = AppLocalizations.of(sheetContext);
      return OrrerySheetFrame(
        title: title,
        onClose: () => Navigator.of(sheetContext).pop(),
        closeLabel: l10n.actionClose,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(body, style: OrreryTypography.body(sheetContext.colors.muted)),
            const SizedBox(height: 18),
            OrreryPrimaryButton(
              label: l10n.actionDone,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      );
    },
  );
}
