import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_elevation.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_feedback.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../../ledger/domain/ledger_math.dart';
import '../application/home_layout_controller.dart';

class BudgetHeroCard extends StatelessWidget {
  const BudgetHeroCard({
    super.key,
    required this.dailyLimitMinor,
    required this.spentTodayMinor,
    required this.reservedMinor,
    required this.availableMinor,
    required this.monthSpentMinor,
    required this.month,
    required this.privacy,
    required this.languageCode,
    required this.onSetBudget,
    required this.onOpenBreakdown,
    required this.onTogglePrivacy,
  });

  final int dailyLimitMinor;
  final int spentTodayMinor;
  final int reservedMinor;
  final int availableMinor;
  final int monthSpentMinor;
  final DateTime month;
  final bool privacy;
  final String languageCode;
  final VoidCallback onSetBudget;
  final VoidCallback onOpenBreakdown;
  final VoidCallback onTogglePrivacy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final double textFactor = MediaQuery.textScalerOf(context).scale(14) / 14;
    // Keep the decorative planet from sitting under large white text at 2×.
    final double artOpacity = textFactor >= 1.5 ? 0.35 : 0.92;

    if (dailyLimitMinor <= 0) {
      return OrreryCard(
        borderRadius: OrreryRadius.heroShape,
        padding: const EdgeInsets.all(20),
        onTap: onSetBudget,
        semanticLabel: l10n.homeBudgetSetTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.tint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.savings_rounded,
                    color: colors.brand,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.sectionBudget,
                    style: OrreryTypography.sectionTitle(colors.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.homeBudgetSetBody,
              style: OrreryTypography.bodySmall(colors.muted),
            ),
            const SizedBox(height: 14),
            OrreryPill(
              label: l10n.homeBudgetPrompt,
              icon: Icons.add_rounded,
              background: colors.brand,
              foreground: colors.onBrand,
              onTap: onSetBudget,
              semanticLabel: l10n.homeBudgetPrompt,
            ),
          ],
        ),
      );
    }

    final int usedToday = spentTodayMinor + reservedMinor;
    final double ratio = usageRatio(
      usedMinor: usedToday,
      limitMinor: dailyLimitMinor,
    );
    final String budgetText = l10n.homeOfBudget(
      privacy ? l10n.amountMasked : Money.format(dailyLimitMinor, languageCode),
    );
    final String usageText = l10n.homeBudgetUsage(
      formatMonthName(month, languageCode),
      privacy ? l10n.amountMasked : Money.format(monthSpentMinor, languageCode),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.82, -0.78),
          radius: 1.55,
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
                  count: 20,
                ),
              ),
            ),
          ),
          Positioned(
            right: -18,
            top: 2,
            child: IgnorePointer(
              child: Opacity(
                opacity: artOpacity,
                child: Image.asset(
                  'assets/images/orrery/saturn.webp',
                  width: 142,
                  height: 100,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.homeAvailableToday,
                        style: OrreryTypography.label(colors.onHero),
                      ),
                    ),
                    OrreryPressable(
                      onTap: onTogglePrivacy,
                      semanticLabel: privacy
                          ? l10n.privacyShow
                          : l10n.privacyHide,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          privacy
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          size: 20,
                          color: colors.onHero,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.only(right: 70),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: OrreryAnimatedMoney(
                        valueMinor: availableMinor,
                        languageCode: languageCode,
                        hidden: privacy,
                        hiddenText: l10n.amountMasked,
                        hiddenLabel: l10n.amountHidden,
                        animate: !privacy,
                        style: OrreryTypography.heroAmount(colors.onHero),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  budgetText,
                  style: OrreryTypography.bodySmall(colors.heroMuted),
                ),
                const SizedBox(height: 14),
                OrreryProgressBar(
                  value: ratio,
                  color: colors.heroProgress,
                  trackColor: colors.heroTrack,
                  hidden: privacy,
                  height: 8,
                  semanticLabel: privacy ? l10n.amountHidden : null,
                ),
                const SizedBox(height: 14),
                OrreryPressable(
                  onTap: onOpenBreakdown,
                  semanticLabel: l10n.budgetBreakdownTitle,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          usageText,
                          style: OrreryTypography.label(colors.heroMuted),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.heroMuted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.track,
    required this.color,
    required this.stroke,
  });

  final double value;
  final Color track;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - stroke) / 2;
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(center, radius, base);
    if (value <= 0) return;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value.clamp(0.0, 1.0),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.track != track ||
      oldDelegate.color != color ||
      oldDelegate.stroke != stroke;
}

