import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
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
  final PageController _walletPages = PageController(viewportFraction: 0.9);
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
            final int shortcutColumns = factor >= 1.45
                ? 1
                : (screenWidth >= 640 ? 4 : 2);
            final double walletHeight = math.max(
              148,
              OrreryLayout.scaledHeight(
                context,
                148,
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
              background: colors.goodSoft,
            );
            final Widget expenseStat = _FlowStat(
              label: l10n.financeExpense,
              amount: privacy
                  ? l10n.amountMasked
                  : Money.format(-totals.expenseMinor, languageCode),
              color: colors.bad,
              background: colors.badSoft,
            );

            String walletNameOf(String id) {
              final Wallet? wallet = snapshot.walletById(id);
              if (wallet == null) return '-';
              return localizedSeedText(l10n, wallet.name);
            }

            return CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 12, inset, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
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
                                  ? Icons.close_rounded
                                  : Icons.search_rounded,
                              label: _searchOpen
                                  ? l10n.financeSearchClear
                                  : l10n.actionSearch,
                              background: colors.surface,
                              onTap: _toggleSearch,
                            ),
                          ],
                        ),
                        if (_searchOpen) ...<Widget>[
                          const SizedBox(height: 10),
                          OrreryTextField(
                            controller: _search,
                            fieldKey: const Key('finance-search-field'),
                            hint: l10n.financeSearchHint,
                            onChanged: (String value) =>
                                setState(() => _query = value),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OrreryCard(
                          borderRadius: OrreryRadius.heroShape,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      l10n.financeTotalBalance,
                                      style: OrreryTypography.labelSmall(
                                        colors.muted,
                                      ),
                                    ),
                                  ),
                                  OrreryIconButton(
                                    key: const Key('finance-privacy'),
                                    icon: privacy
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    label: privacy
                                        ? l10n.privacyShow
                                        : l10n.privacyHide,
                                    background: colors.soft,
                                    size: 40,
                                    onTap: () => ref
                                        .read(
                                          appearanceControllerProvider.notifier,
                                        )
                                        .togglePrivacy(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: OrreryAnimatedMoney(
                                  valueMinor: snapshot.totalBalanceMinor,
                                  languageCode: languageCode,
                                  hidden: privacy,
                                  hiddenText: l10n.amountMasked,
                                  hiddenLabel: l10n.amountHidden,
                                  animate: !privacy,
                                  style: OrreryTypography.balanceLarge(
                                    colors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (stackTotals)
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    incomeStat,
                                    const SizedBox(height: 8),
                                    expenseStat,
                                  ],
                                )
                              else
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      Expanded(child: incomeStat),
                                      const SizedBox(width: 10),
                                      Expanded(child: expenseStat),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        OrreryCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    l10n.financeCashflow,
                                    style: OrreryTypography.cardTitle(
                                      colors.ink,
                                    ),
                                  ),
                                  Text(
                                    formatMonthYear(_month, languageCode),
                                    style: OrreryTypography.labelSmall(
                                      colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              CashFlowChart(
                                buckets: buckets,
                                month: _month,
                                languageCode: languageCode,
                                privacy: privacy,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder:
                              (
                                BuildContext context,
                                BoxConstraints constraints,
                              ) {
                                final List<Widget> tiles = <Widget>[
                                  FinanceShortcutTile(
                                    key: const Key('finance-shortcut-transfer'),
                                    label: l10n.financeShortcutTransfer,
                                    icon: Icons.swap_horiz_rounded,
                                    background: colors.tint,
                                    iconColor: colors.brand,
                                    onTap: () => _openRoute('/transfer'),
                                  ),
                                  FinanceShortcutTile(
                                    key: const Key('finance-shortcut-budget'),
                                    label: l10n.financeShortcutBudget,
                                    icon: Icons.savings_rounded,
                                    background: colors.mint,
                                    iconColor: colors.good,
                                    onTap: () => _openRoute('/budget'),
                                  ),
                                  FinanceShortcutTile(
                                    key: const Key('finance-shortcut-bills'),
                                    label: l10n.billsTitle,
                                    icon: Icons.receipt_long_rounded,
                                    background: colors.sky,
                                    iconColor: colors.brand,
                                    onTap: () => _openRoute('/bills'),
                                  ),
                                  FinanceShortcutTile(
                                    key: const Key('finance-shortcut-wishlist'),
                                    label: l10n.wishlistTitle,
                                    icon: Icons.favorite_rounded,
                                    background: colors.tint,
                                    iconColor: colors.brand,
                                    onTap: () => _openRoute('/wishlist'),
                                  ),
                                  FinanceShortcutTile(
                                    key: const Key(
                                      'finance-shortcut-statistics',
                                    ),
                                    label: l10n.financeShortcutStatistics,
                                    icon: Icons.insights_rounded,
                                    background: colors.sky,
                                    iconColor: colors.brand,
                                    onTap: () => _openRoute('/statistics'),
                                  ),
                                  FinanceShortcutTile(
                                    key: const Key(
                                      'finance-shortcut-investments',
                                    ),
                                    label: l10n.financeShortcutInvestments,
                                    icon: Icons.pie_chart_rounded,
                                    background: colors.peach,
                                    iconColor: colors.bad,
                                    onTap: () => _openRoute('/investments'),
                                  ),
                                ];
                                if (shortcutColumns == 1) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      for (int i = 0; i < tiles.length; i++)
                                        Padding(
                                          padding: EdgeInsets.only(
                                            bottom: i == tiles.length - 1
                                                ? 0
                                                : 10,
                                          ),
                                          child: tiles[i],
                                        ),
                                    ],
                                  );
                                }
                                return Column(
                                  children: <Widget>[
                                    for (
                                      int row = 0;
                                      row < tiles.length;
                                      row += shortcutColumns
                                    )
                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom:
                                              row + shortcutColumns <
                                                  tiles.length
                                              ? 10
                                              : 0,
                                        ),
                                        child: IntrinsicHeight(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: <Widget>[
                                              for (
                                                int col = 0;
                                                col < shortcutColumns;
                                                col++
                                              ) ...<Widget>[
                                                if (col > 0)
                                                  const SizedBox(width: 10),
                                                Expanded(
                                                  child: tiles[row + col],
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                        ),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 0, inset, 0),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: OrrerySectionHeader(
                            title: l10n.financeWallets,
                          ),
                        ),
                        OrreryPill(
                          key: const Key('finance-add-wallet'),
                          label: l10n.financeAddWallet,
                          icon: Icons.add_rounded,
                          background: colors.brand,
                          foreground: colors.onBrand,
                          onTap: () => unawaited(_addWallet(wallets.length)),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: wallets.isEmpty
                        ? Padding(
                            padding: EdgeInsets.symmetric(horizontal: inset),
                            child: OrreryEmptyState(
                              icon: Icons.account_balance_wallet_rounded,
                              title: l10n.financeEmptyTitle,
                              body: l10n.financeEmptyBody,
                              actionLabel: l10n.financeAddWallet,
                              onAction: () => unawaited(_addWallet(0)),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              SizedBox(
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
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      child: Container(
                                        key: ValueKey<String>(
                                          'wallet-card-${wallet.id}',
                                        ),
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: cardColor,
                                          borderRadius: OrreryRadius.walletCard,
                                          boxShadow: const <BoxShadow>[],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Row(
                                              children: <Widget>[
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
                                                        OrreryTypography.cardTitle(
                                                          colors.onWallet,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                OrreryBadge(
                                                  label: walletTypeLabel(
                                                    l10n,
                                                    wallet.type,
                                                  ),
                                                  background: colors.onWallet
                                                      .withValues(alpha: 0.16),
                                                  foreground: colors.onWallet,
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
                                                    ),
                                              ),
                                            ),
                                            Text(
                                              l10n.homeWalletBalance,
                                              style:
                                                  OrreryTypography.labelSmall(
                                                    colors.onWallet.withValues(
                                                      alpha: 0.8,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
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
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 18, inset, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  l10n.homeRecentTransactions,
                                  style: OrreryTypography.sectionTitle(
                                    colors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              OrreryIconButton(
                                key: const Key('finance-period-prev'),
                                icon: Icons.chevron_left_rounded,
                                label: l10n.financePeriodPrev,
                                background: colors.surface,
                                size: 40,
                                onTap: () => setState(
                                  () => _month = addMonths(_month, -1),
                                ),
                              ),
                              Flexible(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    formatMonthYear(_month, languageCode),
                                    textAlign: TextAlign.center,
                                    style: OrreryTypography.cardTitle(
                                      colors.ink,
                                    ),
                                  ),
                                ),
                              ),
                              OrreryIconButton(
                                key: const Key('finance-period-next'),
                                icon: Icons.chevron_right_rounded,
                                label: l10n.financePeriodNext,
                                background: colors.surface,
                                size: 40,
                                onTap: () => setState(
                                  () => _month = addMonths(_month, 1),
                                ),
                              ),
                            ],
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
                        return EntryCard(
                          key: ValueKey<String>('finance-entry-${entry.id}'),
                          entry: entry,
                          walletName: walletNameOf(entry.walletId),
                          languageCode: languageCode,
                          privacy: privacy,
                          onTap: () => context.push('/entry/${entry.id}'),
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
    required this.background,
  });

  final String label;
  final String amount;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(label, style: OrreryTypography.labelSmall(color)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: OrreryTypography.amountSmall(colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
