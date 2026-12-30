import 'dart:math' as math;
import 'dart:ui' show PathMetric, PathMetrics;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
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
    final double artOpacity = textFactor >= 1.5 ? 0.35 : 1;

    if (dailyLimitMinor <= 0) {
      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.85, -0.75),
            radius: 1.45,
            colors: <Color>[colors.heroStart, colors.heroEnd],
          ),
          borderRadius: OrreryRadius.heroShape,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.homeBudgetSetTitle,
              style: OrreryTypography.label(colors.onHero),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeBudgetSetBody,
              style: OrreryTypography.bodySmall(colors.heroMuted),
            ),
            const SizedBox(height: 14),
            OrreryPressable(
              onTap: onSetBudget,
              semanticLabel: l10n.homeBudgetPrompt,
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.onHero,
                  borderRadius: OrreryRadius.pillShape,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      OrrerySymbols.add_rounded,
                      size: 18,
                      color: colors.heroEnd,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.homeBudgetPrompt,
                        style: OrreryTypography.label(colors.heroEnd),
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
          radius: 1.45,
          colors: <Color>[colors.heroStart, colors.heroEnd],
        ),
        borderRadius: OrreryRadius.heroShape,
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
          Positioned(
            right: -12,
            top: 20,
            child: IgnorePointer(
              child: Opacity(
                opacity: artOpacity,
                child: Image.asset(
                  'assets/images/orrery/saturn.webp',
                  width: 142,
                  height: 124,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        l10n.homeAvailableToday,
                        style: OrreryTypography.button(
                          colors.onHero,
                        ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 4),
                    OrreryPressable(
                      key: const Key('home-privacy'),
                      onTap: onTogglePrivacy,
                      semanticLabel: privacy
                          ? l10n.privacyShow
                          : l10n.privacyHide,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                          privacy
                              ? OrrerySymbols.visibility_off_rounded
                              : OrrerySymbols.visibility_rounded,
                          size: 20,
                          color: colors.onHero.withValues(alpha: 0.88),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(right: 90),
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
                const SizedBox(height: 2),
                Text(
                  budgetText,
                  style: OrreryTypography.body(colors.heroMuted)
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                OrreryProgressBar(
                  value: ratio,
                  color: colors.heroProgress,
                  trackColor: colors.heroTrack,
                  hidden: privacy,
                  height: 8,
                  semanticLabel: privacy ? l10n.amountHidden : null,
                ),
                const SizedBox(height: 10),
                OrreryPressable(
                  onTap: onOpenBreakdown,
                  semanticLabel: l10n.budgetBreakdownTitle,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          usageText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrreryTypography.label(
                            colors.heroMuted,
                          ).copyWith(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        OrrerySymbols.keyboard_arrow_down_rounded,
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
    this.size = 58,
    this.stroke = 6,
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
                    track: Color.alphaBlend(
                      colors.good.withValues(alpha: 0.16),
                      colors.mint,
                    ),
                    color: colors.good,
                    stroke: stroke,
                  ),
                ),
                Text(
                  '$done/$total',
                  style: OrreryTypography.label(colors.onMint)
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w700),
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
    this.onReorder,
  });

  final int done;
  final int total;
  final bool bento;
  final VoidCallback? onTap;
  final VoidCallback? onReorder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    if (bento) {
      return SizedBox(
        height: 122,
        child: OrreryCard(
          color: colors.mint,
          borderRadius: OrreryRadius.mintCard,
          padding: const EdgeInsets.all(16),
          onTap: onTap,
          semanticLabel: l10n.homeAgendaDone(done, total),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.agendaTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.sectionTitle(colors.onMint)
                          .copyWith(fontSize: 18),
                    ),
                  ),
                  if (onReorder != null)
                    OrreryPressable(
                      key: const Key('home-reorder'),
                      onTap: onReorder,
                      semanticLabel: l10n.homeReorder,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          OrrerySymbols.north_east_rounded,
                          size: 19,
                          color: colors.good,
                        ),
                      ),
                    )
                  else
                    Icon(
                      OrrerySymbols.north_east_rounded,
                      size: 18,
                      color: colors.good,
                    ),
                ],
              ),
              const Spacer(),
              Row(
                children: <Widget>[
                  AgendaRing(done: done, total: total, size: 58, stroke: 6),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.homeAgendaDone(done, total),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.label(colors.onMint)
                          .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return OrreryCard(
      color: colors.mint,
      borderRadius: OrreryRadius.mintCard,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          AgendaRing(done: done, total: total, size: 58, stroke: 6),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.homeAgendaProgress,
                  style: OrreryTypography.labelSmall(colors.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.homeAgendaDone(done, total),
                  style: OrreryTypography.cardTitle(colors.onMint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({required this.color, this.progress = 1});

  final Color color;
  final double progress;

  static const List<Offset> _points = <Offset>[
    Offset(0, 0.86),
    Offset(0.11, 0.66),
    Offset(0.22, 0.72),
    Offset(0.35, 0.52),
    Offset(0.46, 0.8),
    Offset(0.58, 0.5),
    Offset(0.68, 0.3),
    Offset(0.78, 0.48),
    Offset(0.89, 0.24),
    Offset(1, 0.1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path();
    for (int i = 0; i < _points.length; i++) {
      final Offset p = _points[i];
      final double x = p.dx * size.width;
      final double y = p.dy * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final double t = progress.clamp(0.0, 1.0);
    if (t <= 0) return;
    if (t >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    final PathMetrics metrics = path.computeMetrics();
    for (final PathMetric metric in metrics) {
      canvas.drawPath(metric.extractPath(0, metric.length * t), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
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
                .copyWith(fontSize: 19, fontWeight: FontWeight.w600)
          : OrreryTypography.amountLarge(colors.ink),
    );

    if (bento) {
      return SizedBox(
        height: 112,
        child: OrreryCard(
          borderRadius: BorderRadius.circular(26),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          onTap: walletCount == 0 ? onAddWallet : onOpenFinance,
          semanticLabel: l10n.homeWalletBalance,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.homeWalletBalance,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrreryTypography.label(colors.muted)
                          .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(
                    OrrerySymbols.account_balance_wallet_rounded,
                    size: 18,
                    color: colors.brand,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (walletCount == 0)
                Expanded(
                  child: Text(
                    l10n.homeWalletAddPrompt,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: OrreryTypography.bodySmall(colors.brand),
                  ),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: amount,
                ),
              const Spacer(),
              SizedBox(
                height: 23,
                width: double.infinity,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: OrreryMotion.of(context, OrreryMotion.chart),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double t, Widget? child) {
                    return CustomPaint(
                      painter: _SparklinePainter(
                        color: privacy ? colors.muted : colors.brand,
                        progress: t,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return OrreryCard(
      borderRadius: BorderRadius.circular(26),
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
              OrrerySymbols.account_balance_wallet_rounded,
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
              icon: OrrerySymbols.add_rounded,
              background: colors.tint,
              foreground: colors.brand,
              onTap: onAddWallet,
            )
          else
            Icon(OrrerySymbols.chevron_right_rounded, color: colors.muted),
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
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: message,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: colors.tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              OrrerySymbols.wand_stars_rounded,
              size: 22,
              color: colors.brand,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.label(colors.onTint)
                    .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              OrrerySymbols.keyboard_arrow_down_rounded,
              color: colors.brand,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class HomeReorderSheet extends ConsumerWidget {
  const HomeReorderSheet({super.key});

  static IconData _iconFor(HomeSection section) {
    switch (section) {
      case HomeSection.budget:
        return OrrerySymbols.savings_rounded;
      case HomeSection.agendaProgress:
        return OrrerySymbols.donut_large_rounded;
      case HomeSection.walletBalance:
        return OrrerySymbols.account_balance_wallet_rounded;
      case HomeSection.oriInsight:
        return OrrerySymbols.auto_awesome_rounded;
      case HomeSection.info:
        return OrrerySymbols.info_rounded;
      case HomeSection.todayAgenda:
        return OrrerySymbols.event_available_rounded;
      case HomeSection.recentTransactions:
        return OrrerySymbols.receipt_long_rounded;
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
      case HomeSection.info:
        return l10n.sectionInfo;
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
    final HomeLayoutState layout = ref.watch(homeLayoutProvider);
    final List<HomeSection> sections = layout.order;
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
          const SizedBox(height: 4),
          Text(
            l10n.homeWidgetsVisibility,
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
              final bool hidden = layout.isHidden(section);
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
                            OrrerySymbols.drag_handle_rounded,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: OrreryTypography.bodyStrong(
                            hidden ? colors.muted : colors.ink,
                          ),
                        ),
                      ),
                      OrreryPressable(
                        key: ValueKey<String>(
                          'reorder-visibility-${section.name}',
                        ),
                        onTap: () => controller.toggleHidden(section),
                        semanticLabel: hidden
                            ? l10n.homeWidgetShow
                            : l10n.homeWidgetHide,
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            hidden
                                ? OrrerySymbols.visibility_off_rounded
                                : OrrerySymbols.visibility_rounded,
                            size: 20,
                            color: hidden ? colors.muted : colors.brand,
                          ),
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
            icon: OrrerySymbols.restart_alt_rounded,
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
