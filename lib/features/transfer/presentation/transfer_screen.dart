import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_haptics.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_keypad.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/ledger_repository.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_exceptions.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

enum _TransferError {
  amountRequired,
  amountTooLarge,
  sameWallet,
  insufficient,
  generic,
}

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key});

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  final TextEditingController _note = TextEditingController();
  final ScrollController _scroll = ScrollController();

  String _digits = '';
  String? _fromId;
  String? _toId;
  _TransferError? _amountError;
  _TransferError? _formError;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    _scroll.dispose();
    super.dispose();
  }

  int get _amountMinor {
    if (_digits.isEmpty) return 0;
    return Money.wholeDigitsToMinor(_digits) ?? 0;
  }

  void _appendKey(String token) {
    if (_saving) return;
    String next = _digits + token;
    next = next.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (next.isEmpty) next = '0';
    if (next.length > Money.maxWholeDigits) {
      setState(() => _amountError = _TransferError.amountTooLarge);
      return;
    }
    setState(() {
      _digits = next;
      _amountError = null;
      _formError = null;
    });
  }

  void _deleteKey() {
    if (_saving) return;
    if (_digits.isEmpty) return;
    setState(() {
      _digits = _digits.substring(0, _digits.length - 1);
      _amountError = null;
      _formError = null;
    });
  }

  void _scrollTop() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: OrreryMotion.of(context, OrreryMotion.normal),
      curve: OrreryMotion.enterCurve,
    );
  }

  void _swap() {
    if (_saving) return;
    setState(() {
      final String? previousFrom = _fromId;
      _fromId = _toId;
      _toId = previousFrom;
      _formError = null;
    });
  }

  Future<void> _pickWallet({
    required BuildContext context,
    required AppLocalizations l10n,
    required List<Wallet> wallets,
    required bool from,
  }) async {
    final String? picked = await showOrrerySheet<String>(
      context: context,
      builder: (BuildContext sheetContext) {
        return OrrerySheetFrame(
          title: from ? l10n.transferFromLabel : l10n.transferToLabel,
          onClose: () => Navigator.of(sheetContext).pop(),
          closeLabel: l10n.actionClose,
          child: OrreryOptionList<String>(
            selected: (from ? _fromId : _toId) ?? '',
            onChanged: (String value) => Navigator.of(sheetContext).pop(value),
            options: <OrreryOption<String>>[
              for (final Wallet wallet in wallets)
                OrreryOption<String>(
                  value: wallet.id,
                  key: ValueKey<String>('transfer-wallet-${wallet.id}'),
                  label: localizedSeedText(l10n, wallet.name),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (from) {
        if (picked == _toId && _fromId != null && _fromId != picked) {
          _toId = _fromId;
        }
        _fromId = picked;
      } else {
        if (picked == _fromId && _toId != null && _toId != picked) {
          _fromId = _toId;
        }
        _toId = picked;
      }
      _formError = null;
    });
  }

  String? _messageFor(AppLocalizations l10n, _TransferError? error) {
    switch (error) {
      case null:
        return null;
      case _TransferError.amountRequired:
        return l10n.composerAmountRequired;
      case _TransferError.amountTooLarge:
        return l10n.composerAmountTooLarge;
      case _TransferError.sameWallet:
        return l10n.transferSameWallet;
      case _TransferError.insufficient:
        return l10n.transferInsufficient;
      case _TransferError.generic:
        return l10n.errorGeneric;
    }
  }

  Future<void> _onSave({
    required AppLocalizations l10n,
    required LedgerSnapshot snapshot,
  }) async {
    if (_saving) return;
    final int amountMinor = _amountMinor;
    final String? fromId = _fromId;
    final String? toId = _toId;

    _TransferError? amountError;
    _TransferError? formError;
    if (_digits.isEmpty || amountMinor <= 0) {
      amountError = _TransferError.amountRequired;
    } else if (!Money.isValidMinor(amountMinor)) {
      amountError = _TransferError.amountTooLarge;
    }
    if (fromId == null || toId == null) {
      formError = _TransferError.generic;
    } else if (fromId == toId) {
      formError = _TransferError.sameWallet;
    }
    if (amountError != null || formError != null) {
      setState(() {
        _amountError = amountError;
        _formError = formError;
      });
      _scrollTop();
      return;
    }

    setState(() {
      _saving = true;
      _amountError = null;
      _formError = null;
    });

    final LedgerRepository repository = ref.read(
      activeLedgerRepositoryProvider,
    );
    try {
      final String entryId = await repository.recordTransfer(
        fromWalletId: fromId!,
        toWalletId: toId!,
        amountMinor: amountMinor,
        occurredAt: ref.read(clockProvider)(),
        note: _note.text.trim(),
      );
      if (!mounted) return;
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
        context,
      );
      final EdgeInsets margin = EdgeInsets.fromLTRB(
        16,
        0,
        16,
        OrreryLayout.bottomClearance(context),
      );

      Future<void> undo() async {
        try {
          await repository.voidEntry(entryId);
          if (messenger != null && messenger.mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 2),
                  margin: margin,
                  content: Text(l10n.composerUndone),
                ),
              );
          }
        } on Object {
          if (messenger != null && messenger.mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  duration: const Duration(seconds: 3),
                  margin: margin,
                  content: Text(l10n.errorGeneric),
                ),
              );
          }
        }
      }

      showOrrerySnackBar(
        context,
        l10n.transferSaved,
        actionLabel: l10n.actionUndo,
        onAction: () => unawaited(undo()),
        messenger: messenger,
        duration: const Duration(seconds: 5),
      );
      unawaited(OrreryHaptics.light());
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/finance');
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (error is InsufficientFundsException) {
          _formError = _TransferError.insufficient;
          _amountError = null;
        } else {
          _formError = _TransferError.generic;
        }
      });
      _scrollTop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );

    return Scaffold(
      backgroundColor: colors.bg,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: ledger.when(
          loading: () => Column(
            children: <Widget>[
              _buildHeader(context, l10n, colors),
              const Expanded(child: Center(child: CircularProgressIndicator())),
            ],
          ),
          error: (Object error, StackTrace stack) => Column(
            children: <Widget>[
              _buildHeader(context, l10n, colors),
              Expanded(
                child: Center(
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
              ),
            ],
          ),
          data: (LedgerSnapshot snapshot) {
            final List<Wallet> wallets = snapshot.wallets;
            if (wallets.isEmpty) {
              return Column(
                children: <Widget>[
                  _buildHeader(context, l10n, colors),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: OrreryEmptyState(
                            icon: OrrerySymbols.account_balance_wallet_rounded,
                            title: l10n.composerNoWalletTitle,
                            body: l10n.composerNoWalletBody,
                            actionLabel: l10n.composerGoToFinance,
                            onAction: () => context.go('/finance'),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            if (_fromId == null ||
                !wallets.any((Wallet w) => w.id == _fromId)) {
              _fromId = wallets.first.id;
            }
            if (_toId == null || !wallets.any((Wallet w) => w.id == _toId)) {
              _toId = wallets.length > 1 ? wallets[1].id : wallets.first.id;
            }
            final Wallet fromWallet = snapshot.walletById(_fromId)!;
            final Wallet toWallet = snapshot.walletById(_toId)!;
            final String languageCode = Localizations.localeOf(context)
                .languageCode;
            final String formattedAmount = Money.format(
              _amountMinor,
              languageCode,
            );
            final String formattedFromBalance = privacy
                ? l10n.amountMasked
                : Money.format(
                    snapshot.balanceOfWallet(fromWallet.id),
                    languageCode,
                  );
            final String formattedToBalance = privacy
                ? l10n.amountMasked
                : Money.format(
                    snapshot.balanceOfWallet(toWallet.id),
                    languageCode,
                  );
            final double factor =
                MediaQuery.textScalerOf(context).scale(14) / 14;
            final bool keyboardOpen =
                MediaQuery.viewInsetsOf(context).bottom > 0;

            return Column(
              children: <Widget>[
                _buildHeader(context, l10n, colors),
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double maxKeyForScreen =
                              ((constraints.maxHeight * 0.4) - 18) / 4;
                          double idealKey =
                              48 + (factor.clamp(1.0, 1.6) - 1) * 20;
                          if (idealKey > maxKeyForScreen) {
                            idealKey = maxKeyForScreen;
                          }
                          if (idealKey < 34) idealKey = 34;

                          final Widget fields = Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: SingleChildScrollView(
                                controller: _scroll,
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  10,
                                  20,
                                  14,
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Text(
                                      l10n.composerAmountLabel,
                                      textAlign: TextAlign.center,
                                      style: OrreryTypography.labelSmall(
                                        colors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        formattedAmount,
                                        style: OrreryTypography.composerAmount(
                                          _amountError ==
                                                  _TransferError.amountRequired
                                              ? colors.bad
                                              : colors.ink,
                                        ),
                                      ),
                                    ),
                                    if (_amountError != null) ...<Widget>[
                                      const SizedBox(height: 4),
                                      Text(
                                        _messageFor(l10n, _amountError) ?? '',
                                        textAlign: TextAlign.center,
                                        style: OrreryTypography.labelSmall(
                                          colors.bad,
                                        ),
                                      ),
                                    ],
                                    if (_formError != null) ...<Widget>[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: colors.badSoft,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Icon(
                                              OrrerySymbols
                                                  .error_outline_rounded,
                                              size: 18,
                                              color: colors.bad,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _messageFor(l10n, _formError) ??
                                                    '',
                                                style:
                                                    OrreryTypography.bodySmall(
                                                      colors.bad,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 14),
                                    _WalletSelector(
                                      key: const Key('transfer-from'),
                                      label: l10n.transferFromLabel,
                                      walletName: localizedSeedText(
                                        l10n,
                                        fromWallet.name,
                                      ),
                                      balanceText: formattedFromBalance,
                                      icon: OrrerySymbols.north_east_rounded,
                                      accent: colors.bad,
                                      accentBackground: colors.peach,
                                      onTap: () => _pickWallet(
                                        context: context,
                                        l10n: l10n,
                                        wallets: wallets,
                                        from: true,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          const Expanded(
                                            child: Divider(height: 1),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            child: OrreryIconButton(
                                              key: const Key('transfer-swap'),
                                              icon: OrrerySymbols
                                                  .swap_vert_rounded,
                                              label: l10n.transferSwap,
                                              size: 42,
                                              iconSize: 20,
                                              background: colors.soft,
                                              onTap: _swap,
                                            ),
                                          ),
                                          const Expanded(
                                            child: Divider(height: 1),
                                          ),
                                        ],
                                      ),
                                    ),
                                    _WalletSelector(
                                      key: const Key('transfer-to'),
                                      label: l10n.transferToLabel,
                                      walletName: localizedSeedText(
                                        l10n,
                                        toWallet.name,
                                      ),
                                      balanceText: formattedToBalance,
                                      icon: OrrerySymbols.south_west_rounded,
                                      accent: colors.good,
                                      accentBackground: colors.mint,
                                      onTap: () => _pickWallet(
                                        context: context,
                                        l10n: l10n,
                                        wallets: wallets,
                                        from: false,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    OrreryTextField(
                                      controller: _note,
                                      fieldKey: const Key(
                                        'transfer-note-field',
                                      ),
                                      label: l10n.transferNoteLabel,
                                      hint: l10n.transferNoteHint,
                                      maxLines: 2,
                                      minLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );

                          final Widget saveArea = Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  10,
                                  20,
                                  10,
                                ),
                                child: OrreryPrimaryButton(
                                  key: const Key('transfer-save'),
                                  label: l10n.transferSave,
                                  icon: OrrerySymbols.check_rounded,
                                  busy: _saving,
                                  onPressed: _saving
                                      ? null
                                      : () => _onSave(
                                          l10n: l10n,
                                          snapshot: snapshot,
                                        ),
                                ),
                              ),
                            ),
                          );

                          if (keyboardOpen) {
                            return Column(
                              children: <Widget>[
                                Expanded(child: fields),
                                saveArea,
                              ],
                            );
                          }

                          return Column(
                            children: <Widget>[
                              Expanded(child: fields),
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 600,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: colors.surface,
                                      borderRadius: BorderRadius.circular(28),
                                      border: Border.all(color: colors.outline),
                                    ),
                                    child: OrreryKeypad(
                                      keyHeight: idealKey,
                                      onKey: _appendKey,
                                      onDelete: _deleteKey,
                                      deleteLabel: l10n.composerKeyDelete,
                                    ),
                                  ),
                                ),
                              ),
                              saveArea,
                            ],
                          );
                        },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    OrreryColors colors,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          OrreryIconButton(
            key: const Key('transfer-back'),
            icon: OrrerySymbols.close_rounded,
            label: l10n.actionBack,
            onTap: _saving ? null : () => context.pop(),
            enabled: !_saving,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.transferTitle,
              style: OrreryTypography.sectionTitle(colors.ink)
                  .copyWith(fontSize: 22, letterSpacing: -0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletSelector extends StatelessWidget {
  const _WalletSelector({
    super.key,
    required this.label,
    required this.walletName,
    required this.balanceText,
    required this.icon,
    required this.accent,
    required this.accentBackground,
    required this.onTap,
  });

  final String label;
  final String walletName;
  final String balanceText;
  final IconData icon;
  final Color accent;
  final Color accentBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(label, style: OrreryTypography.labelSmall(colors.muted)),
        ),
        OrreryPressable(
          onTap: onTap,
          semanticLabel: '$label, $walletName',
          pressedScale: 0.99,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outline),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        walletName,
                        style: OrreryTypography.cardTitle(colors.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        balanceText,
                        style: OrreryTypography.labelSmall(colors.muted),
                      ),
                    ],
                  ),
                ),
                Icon(OrrerySymbols.expand_more_rounded, color: colors.muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
