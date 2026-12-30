import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../agenda/presentation/agenda_dialogs.dart';
import '../../agenda/presentation/agenda_widgets.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/add_wallet_dialog.dart';
import '../../ledger/presentation/budget_dialogs.dart';
import '../../ledger/presentation/entry_card.dart';
import '../../ledger/presentation/ledger_labels.dart';
import '../../profile/presentation/profile_avatar.dart';
import '../application/home_layout_controller.dart';
import '../application/home_widget_sync.dart';
import 'home_widgets.dart';
import 'external_info_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l10n, int hour, String name) {
    final bool anonymous = name.trim().isEmpty;
    if (hour >= 4 && hour < 11) {
      return anonymous
          ? l10n.greetingMorningAnonymous
          : l10n.greetingMorning(name);
    }
    if (hour >= 11 && hour < 15) {
      return anonymous
          ? l10n.greetingAfternoonAnonymous
          : l10n.greetingAfternoon(name);
    }
    if (hour >= 15 && hour < 19) {
      return anonymous
          ? l10n.greetingEveningAnonymous
          : l10n.greetingEvening(name);
    }
    return anonymous ? l10n.greetingNightAnonymous : l10n.greetingNight(name);
  }

  String _oriInsight(
    AppLocalizations l10n,
    LedgerSnapshot snapshot,
    String today,
  ) {
    final List<Agenda> activeToday = snapshot
        .agendasOn(today)
        .where((Agenda a) => a.stage != stageCancelled)
        .toList();
    if (activeToday.isEmpty) return l10n.homeOriInsightNoAgenda;
    final int remaining = remainingAgendaCount(snapshot.agendas, today);
    if (remaining <= 0) return l10n.homeOriInsightAllDone;
    return l10n.homeOriInsightRemaining(remaining);
  }

  Future<void> _startAgenda(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String agendaId,
  ) async {
    try {
      await ref.read(activeLedgerRepositoryProvider).startAgenda(agendaId);
    } on Object catch (error) {
      if (!context.mounted) return;
      showOrrerySnackBar(context, ledgerErrorText(l10n, error));
    }
  }

  Future<void> _completeAgenda(
    BuildContext context,
    WidgetRef ref,
    LedgerSnapshot snapshot,
    Agenda agenda,
    DateTime now,
    AppLocalizations l10n,
    bool privacy,
  ) async {
    try {
      await showAgendaPaymentSheet(
        context,
        repository: ref.read(activeLedgerRepositoryProvider),
        snapshot: snapshot,
        agenda: agenda,
        now: now,
        privacy: privacy,
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      showOrrerySnackBar(context, ledgerErrorText(l10n, error));
    }
  }

  Future<void> _setBudget(
    BuildContext context,
    WidgetRef ref,
    int currentLimit,
  ) async {
    await showDailyBudgetDialog(
      context,
      repository: ref.read(activeLedgerRepositoryProvider),
      initialLimitMinor: currentLimit,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final HomeLayoutState layout = ref.watch(homeLayoutProvider);
    final List<HomeSection> sections = layout.visibleSections;
    final DateTime now = ref.watch(clockProvider)();
    final String today = dayKey(now);

    return Scaffold(
      backgroundColor: colors.bg,
      body: ledger.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) => SafeArea(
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
        data: (LedgerSnapshot snapshot) {
          final String name = snapshot.profile?.name ?? '';
          final double inset = OrreryLayout.horizontalInset(context);
          final List<Agenda> todayAgendas = snapshot.agendasOn(today);
          final int totalAgendas = todayAgendas
              .where((Agenda a) => a.stage != stageCancelled)
              .length;
          final int doneAgendas = doneAgendaCount(snapshot.agendas, today);
          final int spentToday = snapshot.spentOn(now);
          final int reserved = snapshot.reservedMinor;
          final int available = snapshot.dailyLimitMinor <= 0
              ? 0
              : snapshot.availableForDay(now);
          final ({int incomeMinor, int expenseMinor}) monthTotals =
              monthTotalsMinor(snapshot.entries, now);
          final List<Entry> recent = snapshot.recentEntries(limit: 5);
          final bool emptyLedger =
              snapshot.wallets.isEmpty &&
              snapshot.entries.isEmpty &&
              snapshot.agendas.isEmpty;

          String walletName(String walletId) {
            final Wallet? wallet = snapshot.walletById(walletId);
            if (wallet == null) return '-';
            return localizedSeedText(l10n, wallet.name);
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            unawaited(
              OrreryHomeWidgetSync.sync(
                l10n: l10n,
                languageCode: languageCode,
                totalBalanceMinor: snapshot.totalBalanceMinor,
                availableMinor: available,
                doneAgendas: doneAgendas,
                totalAgendas: totalAgendas,
                privacy: privacy,
              ),
            );
          });
          final double textFactor =
              MediaQuery.textScalerOf(context).scale(14) / 14;
          final bool compactGreeting = textFactor >= 1.5;
          final Widget greetingBlock = Padding(
            padding: EdgeInsets.fromLTRB(inset, 4, inset, 12),
            child: SizedBox(
              height: 52,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    // Display greeting is capped so long words never break
                    // mid-word at 2× text on narrow screens; body text keeps
                    // the full user-selected scale.
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _greeting(l10n, now.hour, name),
                          maxLines: 1,
                          style: OrreryTypography.greeting(colors.ink),
                        ),
                      ),
                    ),
                  ),
                  if (!compactGreeting) ...<Widget>[
                    const SizedBox(width: 8),
                    Image.asset(
                      'assets/images/orrery/ori.webp',
                      width: 72,
                      height: 52,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ],
                ],
              ),
            ),
          );

          if (emptyLedger) {
            return CustomScrollView(
              slivers: <Widget>[
                _HomeAppBar(name: name, now: now, languageCode: languageCode),
                SliverToBoxAdapter(
                  child: StaggeredEntrance(
                    index: 0,
                    offset: 8,
                    child: greetingBlock,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      inset,
                      12,
                      inset,
                      OrreryLayout.bottomClearance(context) + 16,
                    ),
                    child: OrreryEmptyState(
                      icon: OrrerySymbols.auto_awesome_rounded,
                      title: l10n.homeEmptyTitle,
                      body: l10n.homeEmptyBody,
                      actionLabel: l10n.homeWalletAddPrompt,
                      onAction: () async {
                        final bool added = await showAddWalletDialog(
                          context,
                          repository: ref.read(activeLedgerRepositoryProvider),
                          walletCount: 0,
                        );
                        if (added && context.mounted) {
                          unawaited(
                            _setBudget(context, ref, snapshot.dailyLimitMinor),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;
          final double screenWidth = MediaQuery.sizeOf(context).width;

          final List<Widget> sectionWidgets = <Widget>[];
          int staggerIndex = 0;
          for (int i = 0; i < sections.length; i++) {
            final HomeSection section = sections[i];
            final bool pairBento =
                section == HomeSection.agendaProgress &&
                i + 1 < sections.length &&
                sections[i + 1] == HomeSection.walletBalance;
            if (pairBento) {
              final bool sideBySide = factor < 1.45 && screenWidth >= 360;
              final Widget progress = AgendaProgressCard(
                done: doneAgendas,
                total: totalAgendas,
                bento: sideBySide,
                onTap: () => context.go('/agenda'),
                onReorder: () => unawaited(
                  showOrrerySheet<void>(
                    context: context,
                    builder: (BuildContext sheetContext) =>
                        const HomeReorderSheet(),
                  ),
                ),
              );
              final Widget wallet = WalletBalanceCard(
                totalBalanceMinor: snapshot.totalBalanceMinor,
                walletCount: snapshot.wallets.length,
                privacy: privacy,
                languageCode: languageCode,
                onOpenFinance: () => context.go('/finance'),
                onAddWallet: () => unawaited(
                  showAddWalletDialog(
                    context,
                    repository: ref.read(activeLedgerRepositoryProvider),
                    walletCount: snapshot.wallets.length,
                  ),
                ),
                bento: sideBySide,
              );
              sectionWidgets.add(
                StaggeredEntrance(
                  index: staggerIndex++,
                  offset: 12,
                  scaleFrom: 0.985,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 0, inset, 12),
                    child: sideBySide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Expanded(child: progress),
                              const SizedBox(width: 12),
                              Expanded(child: wallet),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              progress,
                              const SizedBox(height: 12),
                              wallet,
                            ],
                          ),
                  ),
                ),
              );
              i++;
              continue;
            }

            final Widget content;
            switch (section) {
              case HomeSection.budget:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 8, inset, 12),
                  child: BudgetHeroCard(
                    dailyLimitMinor: snapshot.dailyLimitMinor,
                    spentTodayMinor: spentToday,
                    reservedMinor: reserved,
                    availableMinor: available,
                    monthSpentMinor: monthTotals.expenseMinor,
                    month: now,
                    privacy: privacy,
                    languageCode: languageCode,
                    onSetBudget: () => unawaited(
                      _setBudget(context, ref, snapshot.dailyLimitMinor),
                    ),
                    onOpenBreakdown: () {
                      unawaited(
                        showOrrerySheet<void>(
                          context: context,
                          builder: (BuildContext sheetContext) =>
                              BudgetBreakdownSheet(
                                dailyLimitMinor: snapshot.dailyLimitMinor,
                                spentMinor: spentToday,
                                reservedMinor: reserved,
                                availableMinor: available,
                                languageCode: languageCode,
                                privacy: privacy,
                                onEdit: () {
                                  Future<void>.delayed(Duration.zero, () {
                                    if (context.mounted) {
                                      unawaited(
                                        _setBudget(
                                          context,
                                          ref,
                                          snapshot.dailyLimitMinor,
                                        ),
                                      );
                                    }
                                  });
                                },
                              ),
                        ),
                      );
                    },
                    onTogglePrivacy: () => ref
                        .read(appearanceControllerProvider.notifier)
                        .togglePrivacy(),
                  ),
                );
              case HomeSection.agendaProgress:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 0, inset, 12),
                  child: AgendaProgressCard(
                    done: doneAgendas,
                    total: totalAgendas,
                    onTap: () => context.go('/agenda'),
                  ),
                );
              case HomeSection.walletBalance:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 0, inset, 12),
                  child: WalletBalanceCard(
                    totalBalanceMinor: snapshot.totalBalanceMinor,
                    walletCount: snapshot.wallets.length,
                    privacy: privacy,
                    languageCode: languageCode,
                    onOpenFinance: () => context.go('/finance'),
                    onAddWallet: () => unawaited(
                      showAddWalletDialog(
                        context,
                        repository: ref.read(activeLedgerRepositoryProvider),
                        walletCount: snapshot.wallets.length,
                      ),
                    ),
                  ),
                );
              case HomeSection.oriInsight:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 0, inset, 12),
                  child: OriInsightCard(
                    message: _oriInsight(l10n, snapshot, today),
                    onTap: () => context.go('/ori'),
                  ),
                );
              case HomeSection.info:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 4, inset, 12),
                  child: const ExternalInfoCard(),
                );
              case HomeSection.todayAgenda:
                final List<Agenda> sorted = List<Agenda>.of(todayAgendas)
                  ..sort(
                    (Agenda a, Agenda b) => a.startsAt.compareTo(b.startsAt),
                  );
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 4, inset, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      OrrerySectionHeader(
                        title: l10n.homeTodayAgenda,
                        actionLabel: l10n.actionSeeAll,
                        onAction: () => context.go('/agenda'),
                      ),
                      const SizedBox(height: 10),
                      if (sorted.isEmpty)
                        OrreryEmptyState(
                          icon: OrrerySymbols.event_available_rounded,
                          title: l10n.agendaEmpty,
                          body: l10n.agendaEmptyHint,
                          compact: true,
                        )
                      else
                        for (int i = 0; i < sorted.length; i++)
                          StaggeredEntrance(
                            key: ValueKey<String>(
                              'home-agenda-entrance-${sorted[i].id}',
                            ),
                            index: i + 1,
                            offset: 8,
                            child: AgendaCompactRow(
                              key: ValueKey<String>(
                                'home-agenda-${sorted[i].id}',
                              ),
                              agenda: sorted[i],
                              languageCode: languageCode,
                              privacy: privacy,
                              onOpen: () {
                                final Agenda agenda = sorted[i];
                                if (agenda.stage == stagePlanned) {
                                  unawaited(
                                    _startAgenda(context, ref, l10n, agenda.id),
                                  );
                                } else if (agenda.stage == stageRunning) {
                                  unawaited(
                                    _completeAgenda(
                                      context,
                                      ref,
                                      snapshot,
                                      agenda,
                                      now,
                                      l10n,
                                      privacy,
                                    ),
                                  );
                                }
                              },
                              onStart: sorted[i].stage == stagePlanned
                                  ? () => unawaited(
                                      _startAgenda(
                                        context,
                                        ref,
                                        l10n,
                                        sorted[i].id,
                                      ),
                                    )
                                  : null,
                              onComplete: sorted[i].stage == stageRunning
                                  ? () => unawaited(
                                      _completeAgenda(
                                        context,
                                        ref,
                                        snapshot,
                                        sorted[i],
                                        now,
                                        l10n,
                                        privacy,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                    ],
                  ),
                );
              case HomeSection.recentTransactions:
                content = Padding(
                  padding: EdgeInsets.fromLTRB(inset, 6, inset, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      OrrerySectionHeader(
                        title: l10n.homeRecentTransactions,
                        actionLabel: l10n.actionSeeAll,
                        onAction: () => context.go('/finance'),
                      ),
                      const SizedBox(height: 10),
                      if (recent.isEmpty)
                        OrreryEmptyState(
                          icon: OrrerySymbols.receipt_long_rounded,
                          title: l10n.homeTransactionsEmpty,
                          body: l10n.financeEmptyBody,
                          compact: true,
                        )
                      else
                        for (int i = 0; i < recent.length; i++)
                          StaggeredEntrance(
                            key: ValueKey<String>(
                              'home-entry-entrance-${recent[i].id}',
                            ),
                            index: i + 1,
                            offset: 8,
                            child: EntryCard(
                              key: ValueKey<String>(
                                'home-entry-${recent[i].id}',
                              ),
                              entry: recent[i],
                              walletName: walletName(recent[i].walletId),
                              languageCode: languageCode,
                              privacy: privacy,
                              onTap: () =>
                                  context.push('/entry/${recent[i].id}'),
                            ),
                          ),
                    ],
                  ),
                );
            }
            sectionWidgets.add(
              StaggeredEntrance(
                index: staggerIndex++,
                offset: 12,
                scaleFrom: 0.985,
                child: content,
              ),
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              _HomeAppBar(name: name, now: now, languageCode: languageCode),
              SliverToBoxAdapter(
                child: StaggeredEntrance(
                  index: 0,
                  offset: 8,
                  child: greetingBlock,
                ),
              ),
              if (sections.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 8, inset, 12),
                    child: OrreryCard(
                      key: const Key('home-all-hidden'),
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            l10n.homeWidgetsAllHidden,
                            style: OrreryTypography.body(colors.muted),
                          ),
                          const SizedBox(height: 12),
                          OrreryPrimaryButton(
                            key: const Key('home-widgets-from-empty'),
                            label: l10n.homeWidgetsManage,
                            icon: OrrerySymbols.dashboard_customize_rounded,
                            onPressed: () => unawaited(
                              showOrrerySheet<void>(
                                context: context,
                                builder: (BuildContext sheetContext) =>
                                    const HomeReorderSheet(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SliverList(delegate: SliverChildListDelegate(sectionWidgets)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: OrreryLayout.bottomClearance(context) + 8,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeAppBar extends ConsumerWidget {
  const _HomeAppBar({
    required this.name,
    required this.now,
    required this.languageCode,
  });

  final String name;
  final DateTime now;
  final String languageCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final double factor = (MediaQuery.textScalerOf(context).scale(14) / 14)
        .clamp(1.0, 1.4);
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: colors.bg,
      surfaceTintColor: colors.bg,
      scrolledUnderElevation: 0,
      elevation: 0,
      toolbarHeight: 68 * factor,
      titleSpacing: 0,
      title: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: OrreryLayout.horizontalInset(context),
        ),
        child: Row(
          children: <Widget>[
            OrreryPressable(
              key: const Key('home-appearance'),
              onTap: () => context.push('/appearance'),
              semanticLabel: l10n.actionOpenSettings,
              child: OrreryProfileAvatar(name: name, size: 44),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                formatHeaderDate(now, languageCode),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.label(colors.muted)
                    .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 4),
            OrreryIconButton(
              key: const Key('home-widgets'),
              icon: OrrerySymbols.dashboard_customize_rounded,
              label: l10n.homeWidgetsManage,
              background: colors.surface,
              size: 44,
              iconSize: 21,
              onTap: () => unawaited(
                showOrrerySheet<void>(
                  context: context,
                  builder: (BuildContext sheetContext) =>
                      const HomeReorderSheet(),
                ),
              ),
            ),
            const SizedBox(width: 6),
            OrreryIconButton(
              key: const Key('home-search'),
              icon: OrrerySymbols.search_rounded,
              label: l10n.actionSearch,
              background: colors.surface,
              size: 44,
              iconSize: 22,
              onTap: () => context.go('/finance'),
            ),
            const SizedBox(width: 8),
            OrreryIconButton(
              key: const Key('home-notifications'),
              icon: OrrerySymbols.notifications_rounded,
              label: l10n.homeNotifications,
              background: colors.surface,
              size: 44,
              iconSize: 22,
              onTap: () => showOrrerySnackBar(context, l10n.homeAllCaughtUp),
            ),
          ],
        ),
      ),
    );
  }
}