class AgendaRing extends StatelessWidget {
  const AgendaRing({
    super.key,
    required this.done,
    required this.total,
    this.size = 52,
    this.stroke = 5,
  });

  final int done;
  final int total;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final double value = total <= 0 ? 0 : (done / total).clamp(0.0, 1.0);
    return Semantics(
      label: l10n.agendaProgressCount(done, total),
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value),
          duration: OrreryMotion.of(context, OrreryMotion.progress),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double t, Widget? child) {
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                CustomPaint(
                  size: Size.square(size),
                  painter: _RingPainter(
                    value: t,
                    track: colors.good.withValues(alpha: 0.22),
                    color: colors.good,
                    stroke: stroke,
                  ),
                ),
                Text(
                  '$done/$total',
                  style: OrreryTypography.amountSmall(colors.ink),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class AgendaProgressCard extends StatelessWidget {
  const AgendaProgressCard({
    super.key,
    required this.done,
    required this.total,
    this.bento = false,
    this.onTap,
  });

  final int done;
  final int total;
  final bool bento;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    if (bento) {
      return OrreryCard(
        color: colors.mint,
        borderRadius: OrreryRadius.mintCard,
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        semanticLabel: l10n.homeAgendaDone(done, total),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.homeAgendaProgress,
              style: OrreryTypography.labelSmall(colors.ink),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                AgendaRing(done: done, total: total, size: 46, stroke: 4.5),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.homeAgendaDone(done, total),
                    style: OrreryTypography.cardTitle(colors.ink)
                        .copyWith(fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return OrreryCard(
      color: colors.mint,
      borderRadius: OrreryRadius.mintCard,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          AgendaRing(done: done, total: total, size: 58, stroke: 5.5),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeAgendaProgress,
                  style: OrreryTypography.labelSmall(colors.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homeAgendaDone(done, total),
                  style: OrreryTypography.cardTitle(colors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    super.key,
    required this.totalBalanceMinor,
    required this.walletCount,
    required this.privacy,
    required this.languageCode,
    required this.onOpenFinance,
    required this.onAddWallet,
    this.bento = false,
  });

  final int totalBalanceMinor;
  final int walletCount;
  final bool privacy;
  final String languageCode;
  final VoidCallback onOpenFinance;
  final VoidCallback onAddWallet;
  final bool bento;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final Widget amount = OrreryAnimatedMoney(
      valueMinor: totalBalanceMinor,
      languageCode: languageCode,
      hidden: privacy,
      hiddenText: l10n.amountMasked,
      hiddenLabel: l10n.amountHidden,
      animate: !privacy,
      style: bento
          ? OrreryTypography.amountMedium(colors.ink)
          : OrreryTypography.amountLarge(colors.ink),
    );

    if (bento) {
      return OrreryCard(
        borderRadius: OrreryRadius.mintCard.copyWith(
          topLeft: const Radius.circular(26),
          bottomLeft: const Radius.circular(10),
        ),
        padding: const EdgeInsets.all(16),
        onTap: walletCount == 0 ? onAddWallet : onOpenFinance,
        semanticLabel: l10n.homeWalletBalance,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.homeWalletBalance,
              style: OrreryTypography.labelSmall(colors.muted),
            ),
            const SizedBox(height: 10),
            if (walletCount == 0) ...<Widget>[
              Text(
                l10n.homeWalletEmpty,
                style: OrreryTypography.bodySmall(colors.muted),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeWalletAddPrompt,
                style: OrreryTypography.label(colors.brand),
              ),
            ] else
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: amount,
              ),
          ],
        ),
      );
    }

    return OrreryCard(
      borderRadius: OrreryRadius.walletCard,
      padding: const EdgeInsets.all(18),
      onTap: walletCount == 0 ? onAddWallet : onOpenFinance,
      semanticLabel: l10n.homeWalletBalance,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_wallet_rounded,
              color: colors.brand,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeWalletBalance,
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
                const SizedBox(height: 2),
                if (walletCount == 0)
                  Text(
                    l10n.homeWalletEmpty,
                    style: OrreryTypography.bodySmall(colors.muted),
                  )
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: amount,
                  ),
              ],
            ),
          ),
          if (walletCount == 0)
            OrreryPill(
              label: l10n.homeWalletAddPrompt,
              icon: Icons.add_rounded,
              background: colors.tint,
              foreground: colors.brand,
              onTap: onAddWallet,
            )
          else
            Icon(Icons.chevron_right_rounded, color: colors.muted),
        ],
      ),
    );
  }
}

