import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/add_wallet_dialog.dart';
import '../../ledger/presentation/entry_card.dart';
import '../../ledger/presentation/ledger_labels.dart';
import 'finance_widgets.dart';

class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  final TextEditingController _search = TextEditingController();
  final PageController _walletPages = PageController();
  late DateTime _month;
  bool _searchOpen = false;
  String _query = '';
  int _walletIndex = 0;

  @override
  void initState() {
    super.initState();
    final DateTime now = ref.read(clockProvider)();
    _month = startOfMonth(now);
  }

  @override
  void dispose() {
    _search.dispose();
    _walletPages.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _search.clear();
        _query = '';
      }
    });
  }

  Future<void> _addWallet(int walletCount) async {
    await showAddWalletDialog(
      context,
      repository: ref.read(activeLedgerRepositoryProvider),
      walletCount: walletCount,
    );
  }

  void _openRoute(String location) {
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.push(location);
  }

  bool _matches(
    Entry entry,
    AppLocalizations l10n,
    LedgerSnapshot snapshot,
    String languageCode,
  ) {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final Wallet? wallet = snapshot.walletById(entry.walletId);
    final String walletName = wallet == null
        ? ''
        : localizedSeedText(l10n, wallet.name);
    final String haystack = <String>[
      localizedSeedText(l10n, entry.title),
      entry.title,
      localizedCategory(l10n, entry.category),
      walletName,
      entry.note,
      Money.format(entry.amountMinor, languageCode),
      Money.format(-entry.amountMinor, languageCode),
    ].join(' ').toLowerCase();
    return haystack.contains(q);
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
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;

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
            final List<Wallet> wallets = snapshot.wallets;
            final int safeWalletIndex = wallets.isEmpty
                ? 0
                : _walletIndex.clamp(0, wallets.length - 1);
            final ({int incomeMinor, int expenseMinor}) totals =
                monthTotalsMinor(snapshot.entries, _month);
            final List<CashFlowBucket> buckets = cashFlowBuckets(
              snapshot.entries,
              _month,
            );
            final List<Entry> monthEntries = snapshot.entriesInMonth(_month);
            final List<Entry> visibleEntries = monthEntries
                .where((Entry e) => _matches(e, l10n, snapshot, languageCode))
                .toList();
            final double screenWidth = MediaQuery.sizeOf(context).width;
            final double walletHeight = math.max(
              168,
              OrreryLayout.scaledHeight(
                context,
                168,
                extra: 56,
                maxFactor: 1.5,
              ),
            );
            final bool stackTotals =
                factor >= 1.6 || MediaQuery.sizeOf(context).width < 320;
            final Widget incomeStat = _FlowStat(
              label: l10n.financeIncome,
              amount: privacy
                  ? l10n.amountMasked
                  : Money.format(totals.incomeMinor, languageCode),
              color: colors.good,
            );
            final Widget expenseStat = _FlowStat(
              label: l10n.financeExpense,
              amount: privacy
                  ? l10n.amountMasked
                  : Money.format(-totals.expenseMinor, languageCode),
              color: colors.bad,
            );

            String walletNameOf(String id) {
              final Wallet? wallet = snapshot.walletById(id);
              if (wallet == null) return '-';
              return localizedSeedText(l10n, wallet.name);
            }

            final List<Widget> shortcuts = <Widget>[
              FinanceShortcutTile(
                key: const Key('finance-shortcut-transfer'),
                label: l10n.financeShortcutTransfer,
                icon: OrrerySymbols.swap_horiz_rounded,
                background: colors.tint,
                iconColor: colors.ink,
                onTap: () => _openRoute('/transfer'),
              ),
              FinanceShortcutTile(
                key: const Key('finance-shortcut-budget'),
                label: l10n.financeShortcutBudget,
                icon: OrrerySymbols.speed_rounded,
                background: colors.mint,
                iconColor: colors.ink,
                onTap: () => _openRoute('/budget'),
              ),
              FinanceShortcutTile(
                key: const Key('finance-shortcut-statistics'),
                label: l10n.financeShortcutStatistics,
                icon: OrrerySymbols.pie_chart_rounded,
                background: colors.peach,
                iconColor: colors.ink,
                onTap: () => _openRoute('/statistics'),
              ),
              FinanceShortcutTile(
                key: const Key('finance-shortcut-investments'),
                label: l10n.financeShortcutInvestments,
                icon: OrrerySymbols.show_chart_rounded,
                background: colors.sky,
                iconColor: colors.ink,
                onTap: () => _openRoute('/investments'),
              ),
            ];
            final bool compactShortcuts = factor >= 1.45 || screenWidth < 320;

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
                                    l10n.financeTitle,
                                    style: OrreryTypography.screenTitle(
                                      colors.ink,
                                    ),
                                  ),
                                ),
                              ),
                              OrreryIconButton(
                                key: const Key('finance-search-toggle'),
                                icon: _searchOpen
                                    ? OrrerySymbols.close_rounded
                                    : OrrerySymbols.search_rounded,
                                label: _searchOpen
                                    ? l10n.financeSearchClear
                                    : l10n.actionSearch,
                                background: colors.surface,
                                onTap: _toggleSearch,
                              ),
                            ],
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: OrreryMotion.of(context, OrreryMotion.fast),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SizeTransition(
                                    sizeFactor: animation,
                                    alignment: Alignment.topCenter,
                                    child: child,
                                  ),
                                );
                              },
                          child: _searchOpen
                              ? Padding(
                                  key: const ValueKey<bool>(true),
                                  padding: const EdgeInsets.only(top: 10),
                                  child: OrreryTextField(
                                    controller: _search,
                                    fieldKey: const Key('finance-search-field'),
                                    hint: l10n.financeSearchHint,
                                    onChanged: (String value) =>
                                        setState(() => _query = value),
                                  ),
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey<bool>(false),
                                ),
                        ),
                        const SizedBox(height: 10),
                        StaggeredEntrance(
                          index: 1,
                          offset: 8,
                          child: Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  l10n.financeTotalBalance,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: OrreryTypography.body(colors.muted)
                                      .copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              OrreryPressable(
                                key: const Key('finance-privacy'),
                                onTap: () => ref
                                    .read(appearanceControllerProvider.notifier)
                                    .togglePrivacy(),
                                semanticLabel: privacy
                                    ? l10n.privacyShow
                                    : l10n.privacyHide,
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    privacy
                                        ? OrrerySymbols.visibility_off_rounded
                                        : OrrerySymbols.visibility_rounded,
                                    size: 21,
                                    color: colors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        StaggeredEntrance(
                          index: 2,
                          offset: 10,
                          scaleFrom: 0.97,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: OrreryAnimatedMoney(
                              valueMinor: snapshot.totalBalanceMinor,
                              languageCode: languageCode,
                              hidden: privacy,
                              hiddenText: l10n.amountMasked,
                              hiddenLabel: l10n.amountHidden,
                              animate: !privacy,
                              style: OrreryTypography.balanceLarge(colors.ink),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        StaggeredEntrance(
                          index: 3,
                          offset: 8,
                          child: Container(
                            height: 54,
                            decoration: BoxDecoration(
                              color: colors.soft,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              children: <Widget>[
                                OrreryPressable(
                                  key: const Key('finance-period-prev'),
                                  onTap: () => setState(
                                    () => _month = addMonths(_month, -1),
                                  ),
                                  semanticLabel: l10n.financePeriodPrev,
                                  child: SizedBox(
                                    width: 52,
                                    height: 54,
                                    child: Icon(
                                      OrrerySymbols.chevron_left_rounded,
                                      size: 24,
                                      color: colors.ink,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    formatMonthYear(_month, languageCode),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: OrreryTypography.label(colors.ink)
                                        .copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                OrreryPressable(
                                  key: const Key('finance-period-next'),
                                  onTap: () => setState(
                                    () => _month = addMonths(_month, 1),
                                  ),
                                  semanticLabel: l10n.financePeriodNext,
                                  child: SizedBox(
                                    width: 52,
                                    height: 54,
                                    child: Icon(
                                      OrrerySymbols.chevron_right_rounded,
                                      size: 24,
                                      color: colors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        StaggeredEntrance(
                          index: 4,
                          offset: 12,
                          scaleFrom: 0.98,
                          child: OrreryCard(
                            borderRadius: BorderRadius.circular(28),
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (stackTotals)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      incomeStat,
                                      const SizedBox(height: 12),
                                      expenseStat,
                                    ],
                                  )
                                else
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Expanded(child: incomeStat),
                                      const SizedBox(width: 16),
                                      Expanded(child: expenseStat),
                                    ],
                                  ),
                                const SizedBox(height: 8),
                                CashFlowChart(
                                  buckets: buckets,
                                  month: _month,
                                  languageCode: languageCode,
                                  privacy: privacy,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        StaggeredEntrance(
                          index: 5,
                          offset: 10,
                          child: compactShortcuts
                              ? Wrap(
                                  spacing: 8,
                                  runSpacing: 12,
                                  children: <Widget>[
                                    for (final Widget tile in shortcuts)
                                      SizedBox(
                                        width:
                                            (screenWidth - inset * 2 - 8) / 2,
                                        child: tile,
                                      ),
                                  ],
                                )
                              : Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    for (
                                      int i = 0;
                                      i < shortcuts.length;
                                      i++
                                    ) ...<Widget>[
                                      if (i > 0) const SizedBox(width: 8),
                                      Expanded(child: shortcuts[i]),
                                    ],
                                  ],
                                ),
                        ),
                        const SizedBox(height: 18),
                        StaggeredEntrance(
                          index: 6,
                          offset: 8,
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    l10n.financeWallets,
                                    style: OrreryTypography.sectionTitle(
                                      colors.ink,
                                    ).copyWith(fontSize: 24),
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    '${safeWalletIndex + 1} / ${wallets.length}',
                                    style: OrreryTypography.label(colors.brand)
                                        .copyWith(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    OrrerySymbols.arrow_forward_rounded,
                                    size: 16,
                                    color: colors.brand,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              OrreryIconButton(
                                key: const Key('finance-add-wallet'),
                                icon: OrrerySymbols.add_rounded,
                                label: l10n.financeAddWallet,
                                background: colors.tint,
                                foreground: colors.brand,
                                size: 38,
                                iconSize: 20,
                                onTap: () =>
                                    unawaited(_addWallet(wallets.length)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: wallets.isEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: inset),
                          child: OrreryEmptyState(
                            icon: OrrerySymbols.account_balance_wallet_rounded,
                            title: l10n.financeEmptyTitle,
                            body: l10n.financeEmptyBody,
                            actionLabel: l10n.financeAddWallet,
                            onAction: () => unawaited(_addWallet(0)),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: inset),
                              child: SizedBox(
                                height: walletHeight,
                                child: PageView.builder(
                                  controller: _walletPages,
                                  itemCount: wallets.length,
                                  onPageChanged: (int index) =>
                                      setState(() => _walletIndex = index),
                                  itemBuilder: (BuildContext context, int index) {
                                    final Wallet wallet = wallets[index];
                                    final int balance = snapshot
                                        .balanceOfWallet(wallet.id);
                                    final Color cardColor = colors.walletColor(
                                      wallet.colorKey,
                                    );
                                    return Container(
                                      key: ValueKey<String>(
                                        'wallet-card-${wallet.id}',
                                      ),
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        18,
                                        20,
                                        18,
                                      ),
                                      decoration: BoxDecoration(
                                        color: cardColor,
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Row(
                                            children: <Widget>[
                                              Icon(
                                                OrrerySymbols
                                                    .account_balance_wallet_rounded,
                                                size: 22,
                                                color: colors.onWallet,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  localizedSeedText(
                                                    l10n,
                                                    wallet.name,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      OrreryTypography.label(
                                                        colors.onWallet,
                                                      ).copyWith(
                                                        fontSize: 20,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Icon(
                                                OrrerySymbols
                                                    .more_horiz_rounded,
                                                size: 24,
                                                color: colors.onWallet
                                                    .withValues(alpha: 0.9),
                                              ),
                                            ],
                                          ),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: OrreryAnimatedMoney(
                                              valueMinor: balance,
                                              languageCode: languageCode,
                                              hidden: privacy,
                                              hiddenText: l10n.amountMasked,
                                              hiddenLabel: l10n.amountHidden,
                                              animate: !privacy,
                                              style:
                                                  OrreryTypography.amountLarge(
                                                    colors.onWallet,
                                                  ).copyWith(
                                                    fontSize: 32,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            walletTypeLabel(l10n, wallet.type),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                OrreryTypography.body(
                                                  colors.onWallet,
                                                ).copyWith(
                                                  fontSize: 13,
                                                  color: colors.onWallet
                                                      .withValues(alpha: 0.78),
                                                ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: Text(
                                l10n.financeWalletCount(
                                  '${safeWalletIndex + 1}',
                                  wallets.length,
                                ),
                                style: OrreryTypography.labelSmall(
                                  colors.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 18, inset, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.homeRecentTransactions,
                            style: OrreryTypography.sectionTitle(colors.ink)
                                .copyWith(fontSize: 24),
                          ),
                        ),
                        if (wallets.isEmpty) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            l10n.financeNoTransactions,
                            textAlign: TextAlign.center,
                            style: OrreryTypography.bodySmall(colors.muted),
                          ),
                        ] else if (visibleEntries.isEmpty) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            _query.trim().isEmpty
                                ? l10n.financeNoTransactions
                                : l10n.financeSearchEmpty,
                            textAlign: TextAlign.center,
                            style: OrreryTypography.bodySmall(colors.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (wallets.isNotEmpty && visibleEntries.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: inset),
                    sliver: SliverList.builder(
                      itemCount: visibleEntries.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Entry entry = visibleEntries[index];
                        return StaggeredEntrance(
                          key: ValueKey<String>('finance-entrance-${entry.id}'),
                          index: index.clamp(0, 4),
                          offset: 10,
                          child: EntryCard(
                            key: ValueKey<String>('finance-entry-${entry.id}'),
                            entry: entry,
                            walletName: walletNameOf(entry.walletId),
                            languageCode: languageCode,
                            privacy: privacy,
                            onTap: () => context.push('/entry/${entry.id}'),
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

class _FlowStat extends StatelessWidget {
  const _FlowStat({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: OrreryTypography.body(colors.muted)
              .copyWith(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: OrreryTypography.amountMedium(color)
                .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
