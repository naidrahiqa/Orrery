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

class TradingJournalScreen extends ConsumerWidget {
  const TradingJournalScreen({super.key});

  Future<void> _addTrade(BuildContext context, WidgetRef ref) async {
    final bool added =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _TradeDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
          ),
        ) ??
        false;
    if (added && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.planSavedToast);
    }
  }

  Future<void> _closeTrade(
    BuildContext context,
    WidgetRef ref,
    Trade trade,
  ) async {
    final bool closed =
        await showDialog<bool>(
          context: context,
          barrierColor: context.colors.scrim,
          builder: (BuildContext dialogContext) => _CloseTradeDialog(
            repository: ref.read(activeLedgerRepositoryProvider),
            trade: trade,
          ),
        ) ??
        false;
    if (closed && context.mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(context, l10n.tradingClosedToast);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Trade trade) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showPlanDeleteConfirm(
      context,
      name: trade.symbol,
    );
    if (!confirmed) return;
    try {
      await ref.read(activeLedgerRepositoryProvider).deleteTrade(trade.id);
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
      title: l10n.tradingTitle,
      backKey: const Key('trading-back'),
      addKey: const Key('trading-add'),
      addLabel: l10n.actionAdd,
      onAdd: () => unawaited(_addTrade(context, ref)),
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final List<Trade> trades = snapshot.trades;
        final int realized = realizedTradePnlMinor(trades);
        final ({int wins, int losses, int closed, int open}) stats = tradeStats(
          trades,
        );
        final String winRate = stats.closed == 0
            ? '-'
            : l10n.tradingWinRateValue(
                (stats.wins * 100 / stats.closed).round(),
              );

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            Container(
              key: const Key('trading-summary'),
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
                        l10n.tradingRealizedPnl,
                        style: OrreryTypography.label(colors.heroMuted),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          privacy
                              ? l10n.amountMasked
                              : Money.format(
                                  realized,
                                  languageCode,
                                  showPlus: true,
                                ),
                          style: OrreryTypography.heroAmount(colors.onHero),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          _TradeSummaryChip(
                            label: l10n.tradingWinRate,
                            value: winRate,
                          ),
                          _TradeSummaryChip(
                            label: l10n.tradingOpenTrades,
                            value: '${stats.open}',
                          ),
                          _TradeSummaryChip(
                            label: l10n.tradingClosedTrades,
                            value: '${stats.closed}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (trades.isEmpty)
              OrreryEmptyState(
                icon: OrrerySymbols.menu_book_rounded,
                title: l10n.tradingEmptyTitle,
                body: l10n.tradingEmptyBody,
                actionLabel: l10n.tradingAddTitle,
                onAction: () => unawaited(_addTrade(context, ref)),
              )
            else
              for (final Trade trade in trades)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TradeCard(
                    trade: trade,
                    languageCode: languageCode,
                    privacy: privacy,
                    l10n: l10n,
                    onClose: () => unawaited(_closeTrade(context, ref, trade)),
                    onDelete: () => unawaited(_delete(context, ref, trade)),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _TradeSummaryChip extends StatelessWidget {
  const _TradeSummaryChip({required this.label, required this.value});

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

class _TradeCard extends StatelessWidget {
  const _TradeCard({
    required this.trade,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
    required this.onClose,
    required this.onDelete,
  });

  final Trade trade;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;
  final VoidCallback onClose;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final bool isLong = trade.direction == tradeDirectionLong;
    final int? pnl = tradePnlOf(trade);
    final bool closed = pnl != null;
    final int? exit = trade.exitPriceMinor;
    final String entrySummary = l10n.tradingEntrySummary(
      '${trade.quantity}',
      Money.format(trade.entryPriceMinor, languageCode),
    );
    final bool stacked = planStackedLayout(context);
    final Widget statusBadge = OrreryBadge(
      label: closed ? l10n.tradingClosedBadge : l10n.tradingOpenBadge,
      background: closed ? colors.soft : colors.tint,
      foreground: closed ? colors.muted : colors.brand,
    );
    final Widget pnlText = Text(
      privacy
          ? l10n.amountHidden
          : closed
          ? Money.format(pnl, languageCode, showPlus: true)
          : l10n.tradingNotClosed,
      style: closed
          ? OrreryTypography.amountSmall(
              privacy
                  ? colors.muted
                  : pnl > 0
                  ? colors.good
                  : pnl < 0
                  ? colors.bad
                  : colors.ink,
            )
          : OrreryTypography.labelSmall(colors.muted),
    );

    return OrreryCard(
      key: ValueKey<String>('trade-card-${trade.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              PlanIconBadge(
                icon: isLong
                    ? OrrerySymbols.trending_up_rounded
                    : OrrerySymbols.trending_down_rounded,
                background: isLong ? colors.mint : colors.peach,
                foreground: isLong ? colors.good : colors.bad,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          trade.symbol,
                          style: OrreryTypography.cardTitle(colors.ink),
                        ),
                        OrreryBadge(
                          label: tradeDirectionLabel(l10n, trade.direction),
                          background: colors.soft,
                          foreground: colors.ink,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entrySummary,
                      style: OrreryTypography.bodySmall(colors.muted),
                    ),
                    if (exit != null) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        l10n.tradingExitSummary(
                          Money.format(exit, languageCode),
                        ),
                        style: OrreryTypography.bodySmall(colors.muted),
                      ),
                    ],
                    if (trade.note.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        trade.note.trim(),
                        style: OrreryTypography.caption(colors.muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (!stacked) ...<Widget>[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    statusBadge,
                    const SizedBox(height: 8),
                    pnlText,
                  ],
                ),
              ],
            ],
          ),
          if (stacked) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[statusBadge, pnlText],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              if (!closed)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OrreryPill(
                      key: ValueKey<String>('trade-close-${trade.id}'),
                      label: l10n.tradingCloseAction,
                      icon: OrrerySymbols.flag_rounded,
                      background: colors.tint,
                      foreground: colors.brand,
                      onTap: onClose,
                    ),
                  ),
                )
              else
                const Spacer(),
              OrreryIconButton(
                key: ValueKey<String>('trade-delete-${trade.id}'),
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

enum _TradeFormError { none, symbol, quantity, entry, fee }

class _TradeDialog extends StatefulWidget {
  const _TradeDialog({required this.repository});

  final LedgerRepository repository;

  @override
  State<_TradeDialog> createState() => _TradeDialogState();
}

class _TradeDialogState extends State<_TradeDialog> {
  final TextEditingController _symbol = TextEditingController();
  final TextEditingController _quantity = TextEditingController();
  final TextEditingController _entry = TextEditingController();
  final TextEditingController _fee = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String _direction = tradeDirectionLong;
  _TradeFormError _symbolError = _TradeFormError.none;
  _TradeFormError _quantityError = _TradeFormError.none;
  _TradeFormError _entryError = _TradeFormError.none;
  _TradeFormError _feeError = _TradeFormError.none;
  bool _formError = false;
  bool _busy = false;

  @override
  void dispose() {
    _symbol.dispose();
    _quantity.dispose();
    _entry.dispose();
    _fee.dispose();
    _note.dispose();
    super.dispose();
  }

  int? _parsePositivePrice(TextEditingController controller) {
    final String raw = controller.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  Future<void> _save() async {
    if (_busy) return;
    final String symbol = _symbol.text.trim();
    final int? qty = int.tryParse(_quantity.text.trim());
    final int? entry = _parsePositivePrice(_entry);
    final String rawFee = _fee.text.trim();
    int? fee = 0;
    if (rawFee.isNotEmpty) {
      fee = Money.wholeDigitsToMinor(rawFee);
    }
    _TradeFormError symbolError = _TradeFormError.none;
    _TradeFormError quantityError = _TradeFormError.none;
    _TradeFormError entryError = _TradeFormError.none;
    _TradeFormError feeError = _TradeFormError.none;
    if (symbol.isEmpty) symbolError = _TradeFormError.symbol;
    if (qty == null || qty <= 0 || qty > 1000000000) {
      quantityError = _TradeFormError.quantity;
    }
    if (entry == null) entryError = _TradeFormError.entry;
    if (fee == null) feeError = _TradeFormError.fee;
    if (symbolError != _TradeFormError.none ||
        quantityError != _TradeFormError.none ||
        entryError != _TradeFormError.none ||
        feeError != _TradeFormError.none) {
      setState(() {
        _symbolError = symbolError;
        _quantityError = quantityError;
        _entryError = entryError;
        _feeError = feeError;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _formError = false;
    });
    try {
      await widget.repository.addTrade(
        symbol: symbol,
        direction: _direction,
        quantity: qty!,
        entryPriceMinor: entry!,
        feeMinor: fee!,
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
      title: l10n.tradingAddTitle,
      icon: OrrerySymbols.menu_book_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('trade-save'),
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
            controller: _symbol,
            fieldKey: const Key('trade-symbol-field'),
            label: l10n.tradingSymbolLabel,
            hint: l10n.tradingSymbolHint,
            autofocus: true,
            textInputAction: TextInputAction.next,
            errorText: _symbolError == _TradeFormError.symbol
                ? l10n.tradingSymbolRequired
                : null,
            onChanged: (_) {
              if (_symbolError != _TradeFormError.none) {
                setState(() => _symbolError = _TradeFormError.none);
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.tradingDirectionLabel,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final String direction in tradeDirections)
                OrreryChoiceChip(
                  key: ValueKey<String>('trade-direction-$direction'),
                  label: tradeDirectionLabel(l10n, direction),
                  selected: _direction == direction,
                  onTap: () => setState(() => _direction = direction),
                ),
            ],
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _quantity,
            fieldKey: const Key('trade-qty-field'),
            label: l10n.tradingQuantityLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _quantityError == _TradeFormError.quantity
                ? l10n.tradingQuantityInvalid
                : null,
            onChanged: (_) {
              if (_quantityError != _TradeFormError.none) {
                setState(() => _quantityError = _TradeFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _entry,
            fieldKey: const Key('trade-entry-field'),
            label: l10n.tradingEntryLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _entryError == _TradeFormError.entry
                ? l10n.tradingInvalidPrice
                : null,
            onChanged: (_) {
              if (_entryError != _TradeFormError.none) {
                setState(() => _entryError = _TradeFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _fee,
            fieldKey: const Key('trade-fee-field'),
            label: l10n.tradingFeeLabel,
            hint: l10n.planOptionalHint,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _feeError == _TradeFormError.fee
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) {
              if (_feeError != _TradeFormError.none) {
                setState(() => _feeError = _TradeFormError.none);
              }
            },
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _note,
            fieldKey: const Key('trade-note-field'),
            label: l10n.tradingNoteLabel,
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

enum _CloseError { none, exitInvalid, feeInvalid, generic }

class _CloseTradeDialog extends StatefulWidget {
  const _CloseTradeDialog({required this.repository, required this.trade});

  final LedgerRepository repository;
  final Trade trade;

  @override
  State<_CloseTradeDialog> createState() => _CloseTradeDialogState();
}

class _CloseTradeDialogState extends State<_CloseTradeDialog> {
  final TextEditingController _exit = TextEditingController();
  late final TextEditingController _fee;
  _CloseError _error = _CloseError.none;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _fee = TextEditingController(
      text: widget.trade.feeMinor > 0
          ? Money.minorToEditableWhole(widget.trade.feeMinor)
          : '',
    );
  }

  @override
  void dispose() {
    _exit.dispose();
    _fee.dispose();
    super.dispose();
  }

  int? get _exitMinor {
    final String raw = _exit.text.trim();
    if (raw.isEmpty) return null;
    final int? minor = Money.wholeDigitsToMinor(raw);
    if (minor == null || minor <= 0) return null;
    return minor;
  }

  int? get _feeMinor {
    final String raw = _fee.text.trim();
    if (raw.isEmpty) return 0;
    return Money.wholeDigitsToMinor(raw);
  }

  int? get _previewPnl {
    final int? exit = _exitMinor;
    final int? fee = _feeMinor;
    if (exit == null || fee == null) return null;
    try {
      return tradePnlMinor(
        direction: widget.trade.direction,
        quantity: widget.trade.quantity,
        entryPriceMinor: widget.trade.entryPriceMinor,
        exitPriceMinor: exit,
        feeMinor: fee,
      );
    } on InvalidLedgerInputException {
      return null;
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    final int? exit = _exitMinor;
    final int? fee = _feeMinor;
    if (exit == null) {
      setState(() => _error = _CloseError.exitInvalid);
      return;
    }
    if (fee == null) {
      setState(() => _error = _CloseError.feeInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = _CloseError.none;
    });
    try {
      await widget.repository.closeTrade(
        tradeId: widget.trade.id,
        exitPriceMinor: exit,
        feeMinor: fee,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _CloseError.generic;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final int? pnl = _previewPnl;
    return OrreryDialog(
      title: l10n.tradingCloseTitle(widget.trade.symbol),
      icon: OrrerySymbols.flag_rounded,
      actions: <Widget>[
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
        ),
        OrreryPrimaryButton(
          key: const Key('trade-close-save'),
          label: l10n.actionSave,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.tradingEntrySummary(
              '${widget.trade.quantity}',
              Money.format(widget.trade.entryPriceMinor, languageCode),
            ),
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _exit,
            fieldKey: const Key('trade-exit-field'),
            label: l10n.tradingExitLabel,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            autofocus: true,
            errorText: _error == _CloseError.exitInvalid
                ? l10n.tradingInvalidPrice
                : _error == _CloseError.generic
                ? l10n.errorGeneric
                : null,
            onChanged: (_) => setState(() => _error = _CloseError.none),
          ),
          const SizedBox(height: 12),
          OrreryTextField(
            controller: _fee,
            fieldKey: const Key('trade-fee-edit-field'),
            label: l10n.tradingFeeLabel,
            hint: l10n.planOptionalHint,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            errorText: _error == _CloseError.feeInvalid
                ? l10n.planInvalidAmount
                : null,
            onChanged: (_) => setState(() => _error = _CloseError.none),
            onSubmitted: (_) => unawaited(_save()),
          ),
          if (pnl != null) ...<Widget>[
            const SizedBox(height: 10),
            PlanPreviewAmount(
              minorUnits: pnl,
              languageCode: languageCode,
              showPlus: true,
            ),
          ],
        ],
      ),
    );
  }
}