class OriInsightCard extends StatelessWidget {
  const OriInsightCard({super.key, required this.message, required this.onTap});

  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      color: colors.tint,
      borderRadius: OrreryRadius.card,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      semanticLabel: message,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(4),
            child: Image.asset(
              'assets/images/orrery/ori.webp',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: OrreryTypography.bodyStrong(colors.ink),
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: colors.ink, size: 20),
        ],
      ),
    );
  }
}

class HomeReorderSheet extends ConsumerWidget {
  const HomeReorderSheet({super.key});

  static IconData _iconFor(HomeSection section) {
    switch (section) {
      case HomeSection.budget:
        return Icons.savings_rounded;
      case HomeSection.agendaProgress:
        return Icons.donut_large_rounded;
      case HomeSection.walletBalance:
        return Icons.account_balance_wallet_rounded;
      case HomeSection.oriInsight:
        return Icons.auto_awesome_rounded;
      case HomeSection.todayAgenda:
        return Icons.event_available_rounded;
      case HomeSection.recentTransactions:
        return Icons.receipt_long_rounded;
    }
  }

  static String labelFor(AppLocalizations l10n, HomeSection section) {
    switch (section) {
      case HomeSection.budget:
        return l10n.sectionBudget;
      case HomeSection.agendaProgress:
        return l10n.sectionAgendaProgress;
      case HomeSection.walletBalance:
        return l10n.sectionWallet;
      case HomeSection.oriInsight:
        return l10n.sectionOri;
      case HomeSection.todayAgenda:
        return l10n.sectionTodayAgenda;
      case HomeSection.recentTransactions:
        return l10n.sectionRecent;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final List<HomeSection> sections = ref.watch(homeLayoutProvider);
    final HomeLayoutController controller = ref.read(
      homeLayoutProvider.notifier,
    );
    return OrrerySheetFrame(
      title: l10n.homeReorder,
      onClose: () => Navigator.of(context).pop(),
      closeLabel: l10n.actionClose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.homeReorderHint,
            style: OrreryTypography.bodySmall(colors.muted),
          ),
          const SizedBox(height: 12),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: sections.length,
            onReorderItem: controller.move,
            proxyDecorator:
                (Widget child, int index, Animation<double> animation) {
                  return Material(color: Colors.transparent, child: child);
                },
            itemBuilder: (BuildContext context, int index) {
              final HomeSection section = sections[index];
              return Padding(
                key: ValueKey<String>('reorder-${section.name}'),
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.soft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.outline),
                  ),
                  child: Row(
                    children: <Widget>[
                      ReorderableDragStartListener(
                        key: ValueKey<String>('reorder-handle-${section.name}'),
                        index: index,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.drag_handle_rounded,
                            color: colors.muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(_iconFor(section), size: 19, color: colors.brand),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          labelFor(l10n, section),
                          style: OrreryTypography.bodyStrong(colors.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          OrreryPressableButton(
            label: l10n.homeReorderReset,
            icon: Icons.restart_alt_rounded,
            onTap: controller.reset,
          ),
        ],
      ),
    );
  }
}

/// Small text action used inside sheets.
class OrreryPressableButton extends StatelessWidget {
  const OrreryPressableButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: colors.soft,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 18, color: colors.ink),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: OrreryTypography.label(colors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
