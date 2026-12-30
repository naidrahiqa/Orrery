import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../l10n/app_localizations.dart';
import '../data/ledger_repository.dart';
import '../domain/ledger_exceptions.dart';
import '../domain/ledger_math.dart';
import 'ledger_labels.dart';

enum _WalletError {
  none,
  nameRequired,
  openingInvalid,
  openingTooLarge,
  generic,
}

Future<bool> showAddWalletDialog(
  BuildContext context, {
  required LedgerRepository repository,
  required int walletCount,
}) async {
  final bool? added = await showDialog<bool>(
    context: context,
    barrierColor: context.colors.scrim,
    builder: (BuildContext dialogContext) =>
        _AddWalletDialog(repository: repository, walletCount: walletCount),
  );
  return added ?? false;
}

class _AddWalletDialog extends StatefulWidget {
  const _AddWalletDialog({required this.repository, required this.walletCount});

  final LedgerRepository repository;
  final int walletCount;

  @override
  State<_AddWalletDialog> createState() => _AddWalletDialogState();
}

class _AddWalletDialogState extends State<_AddWalletDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _opening = TextEditingController();
  String _type = 'bank';
  late String _colorKey;
  _WalletError _nameError = _WalletError.none;
  _WalletError _openingError = _WalletError.none;
  _WalletError _formError = _WalletError.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _colorKey = walletColorKeys[widget.walletCount % walletColorKeys.length];
  }

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    super.dispose();
  }

  int? _parseOpening() {
    final String raw = _opening.text.trim();
    if (raw.isEmpty) return 0;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String name = _name.text.trim();
    final String rawOpening = _opening.text.trim();
    final int? opening = _parseOpening();
    _WalletError nameError = _WalletError.none;
    _WalletError openingError = _WalletError.none;
    if (name.isEmpty) nameError = _WalletError.nameRequired;
    if (opening == null) {
      openingError = rawOpening.isNotEmpty && rawOpening.length > 12
          ? _WalletError.openingTooLarge
          : _WalletError.openingInvalid;
    }
    if (nameError != _WalletError.none || openingError != _WalletError.none) {
      setState(() {
        _nameError = nameError;
        _openingError = openingError;
        _formError = _WalletError.none;
      });
      return;
    }
    setState(() {
      _busy = true;
      _nameError = _WalletError.none;
      _openingError = _WalletError.none;
      _formError = _WalletError.none;
    });
    try {
      await widget.repository.addWallet(
        name: name,
        openingMinor: opening!,
        type: _type,
        colorKey: _colorKey,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on LedgerException {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = _WalletError.generic;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = _WalletError.generic;
      });
    }
  }

  String _colorLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'ocean':
        return l10n.walletColorOcean;
      case 'forest':
        return l10n.walletColorForest;
      case 'sunset':
        return l10n.walletColorSunset;
      case 'violet':
      default:
        return l10n.walletColorViolet;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final int? previewOpening = _parseOpening();
    final String? formError = _formError == _WalletError.generic
        ? l10n.errorGeneric
        : null;
    return OrreryDialog(
      title: l10n.financeAddWallet,
      icon: OrrerySymbols.account_balance_wallet_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          label: l10n.actionSave,
          onPressed: _busy ? null : _save,
          busy: _busy,
          expanded: false,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          OrreryTextField(
            controller: _name,
            fieldKey: const Key('wallet-name-field'),
            label: l10n.financeWalletName,
            hint: l10n.composerTitleHint,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _nameError == _WalletError.nameRequired
                ? l10n.financeWalletNameRequired
                : null,
            onChanged: (_) {
              if (_nameError != _WalletError.none ||
                  _formError != _WalletError.none) {
                setState(() {
                  _nameError = _WalletError.none;
                  _formError = _WalletError.none;
                });
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _opening,
            fieldKey: const Key('wallet-opening-field'),
            label: l10n.financeWalletOpening,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.done,
            errorText: _openingError == _WalletError.openingInvalid
                ? l10n.financeWalletOpeningInvalid
                : _openingError == _WalletError.openingTooLarge
                ? l10n.financeWalletOpeningTooLarge
                : null,
            onChanged: (_) => setState(() {
              _openingError = _WalletError.none;
              _formError = _WalletError.none;
            }),
            onSubmitted: (_) => unawaited(_save()),
          ),
          if (previewOpening != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              Money.format(previewOpening, languageCode),
              style: OrreryTypography.amountSmall(colors.brand),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.financeWalletType,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String type in walletTypes)
                OrreryChoiceChip(
                  label: walletTypeLabel(l10n, type),
                  selected: _type == type,
                  onTap: () => setState(() => _type = type),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.walletColorLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final String key in walletColorKeys)
                _ColorSwatch(
                  color: colors.walletColor(key),
                  label: _colorLabel(l10n, key),
                  selected: _colorKey == key,
                  onTap: () => setState(() => _colorKey = key),
                ),
            ],
          ),
          if (formError != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(formError, style: OrreryTypography.labelSmall(colors.bad)),
          ],
        ],
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.fast),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? colors.ink : colors.surface,
                width: selected ? 3 : 2,
              ),
            ),
            child: selected
                ? Icon(
                    OrrerySymbols.check_rounded,
                    color: colors.onWallet,
                    size: 20,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
