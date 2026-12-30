import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/domain/ledger_math.dart';

/// Interactive four-bucket cash-flow chart. While privacy mode is on, bar
/// heights are neutral placeholders derived from no real data at all, so the
/// chart never leaks spending proportions. Unmasking animates to the real
/// values in one final transition.
class CashFlowChart extends StatefulWidget {
  const CashFlowChart({
    super.key,
    required this.buckets,
    required this.month,
    required this.languageCode,
    required this.privacy,
  });

  final List<CashFlowBucket> buckets;
  final DateTime month;
  final String languageCode;
  final bool privacy;

  @override
  State<CashFlowChart> createState() => _CashFlowChartState();
}

class _CashFlowChartState extends State<CashFlowChart> {
  int? _selected;

  String _bucketLabel(AppLocalizations l10n, int index) {
    switch (index) {
      case 0:
        return l10n.financeBucket1;
      case 1:
        return l10n.financeBucket2;
      case 2:
        return l10n.financeBucket3;
      default:
        return l10n.financeBucket4;
    }
  }

  void _selectFromDx(double dx, double width) {
    if (width <= 0 || widget.buckets.isEmpty) return;
    final int index = ((dx / width) * widget.buckets.length).floor().clamp(
      0,
      widget.buckets.length - 1,
    );
    if (index != _selected) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final int? selected = _selected;
    final CashFlowBucket? selectedBucket =
        selected == null || selected >= widget.buckets.length
        ? null
        : widget.buckets[selected];
    String amount(int minor) => widget.privacy
        ? l10n.amountMasked
        : Money.format(minor, widget.languageCode);

    int maxValue = 0;
    if (!widget.privacy) {
      for (final CashFlowBucket bucket in widget.buckets) {
        maxValue = math.max(maxValue, bucket.incomeMinor);
        maxValue = math.max(maxValue, bucket.expenseMinor);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AnimatedSwitcher(
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: selectedBucket == null
              ? const SizedBox.shrink(key: ValueKey<String>('none'))
              : Padding(
                  key: ValueKey<int>(selectedBucket.index),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    key: const Key('finance-chart-tooltip'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.soft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _bucketLabel(l10n, selectedBucket.index),
                          style: OrreryTypography.label(colors.ink),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 14,
                          runSpacing: 4,
                          children: <Widget>[
                            Text(
                              '${l10n.financeIncome} ${amount(selectedBucket.incomeMinor)}',
                              style: OrreryTypography.bodySmall(colors.good),
                            ),
                            Text(
                              '${l10n.financeExpense} ${amount(selectedBucket.expenseMinor)}',
                              style: OrreryTypography.bodySmall(colors.bad),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (TapDownDetails d) =>
                  _selectFromDx(d.localPosition.dx, width),
              onHorizontalDragUpdate: (DragUpdateDetails d) =>
                  _selectFromDx(d.localPosition.dx, width),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final CashFlowBucket bucket in widget.buckets)
                    Expanded(
                      child: _BucketColumn(
                        key: ValueKey<String>('finance-bucket-${bucket.index}'),
                        bucket: bucket,
                        label: _bucketLabel(l10n, bucket.index),
                        incomeText: amount(bucket.incomeMinor),
                        expenseText: amount(bucket.expenseMinor),
                        privacy: widget.privacy,
                        maxValue: maxValue,
                        selected: _selected == bucket.index,
                        onTap: () => setState(() => _selected = bucket.index),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        if (widget.privacy) ...<Widget>[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(OrrerySymbols.lock_rounded, size: 15, color: colors.muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.amountHidden,
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BucketColumn extends StatelessWidget {
  const _BucketColumn({
    super.key,
    required this.bucket,
    required this.label,
    required this.incomeText,
    required this.expenseText,
    required this.privacy,
    required this.maxValue,
    required this.selected,
    required this.onTap,
  });

  final CashFlowBucket bucket;
  final String label;
  final String incomeText;
  final String expenseText;
  final bool privacy;
  final int maxValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    const double chartHeight = 112;
    double ratio(int value) {
      if (privacy) {
        // Neutral placeholder proportions; independent of real values.
        return bucket.index.isEven ? 0.46 : 0.34;
      }
      if (maxValue <= 0 || value <= 0) return 0;
      return (value / maxValue).clamp(0.0, 1.0);
    }

    final double incomeRatio = ratio(bucket.incomeMinor);
    final double expenseRatio = ratio(bucket.expenseMinor);
    final double minBar = privacy ? 0.18 : 0.04;

    return Semantics(
      button: true,
      selected: selected,
      label: l10n.financeCashflowSemantics(label, incomeText, expenseText),
      excludeSemantics: true,
      child: OrreryPressable(
        onTap: onTap,
        semanticLabel: label,
        child: AnimatedScale(
          scale: selected ? 1.04 : 1,
          duration: OrreryMotion.of(context, OrreryMotion.fast),
          curve: OrreryMotion.enterCurve,
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: OrreryMotion.of(context, OrreryMotion.fast),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? colors.tint : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  height: chartHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: incomeRatio),
                            duration: OrreryMotion.of(
                              context,
                              privacy ? Duration.zero : OrreryMotion.chart,
                            ),
                            curve: OrreryMotion.curve(context),
                            builder:
                                (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Container(
                                  height: math.max(
                                    minBar * chartHeight,
                                    chartHeight * t,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.good.withValues(alpha: 0.88),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: expenseRatio),
                            duration: OrreryMotion.of(
                              context,
                              privacy ? Duration.zero : OrreryMotion.chart,
                            ),
                            curve: OrreryMotion.curve(context),
                            builder:
                                (
                                  BuildContext context,
                                  double t,
                                  Widget? child,
                                ) => Container(
                                  height: math.max(
                                    minBar * chartHeight,
                                    chartHeight * t,
                                  ),
                                  decoration: BoxDecoration(
                                    color: privacy
                                        ? colors.outline
                                        : colors.bad.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: OrreryTypography.labelSmall(
                    selected ? colors.brand : colors.muted,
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

class FinanceShortcutTile extends StatelessWidget {
  const FinanceShortcutTile({
    super.key,
    required this.label,
    required this.icon,
    required this.background,
    required this.iconColor,
    required this.onTap,
    this.soonLabel,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;
  final VoidCallback onTap;
  final String? soonLabel;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: soonLabel == null ? label : '$label, $soonLabel',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 25, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: OrreryTypography.label(colors.ink)
                  .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            if (soonLabel != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                soonLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: OrreryTypography.caption(colors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
