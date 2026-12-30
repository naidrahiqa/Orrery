import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../application/ledger_providers.dart';
import '../data/orrery_database.dart';
import '../domain/ledger_exceptions.dart';
import '../domain/ledger_math.dart';
import '../domain/ledger_snapshot.dart';
import 'ledger_labels.dart';

class EntryDetailScreen extends ConsumerWidget {
  const EntryDetailScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: ledger.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace s) => _MessageView(
            message: l10n.ledgerLoadError,
            actionLabel: l10n.actionRetry,
            onAction: () => ref.invalidate(ledgerProvider),
          ),
          data: (LedgerSnapshot snapshot) {
            final Entry? entry = snapshot.entryById(entryId);
            if (entry == null) {
              return _MessageView(
                message: l10n.errorEntryNotFound,
                actionLabel: l10n.actionBack,
                onAction: () => context.pop(),
              );
            }
            return _EntryDetailBody(
              snapshot: snapshot,
              entry: entry,
              languageCode: languageCode,
              privacy: privacy,
            );
          },
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: OrreryTypography.body(colors.muted),
            ),
            const SizedBox(height: 16),
            OrreryPrimaryButton(
              label: actionLabel,
              onPressed: onAction,
              expanded: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryDetailBody extends ConsumerStatefulWidget {
  const _EntryDetailBody({
    required this.snapshot,
    required this.entry,
    required this.languageCode,
    required this.privacy,
  });

  final LedgerSnapshot snapshot;
  final Entry entry;
  final String languageCode;
  final bool privacy;

  @override
  ConsumerState<_EntryDetailBody> createState() => _EntryDetailBodyState();
}

class _EntryDetailBodyState extends ConsumerState<_EntryDetailBody> {
  bool _busy = false;

  Future<void> _void() async {
    if (_busy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirm = await showDialog<bool>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => OrreryDialog(
        title: l10n.entryVoidConfirmTitle,
        icon: OrrerySymbols.block_rounded,
        actions: <Widget>[
          OrreryGhostButton(
            label: l10n.actionCancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          OrreryPrimaryButton(
            label: l10n.entryVoidConfirmYes,
            expanded: false,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
        child: Text(
          l10n.entryVoidConfirmBody,
          style: OrreryTypography.bodySmall(dialogContext.colors.muted),
        ),
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(activeLedgerRepositoryProvider).voidEntry(widget.entry.id);
      if (!mounted) return;
      setState(() => _busy = false);
      showOrrerySnackBar(context, l10n.entryVoided, aboveNav: false);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      final String message = error is LinkedEntryException
          ? l10n.entryVoidBlocked
          : ledgerErrorText(l10n, error);
      showOrrerySnackBar(context, message, aboveNav: false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(activeLedgerRepositoryProvider)
          .restoreEntry(widget.entry.id);
      if (!mounted) return;
      setState(() => _busy = false);
      showOrrerySnackBar(context, l10n.entryRestored, aboveNav: false);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showOrrerySnackBar(
        context,
        ledgerErrorText(l10n, error),
        aboveNav: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final Entry entry = widget.entry;
    final bool income = entry.kind == kindIncome;
    final bool transferIn = entry.kind == kindTransferIn;
    final bool transfer = isTransferKind(entry.kind);
    final bool positive = income || transferIn;
    final bool voided = entry.voidedAt != null;
    final bool linked = widget.snapshot.isEntryLinked(entry.id);
    final Wallet? wallet = widget.snapshot.walletById(entry.walletId);
    final String walletName = wallet == null
        ? '-'
        : localizedSeedText(l10n, wallet.name);
    Wallet? pairWallet;
    if (isTransferSource(entry.source)) {
      for (final Entry other in widget.snapshot.entries) {
        if (other.id != entry.id && other.source == entry.source) {
          pairWallet = widget.snapshot.walletById(other.walletId);
          break;
        }
      }
    }
    final String pairWalletName = pairWallet == null
        ? '-'
        : localizedSeedText(l10n, pairWallet.name);
    final String amountText = widget.privacy
        ? l10n.amountMasked
        : positive
        ? Money.format(entry.amountMinor, widget.languageCode, showPlus: true)
        : Money.format(-entry.amountMinor, widget.languageCode);
    final double inset = OrreryLayout.horizontalInset(context);

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(inset, 8, inset, 8),
            child: Row(
              children: <Widget>[
                OrreryIconButton(
                  icon: OrrerySymbols.arrow_back_rounded,
                  label: l10n.actionBack,
                  onTap: () => context.pop(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.entryDetailTitle,
                      style: OrreryTypography.screenTitle(colors.ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              inset,
              12,
              inset,
              OrreryLayout.bottomClearance(context) + 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrreryCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: income
                                  ? colors.goodSoft
                                  : transfer
                                  ? colors.tint
                                  : colors.soft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              categoryIcon(entry.category),
                              color: income
                                  ? colors.good
                                  : transfer
                                  ? colors.brand
                                  : colors.ink,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  localizedSeedText(l10n, entry.title),
                                  style: OrreryTypography.sectionTitle(
                                    colors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  localizedCategory(l10n, entry.category),
                                  style: OrreryTypography.bodySmall(
                                    colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          amountText,
                          style:
                              OrreryTypography.balanceLarge(
                                voided
                                    ? colors.muted
                                    : income
                                    ? colors.good
                                    : transferIn
                                    ? colors.brand
                                    : colors.ink,
                              ).copyWith(
                                decoration: voided
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                        ),
                      ),
                      if (voided) ...<Widget>[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.soft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                OrrerySymbols.info_rounded,
                                size: 18,
                                color: colors.muted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.entryVoidedNote,
                                  style: OrreryTypography.bodySmall(
                                    colors.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OrreryCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: <Widget>[
                      if (pairWallet != null)
                        _DetailRow(
                          label: entry.kind == kindTransferOut
                              ? l10n.transferToLabel
                              : l10n.transferFromLabel,
                          value: pairWalletName,
                        ),
                      _DetailRow(
                        label: l10n.financeWalletType,
                        value: wallet == null
                            ? '-'
                            : walletTypeLabel(l10n, wallet.type),
                      ),
                      _DetailRow(
                        label: l10n.composerWalletLabel,
                        value: walletName,
                      ),
                      _DetailRow(
                        label: l10n.composerDateLabel,
                        value: formatEntryTimestamp(
                          entry.occurredAt,
                          widget.languageCode,
                        ),
                      ),
                      _DetailRow(
                        label: l10n.composerNoteLabel,
                        value: entry.note.isEmpty ? '-' : entry.note,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (linked)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.warnSoft,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          OrrerySymbols.link_rounded,
                          size: 18,
                          color: colors.warn,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.entryVoidBlocked,
                            style: OrreryTypography.bodySmall(colors.ink),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (voided)
                  OrrerySecondaryButton(
                    label: l10n.entryRestoreAction,
                    icon: OrrerySymbols.restore_rounded,
                    onPressed: _busy ? null : _restore,
                  )
                else
                  OrrerySecondaryButton(
                    label: l10n.entryVoidAction,
                    icon: OrrerySymbols.block_rounded,
                    foreground: colors.bad,
                    background: colors.badSoft,
                    onPressed: _busy ? null : _void,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(label, style: OrreryTypography.bodySmall(colors.muted)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: OrreryTypography.bodyStrong(colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
