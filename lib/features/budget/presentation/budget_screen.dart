import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = startOfMonth(ref.read(clockProvider)());
  }

  void _shiftMonth(int delta) {
    setState(() => _month = addMonths(_month, delta));
  }

  Future<void> _openEditor(LedgerSnapshot snapshot, String month) async {
    final String? result = await showDialog<String>(
      context: context,
      barrierColor: context.colors.scrim,
      builder: (BuildContext dialogContext) => _BudgetEditorDialog(
        repository: ref.read(activeLedgerRepositoryProvider),
        month: month,
        existing: monthlyBudgetOf(snapshot.monthlyBudgets, month),
        existingAllocations: allocationsForMonth(
          snapshot.budgetAllocations,
          month,
        ),
      ),
    );
    if (result != null && mounted) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      showOrrerySnackBar(
        context,
        result == 'deleted' ? l10n.budgetDeletedToast : l10n.budgetSavedToast,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final bool privacy = ref.watch(
      appearanceControllerProvider.select((s) => s.privacyMode),
    );
    final String month = monthKey(_month);

    return PlanningScreenFrame(
      title: l10n.budgetTitle,
      backKey: const Key('budget-back'),
      addKey: const Key('budget-edit'),
      addLabel: l10n.budgetEditAction,
      onAdd: () {
        final AsyncValue<LedgerSnapshot> ledger = ref.read(ledgerProvider);
        final LedgerSnapshot? snapshot = ledger.value;
        if (snapshot != null) unawaited(_openEditor(snapshot, month));
      },
      builder: (BuildContext context, LedgerSnapshot snapshot) {
        final MonthlyBudget? budget = monthlyBudgetOf(
          snapshot.monthlyBudgets,
          month,
        );
        final List<BudgetAllocation> allocations = allocationsForMonth(
          snapshot.budgetAllocations,
          month,
        );
        final int spentMinor = budgetTotalSpentMinor(snapshot.entries, month);
        final int? totalLimit = budget?.totalLimitMinor;

        return ListView(
          padding: EdgeInsets.fromLTRB(20, 10, 20, safeBottom + 28),
          children: <Widget>[
            _BudgetMonthSwitcher(
              month: _month,
              languageCode: languageCode,
              l10n: l10n,
              onPrev: () => _shiftMonth(-1),
              onNext: () => _shiftMonth(1),
            ),
            const SizedBox(height: 12),
            if (budget == null)
              _EmptyBudgetSummary(
                l10n: l10n,
                languageCode: languageCode,
                privacy: privacy,
                spentMinor: spentMinor,
              )
            else
              _BudgetSummaryHero(
                budget: budget,
                spentMinor: spentMinor,
                languageCode: languageCode,
                privacy: privacy,
                l10n: l10n,
              ),
            const SizedBox(height: 14),
            _BudgetLinks(
              l10n: l10n,
              onBills: () => context.push('/bills'),
              onWishlist: () => context.push('/wishlist'),
            ),
            const SizedBox(height: 18),
            if (budget == null)
              OrreryEmptyState(
                key: const Key('budget-empty'),
                icon: OrrerySymbols.account_balance_wallet_rounded,
                title: l10n.budgetEmptyTitle,
                body: l10n.budgetEmptyBody,
                actionLabel: l10n.budgetCreateAction,
                onAction: () => unawaited(_openEditor(snapshot, month)),
              )
            else ...<Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.budgetCategoriesTitle,
                        style: OrreryTypography.sectionTitle(colors.ink),
                      ),
                    ),
                  ),
                  OrreryPill(
                    key: const Key('budget-edit-categories'),
                    label: l10n.budgetEditAction,
                    icon: OrrerySymbols.edit_rounded,
                    background: colors.tint,
                    foreground: colors.brand,
                    onTap: () => unawaited(_openEditor(snapshot, month)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (allocations.isEmpty)
                OrreryCard(
                  key: const Key('budget-no-categories'),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.budgetNoCategories,
                    style: OrreryTypography.bodySmall(colors.muted),
                  ),
                )
              else
                _BudgetCategoryCard(
                  allocations: allocations,
                  entries: snapshot.entries,
                  month: month,
                  languageCode: languageCode,
                  privacy: privacy,
                  l10n: l10n,
                ),
              if (totalLimit != null) ...<Widget>[
                const SizedBox(height: 12),
                _SpentTotalCard(
                  spentMinor: spentMinor,
                  totalLimitMinor: totalLimit,
                  languageCode: languageCode,
                  privacy: privacy,
                  l10n: l10n,
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _BudgetMonthSwitcher extends StatelessWidget {
  const _BudgetMonthSwitcher({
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
    return Row(
      children: <Widget>[
        OrreryIconButton(
          key: const Key('budget-prev-month'),
          icon: OrrerySymbols.chevron_left_rounded,
          label: l10n.budgetMonthPrev,
          background: colors.surface,
          onTap: onPrev,
        ),
        Expanded(
          child: Text(
            formatMonthYear(month, languageCode),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: OrreryTypography.sectionTitle(colors.ink),
          ),
        ),
        OrreryIconButton(
          key: const Key('budget-next-month'),
          icon: OrrerySymbols.chevron_right_rounded,
          label: l10n.budgetMonthNext,
          background: colors.surface,
          onTap: onNext,
        ),
      ],
    );
  }
}

class _EmptyBudgetSummary extends StatelessWidget {
  const _EmptyBudgetSummary({
    required this.l10n,
    required this.languageCode,
    required this.privacy,
    required this.spentMinor,
  });

  final AppLocalizations l10n;
  final String languageCode;
  final bool privacy;
  final int spentMinor;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      key: const Key('budget-summary-empty'),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          PlanIconBadge(
            icon: OrrerySymbols.savings_rounded,
            background: colors.tint,
            foreground: colors.brand,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.budgetSpentThisMonth,
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  privacy
                      ? l10n.amountMasked
                      : Money.format(spentMinor, languageCode),
                  style: OrreryTypography.amountMedium(colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetSummaryHero extends StatelessWidget {
  const _BudgetSummaryHero({
    required this.budget,
    required this.spentMinor,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
  });

  final MonthlyBudget budget;
  final int spentMinor;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final int limit = budget.totalLimitMinor;
    final int available = budgetAvailableMinor(
      totalLimitMinor: limit,
      spentMinor: spentMinor,
    );
    final bool over = available < 0;
    final BudgetHealth health = budgetHealth(
      spentMinor: spentMinor,
      limitMinor: limit,
    );
    final double ratio = budgetUsageRatio(
      spentMinor: spentMinor,
      limitMinor: limit,
    );
    final String headline = over
        ? Money.format(available.abs(), languageCode)
        : privacy
        ? l10n.amountMasked
        : Money.format(available, languageCode);
    final String? badge = switch (health) {
      BudgetHealth.warning when budget.warnAt80 => l10n.budgetWarningBadge,
      BudgetHealth.reached when budget.warnAtLimit => l10n.budgetReachedBadge,
      BudgetHealth.over when budget.warnAtLimit => l10n.budgetOverBadge,
      _ => null,
    };

    return Container(
      key: const Key('budget-summary'),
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
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      over ? l10n.budgetOverBadge : l10n.budgetAvailableLabel,
                      style: OrreryTypography.label(colors.heroMuted),
                    ),
                  ),
                  if (badge != null)
                    OrreryBadge(
                      label: badge,
                      background: colors.onHero.withValues(alpha: 0.16),
                      foreground: colors.onHero,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  privacy ? l10n.amountMasked : headline,
                  style: OrreryTypography.heroAmount(colors.onHero),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                privacy
                    ? l10n.amountHidden
                    : l10n.budgetOfTotal(Money.format(limit, languageCode)),
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 14),
              OrreryProgressBar(
                value: ratio,
                color: colors.onHero,
                trackColor: colors.onHero.withValues(alpha: 0.22),
                height: 8,
                hidden: privacy,
                semanticLabel: l10n.budgetTitle,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _HeroStatChip(
                    label: l10n.budgetUsedLabel,
                    value: privacy
                        ? l10n.amountMasked
                        : Money.format(spentMinor, languageCode),
                  ),
                  _HeroStatChip(
                    label: l10n.budgetOverviewLabel,
                    value: privacy
                        ? l10n.amountMasked
                        : Money.format(limit, languageCode),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({required this.label, required this.value});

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

class _BudgetLinks extends StatelessWidget {
  const _BudgetLinks({
    required this.l10n,
    required this.onBills,
    required this.onWishlist,
  });

  final AppLocalizations l10n;
  final VoidCallback onBills;
  final VoidCallback onWishlist;

  @override
  Widget build(BuildContext context) {
    final bool stacked = planStackedLayout(context);
    final Widget bills = _BudgetLinkCard(
      key: const Key('budget-open-bills'),
      icon: OrrerySymbols.receipt_long_rounded,
      label: l10n.budgetViewBills,
      onTap: onBills,
    );
    final Widget wishlist = _BudgetLinkCard(
      key: const Key('budget-open-wishlist'),
      icon: OrrerySymbols.favorite_rounded,
      label: l10n.budgetViewWishlist,
      onTap: onWishlist,
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[bills, const SizedBox(height: 10), wishlist],
      );
    }
    return Row(
      children: <Widget>[
        Expanded(child: bills),
        const SizedBox(width: 10),
        Expanded(child: wishlist),
      ],
    );
  }
}

class _BudgetLinkCard extends StatelessWidget {
  const _BudgetLinkCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      semanticLabel: label,
      child: Row(
        children: <Widget>[
          PlanIconBadge(
            icon: icon,
            background: colors.tint,
            foreground: colors.brand,
            size: 34,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.label(colors.ink),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            OrrerySymbols.chevron_right_rounded,
            color: colors.muted,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _BudgetCategoryCard extends StatelessWidget {
  const _BudgetCategoryCard({
    required this.allocations,
    required this.entries,
    required this.month,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
  });

  final List<BudgetAllocation> allocations;
  final List<Entry> entries;
  final String month;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final Map<String, int> spentByCategory = budgetSpentByCategory(
      entries,
      month,
    );
    return OrreryCard(
      key: const Key('budget-categories'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < allocations.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 16),
            _BudgetCategoryRow(
              allocation: allocations[i],
              spentMinor: spentByCategory[allocations[i].category] ?? 0,
              languageCode: languageCode,
              privacy: privacy,
              l10n: l10n,
            ),
          ],
        ],
      ),
    );
  }
}

class _BudgetCategoryRow extends StatelessWidget {
  const _BudgetCategoryRow({
    required this.allocation,
    required this.spentMinor,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
  });

  final BudgetAllocation allocation;
  final int spentMinor;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final String category = allocation.category;
    final int limit = allocation.limitMinor;
    final BudgetHealth health = budgetHealth(
      spentMinor: spentMinor,
      limitMinor: limit,
    );
    final Color barColor = switch (health) {
      BudgetHealth.normal => colors.brand,
      BudgetHealth.warning => colors.warn,
      BudgetHealth.reached || BudgetHealth.over => colors.bad,
    };
    final ({Color foreground, Color background}) accent = budgetCategoryColors(
      colors,
      category,
    );
    final String name = localizedCategory(l10n, category);
    final bool stacked = planStackedLayout(context);
    final Widget amount = Text(
      privacy
          ? l10n.amountHidden
          : l10n.budgetCategorySpentOf(
              Money.format(spentMinor, languageCode),
              Money.format(limit, languageCode),
            ),
      style: OrreryTypography.bodySmall(colors.muted),
      textAlign: stacked ? TextAlign.start : TextAlign.end,
    );
    return Column(
      key: ValueKey<String>('budget-category-$category'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            PlanIconBadge(
              icon: categoryIcon(category),
              background: accent.background,
              foreground: accent.foreground,
              size: 38,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, style: OrreryTypography.cardTitle(colors.ink)),
                  if (!stacked) ...<Widget>[const SizedBox(height: 2), amount],
                ],
              ),
            ),
            if (stacked) ...<Widget>[
              const SizedBox(width: 8),
              Flexible(child: amount),
            ],
          ],
        ),
        const SizedBox(height: 10),
        OrreryProgressBar(
          value: budgetUsageRatio(spentMinor: spentMinor, limitMinor: limit),
          color: barColor,
          trackColor: colors.soft,
          height: 8,
          hidden: privacy,
          semanticLabel: name,
        ),
      ],
    );
  }
}

class _SpentTotalCard extends StatelessWidget {
  const _SpentTotalCard({
    required this.spentMinor,
    required this.totalLimitMinor,
    required this.languageCode,
    required this.privacy,
    required this.l10n,
  });

  final int spentMinor;
  final int totalLimitMinor;
  final String languageCode;
  final bool privacy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      key: const Key('budget-spent-total'),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.budgetSpentThisMonth,
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  privacy
                      ? l10n.amountMasked
                      : l10n.budgetCategorySpentOf(
                          Money.format(spentMinor, languageCode),
                          Money.format(totalLimitMinor, languageCode),
                        ),
                  style: OrreryTypography.amountSmall(colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetEditorDialog extends StatefulWidget {
  const _BudgetEditorDialog({
    required this.repository,
    required this.month,
    required this.existing,
    required this.existingAllocations,
  });

  final LedgerRepository repository;
  final String month;
  final MonthlyBudget? existing;
  final List<BudgetAllocation> existingAllocations;

  @override
  State<_BudgetEditorDialog> createState() => _BudgetEditorDialogState();
}

class _BudgetEditorDialogState extends State<_BudgetEditorDialog> {
  late final TextEditingController _total;
  late final Map<String, TextEditingController> _categoryControllers;
  late bool _warnAt80;
  late bool _warnAtLimit;
  bool _totalInvalid = false;
  bool _allocationsOver = false;
  bool _allocationInvalid = false;
  bool _formError = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final MonthlyBudget? existing = widget.existing;
    _total = TextEditingController(
      text: existing == null
          ? ''
          : Money.minorToEditableWhole(existing.totalLimitMinor),
    );
    final Map<String, int> limits = allocationLimitsOf(
      widget.existingAllocations,
    );
    _categoryControllers = <String, TextEditingController>{
      for (final String category in budgetCategoryKeys)
        category: TextEditingController(
          text: (limits[category] ?? 0) > 0
              ? Money.minorToEditableWhole(limits[category]!)
              : '',
        ),
    };
    _warnAt80 = existing?.warnAt80 ?? true;
    _warnAtLimit = existing?.warnAtLimit ?? true;
  }

  @override
  void dispose() {
    _total.dispose();
    for (final TextEditingController controller
        in _categoryControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final int? total = wholeDigitsToMinor(_total.text);
    bool allocationInvalid = false;
    int allocationTotal = 0;
    final Map<String, int> allocations = <String, int>{};
    for (final MapEntry<String, TextEditingController> entry
        in _categoryControllers.entries) {
      final String raw = entry.value.text.trim();
      if (raw.isEmpty) {
        allocations[entry.key] = 0;
        continue;
      }
      final int? minor = wholeDigitsToMinor(raw);
      if (minor == null) {
        allocationInvalid = true;
        break;
      }
      allocations[entry.key] = minor;
      allocationTotal += minor;
    }
    final bool totalInvalid = total == null;
    if (!totalInvalid && allocationTotal > total) {
      allocationInvalid = false;
    }
    if (totalInvalid || allocationInvalid) {
      setState(() {
        _totalInvalid = totalInvalid;
        _allocationInvalid = allocationInvalid;
        _allocationsOver = false;
        _formError = false;
      });
      return;
    }
    final bool over = allocationTotal > total;
    if (over) {
      setState(() {
        _totalInvalid = false;
        _allocationInvalid = false;
        _allocationsOver = true;
        _formError = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _totalInvalid = false;
      _allocationInvalid = false;
      _allocationsOver = false;
      _formError = false;
    });
    try {
      await widget.repository.saveMonthlyBudget(
        month: widget.month,
        totalLimitMinor: total,
        allocations: allocations,
        warnAt80: _warnAt80,
        warnAtLimit: _warnAtLimit,
      );
      if (!mounted) return;
      Navigator.of(context).pop('saved');
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = true;
      });
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = formatMonthYear(
      monthFromKey(widget.month),
      Localizations.localeOf(context).languageCode,
    );
    final bool confirmed = await showPlanDeleteConfirm(context, name: name);
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.repository.deleteMonthlyBudget(widget.month);
      if (!mounted) return;
      Navigator.of(context).pop('deleted');
    } on Object {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _formError = true;
      });
      showOrrerySnackBar(context, l10n.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final String languageCode = Localizations.localeOf(context).languageCode;
    final bool editing = widget.existing != null;
    return OrreryDialog(
      title: editing ? l10n.budgetEditorTitleEdit : l10n.budgetEditorTitleNew,
      icon: OrrerySymbols.savings_rounded,
      actions: <Widget>[
        if (editing)
          OrreryGhostButton(
            key: const Key('budget-editor-delete'),
            label: l10n.budgetEditorDelete,
            onPressed: _busy ? null : _delete,
          ),
        OrreryGhostButton(
          label: l10n.actionCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop<String>(),
        ),
        OrreryPrimaryButton(
          key: const Key('budget-editor-save'),
          label: l10n.budgetEditorSave,
          expanded: false,
          busy: _busy,
          onPressed: _busy ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.budgetEditorMonth,
            style: OrreryTypography.labelSmall(colors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            formatMonthYear(monthFromKey(widget.month), languageCode),
            style: OrreryTypography.cardTitle(colors.ink),
          ),
          const SizedBox(height: 14),
          OrreryTextField(
            controller: _total,
            fieldKey: const Key('budget-total-field'),
            label: l10n.budgetEditorTotal,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            textInputAction: TextInputAction.next,
            errorText: _totalInvalid
                ? l10n.budgetEditorTotalInvalid
                : _allocationsOver
                ? l10n.budgetEditorAllocationsOver
                : null,
            onChanged: (_) {
              if (_totalInvalid || _allocationsOver) {
                setState(() {
                  _totalInvalid = false;
                  _allocationsOver = false;
                });
              }
            },
          ),
          const SizedBox(height: 14),
          Text(
            l10n.budgetEditorAllocations,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 8),
          for (final String category in budgetCategoryKeys)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrreryTextField(
                controller: _categoryControllers[category],
                fieldKey: ValueKey<String>('budget-cat-$category'),
                label: localizedCategory(l10n, category),
                hint: l10n.planOptionalHint,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (_) {
                  if (_allocationInvalid || _allocationsOver || _formError) {
                    setState(() {
                      _allocationInvalid = false;
                      _allocationsOver = false;
                      _formError = false;
                    });
                  }
                },
              ),
            ),
          if (_allocationInvalid) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              l10n.planInvalidAmount,
              style: OrreryTypography.labelSmall(colors.bad),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.budgetEditorWarnings,
            style: OrreryTypography.label(colors.ink),
          ),
          const SizedBox(height: 4),
          KeyedSubtree(
            key: const Key('budget-warn-80'),
            child: OrrerySwitchRow(
              title: l10n.budgetEditorWarn80,
              value: _warnAt80,
              onChanged: _busy
                  ? null
                  : (bool value) => setState(() => _warnAt80 = value),
            ),
          ),
          KeyedSubtree(
            key: const Key('budget-warn-limit'),
            child: OrrerySwitchRow(
              title: l10n.budgetEditorWarnLimit,
              value: _warnAtLimit,
              onChanged: _busy
                  ? null
                  : (bool value) => setState(() => _warnAtLimit = value),
            ),
          ),
          if (_formError) ...<Widget>[
            const SizedBox(height: 10),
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
