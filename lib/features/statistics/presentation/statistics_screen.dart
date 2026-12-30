import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../appearance/application/appearance_controller.dart';
import '../../ledger/application/ledger_providers.dart';
import '../../ledger/data/orrery_database.dart';
import '../../ledger/domain/ledger_math.dart';
import '../../ledger/domain/ledger_snapshot.dart';
import '../../ledger/presentation/ledger_labels.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = startOfMonth(ref.read(clockProvider)());
  }

  void _shiftMonth(int delta) {
    setState(() => _month = addMonths(_month, delta));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final AsyncValue<LedgerSnapshot> ledger = ref.watch(ledgerProvider);
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final double factor = MediaQuery.textScalerOf(context).scale(14) / 14;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
                  child: Row(
                    children: <Widget>[
                      OrreryIconButton(
                        key: const Key('statistics-back'),
                        icon: OrrerySymbols.arrow_back_rounded,
                        label: l10n.actionBack,
                        background: colors.surface,
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/finance');
                          }
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.statisticsTitle,
                            style: OrreryTypography.screenTitle(colors.ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ledger.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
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
                      final ({int incomeMinor, int expenseMinor}) totals =
                          monthTotalsMinor(snapshot.entries, _month);
                      final int netMinor =
                          totals.incomeMinor - totals.expenseMinor;
                      final Map<String, int> categories = categoryTotalsMinor(
                        snapshot.entries,
                        _month,
                      );
                      final List<int> daily = dailyExpenseTotalsMinor(
                        snapshot.entries,
                        _month,
                      );
                      final int activeDays = daily
                          .where((int amount) => amount > 0)
                          .length;
                      int peakDay = 0;
                      int peakAmount = 0;
                      for (int i = 0; i < daily.length; i++) {
                        if (daily[i] > peakAmount) {
                          peakAmount = daily[i];
                          peakDay = i + 1;
                        }
                      }
                      final int averageMinor = activeDays == 0
                          ? 0
                          : totals.expenseMinor ~/ activeDays;
                      final int maxDaily = daily.fold<int>(
                        0,
                        (int previous, int value) => math.max(previous, value),
                      );
                      final int transactionCount = snapshot.entries
                          .where(
                            (Entry entry) =>
                                entry.voidedAt == null &&
                                !isTransferKind(entry.kind) &&
                                entry.day.startsWith(monthKey(_month)),
                          )
                          .length;
                      final int maxCategory = categories.values.fold<int>(
                        0,
                        (int previous, int value) => math.max(previous, value),
                      );

                      return ListView(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          10,
                          20,
                          safeBottom + 28,
                        ),
                        children: <Widget>[
                          StaggeredEntrance(
                            index: 0,
                            offset: 8,
                            child: _MonthSwitcher(
                              month: _month,
                              languageCode: languageCode,
                              l10n: l10n,
                              onPrev: () => _shiftMonth(-1),
                              onNext: () => _shiftMonth(1),
                            ),
                          ),
                          const SizedBox(height: 20),
                          StaggeredEntrance(
                            index: 1,
                            offset: 10,
                            scaleFrom: 0.98,
                            child: _SummaryCard(
                              l10n: l10n,
                              languageCode: languageCode,
                              privacy: privacy,
                              netMinor: netMinor,
                              incomeMinor: totals.incomeMinor,
                              expenseMinor: totals.expenseMinor,
                              transactionCount: transactionCount,
                            ),
                          ),
                          const SizedBox(height: 22),
                          StaggeredEntrance(
                            index: 2,
                            offset: 12,
                            scaleFrom: 0.98,
                            child: OrreryCard(
                              borderRadius: BorderRadius.circular(28),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.statisticsByCategory,
                                      style: OrreryTypography.sectionTitle(
                                        colors.ink,
                                      ).copyWith(fontSize: 24),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (categories.isEmpty)
                                    Text(
                                      l10n.statisticsByCategoryEmpty,
                                      style: OrreryTypography.bodySmall(
                                        colors.muted,
                                      ),
                                    )
                                  else
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        for (
                                          int ci = 0;
                                          ci < categories.entries.length;
                                          ci++
                                        )
                                          StaggeredEntrance(
                                            key: ValueKey<String>(
                                              'statistics-category-${categories.entries.elementAt(ci).key}',
                                            ),
                                            index: ci + 1,
                                            offset: 8,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 12,
                                              ),
                                              child: _CategoryRow(
                                                categoryKey: categories.entries
                                                    .elementAt(ci)
                                                    .key,
                                                amountMinor: categories.entries
                                                    .elementAt(ci)
                                                    .value,
                                                maxMinor: maxCategory,
                                                languageCode: languageCode,
                                                privacy: privacy,
                                                l10n: l10n,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          StaggeredEntrance(
                            index: 3,
                            offset: 12,
                            scaleFrom: 0.98,
                            child: OrreryCard(
                              borderRadius: BorderRadius.circular(28),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      l10n.statisticsDaily,
                                      style: OrreryTypography.sectionTitle(
                                        colors.ink,
                                      ).copyWith(fontSize: 24),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (totals.expenseMinor == 0)
                                    Text(
                                      l10n.statisticsDailyEmpty,
                                      style: OrreryTypography.bodySmall(
                                        colors.muted,
                                      ),
                                    )
                                  else ...<Widget>[
                                    _DailyBars(
                                      daily: daily,
                                      maxDaily: maxDaily,
                                      privacy: privacy,
                                      highlightDay: privacy ? 0 : peakDay,
                                    ),
                                    const SizedBox(height: 10),
                                    if (privacy)
                                      Row(
                                        children: <Widget>[
                                          Icon(
                                            OrrerySymbols.lock_rounded,
                                            size: 15,
                                            color: colors.muted,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              l10n.amountHidden,
                                              style:
                                                  OrreryTypography.labelSmall(
                                                    colors.muted,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      )
                                    else ...<Widget>[
                                      Text(
                                        l10n.statisticsPeakDay(
                                          formatShortDate(
                                            DateTime(
                                              _month.year,
                                              _month.month,
                                              peakDay,
                                            ),
                                            languageCode,
                                          ),
                                          Money.format(
                                            peakAmount,
                                            languageCode,
                                          ),
                                        ),
                                        style: OrreryTypography.bodySmall(
                                          colors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.statisticsAveragePerDay(
                                          Money.format(
                                            averageMinor,
                                            languageCode,
                                          ),
                                        ),
                                        style: OrreryTypography.bodySmall(
                                          colors.muted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (factor > 1.6) const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({
    required this.month,
    required this.languageCode,
    required this.l10n,
    required this.onPrev,
    required this.onNext,
  });

  final DateTime month;
  final String languageCode;
  final AppLocalizations l10n;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: <Widget>[
          OrreryPressable(
            key: const Key('statistics-period-prev'),
            onTap: onPrev,
            semanticLabel: l10n.financePeriodPrev,
            child: SizedBox(
              width: 52,
              height: 54,
              child: Icon(
                OrrerySymbols.chevron_left_rounded,
                size: 24,
                color: colors.muted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              formatMonthYear(month, languageCode),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.label(colors.ink)
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          OrreryPressable(
            key: const Key('statistics-period-next'),
            onTap: onNext,
            semanticLabel: l10n.financePeriodNext,
            child: SizedBox(
              width: 52,
              height: 54,
              child: Icon(
                OrrerySymbols.chevron_right_rounded,
                size: 24,
                color: colors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.l10n,
    required this.languageCode,
    required this.privacy,
    required this.netMinor,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.transactionCount,
  });

  final AppLocalizations l10n;
  final String languageCode;
  final bool privacy;
  final int netMinor;
  final int incomeMinor;
  final int expenseMinor;
  final int transactionCount;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color netColor = netMinor >= 0 ? colors.good : colors.bad;
    return Column(
      key: const Key('statistics-summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.statisticsNet,
          style: OrreryTypography.body(colors.muted)
              .copyWith(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            privacy
                ? l10n.amountMasked
                : Money.format(netMinor, languageCode, showPlus: true),
            style: OrreryTypography.balanceLarge(colors.ink),
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          children: <Widget>[
            Text(
              '${l10n.financeIncome} ${privacy ? l10n.amountMasked : Money.format(incomeMinor, languageCode)}',
              style: OrreryTypography.label(colors.good)
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              '${l10n.statisticsSpending} ${privacy ? l10n.amountMasked : Money.format(expenseMinor, languageCode)}',
              style: OrreryTypography.label(netColor)
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          privacy
              ? l10n.amountHidden
              : l10n.statisticsTransactionCount(transactionCount),
          style: OrreryTypography.labelSmall(colors.muted),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.categoryKey,
    required this.amountMinor,
    required this.maxMinor,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
  });

  final String categoryKey;
  final int amountMinor;
  final int maxMinor;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final double ratio = maxMinor <= 0 ? 0 : amountMinor / maxMinor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                categoryIcon(categoryKey),
                size: 19,
                color: colors.ink,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                localizedCategory(l10n, categoryKey),
                style: OrreryTypography.bodyStrong(colors.ink),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              privacy
                  ? l10n.amountMasked
                  : Money.format(amountMinor, languageCode),
              style: OrreryTypography.amountSmall(colors.ink),
            ),
          ],
        ),
        const SizedBox(height: 8),
        OrreryProgressBar(
          value: ratio,
          color: colors.brand,
          trackColor: colors.soft,
          height: 8,
          hidden: privacy,
          semanticLabel: localizedCategory(l10n, categoryKey),
        ),
      ],
    );
  }
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({
    required this.daily,
    required this.maxDaily,
    required this.privacy,
    required this.highlightDay,
  });

  final List<int> daily;
  final int maxDaily;
  final bool privacy;
  final int highlightDay;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return SizedBox(
      height: 112,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int i = 0; i < daily.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: privacy
                                ? (i.isEven ? 0.42 : 0.28)
                                : (maxDaily <= 0 || daily[i] <= 0
                                      ? 0.03
                                      : (daily[i] / maxDaily).clamp(0.06, 1.0)),
                          ),
                          duration: OrreryMotion.of(
                            context,
                            OrreryMotion.chart,
                          ),
                          curve: Curves.easeOutCubic,
                          builder:
                              (BuildContext context, double t, Widget? child) {
                                return FractionallySizedBox(
                                  heightFactor: t,
                                  child: child,
                                );
                              },
                          child: Container(
                            key: ValueKey<String>('statistics-day-${i + 1}'),
                            decoration: BoxDecoration(
                              color: privacy
                                  ? colors.outline
                                  : (i + 1 == highlightDay
                                        ? colors.brand
                                        : daily[i] > 0
                                        ? colors.tint
                                        : colors.soft),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
