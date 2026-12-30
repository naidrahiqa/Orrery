import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../icons/orrery_symbols.dart';

import '../../core/formatting/money.dart';
import '../tokens/orrery_colors.dart';
import '../tokens/orrery_elevation.dart';
import '../tokens/orrery_tokens.dart';
import '../tokens/orrery_typography.dart';
import 'orrery_pressable.dart';

/// Rounded surface used for cards. All visuals come from theme tokens.
class OrreryCard extends StatelessWidget {
  const OrreryCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OrrerySpacing.lg),
    this.margin,
    this.color,
    this.gradient,
    this.borderRadius = OrreryRadius.card,
    this.shadow = false,
    this.border,
    this.clipBehavior = Clip.none,
    this.onTap,
    this.semanticLabel,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius borderRadius;
  final bool shadow;
  final BoxBorder? border;
  final Clip clipBehavior;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final BoxDecoration decoration = BoxDecoration(
      color: gradient == null ? (color ?? colors.surface) : null,
      gradient: gradient,
      borderRadius: borderRadius,
      border: border,
      boxShadow: shadow ? OrreryElevation.card(context) : null,
    );
    Widget content = Container(
      width: width,
      margin: margin,
      padding: padding,
      decoration: decoration,
      clipBehavior: clipBehavior,
      child: child,
    );
    if (onTap == null) return content;
    content = OrreryPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      pressedScale: 0.985,
      child: content,
    );
    return content;
  }
}

/// Small rounded label. Used for "Soon" badges, stage chips and counters.
class OrreryBadge extends StatelessWidget {
  const OrreryBadge({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.icon,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color fg = foreground ?? colors.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? colors.soft,
        borderRadius: OrreryRadius.pillShape,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.labelSmall(fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill-shaped info control with an optional icon and trailing widget.
class OrreryPill extends StatelessWidget {
  const OrreryPill({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    this.background,
    this.foreground,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });

  final String label;
  final IconData? icon;
  final Widget? trailing;
  final Color? background;
  final Color? foreground;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    final Color fg = foreground ?? colors.ink;
    final Widget content = Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? colors.soft,
        borderRadius: OrreryRadius.pillShape,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: OrreryTypography.label(fg),
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 6),
            trailing!,
          ],
        ],
      ),
    );
    if (onTap == null) return content;
    return OrreryPressable(
      onTap: onTap,
      semanticLabel: semanticLabel ?? label,
      child: content,
    );
  }
}

class OrrerySectionHeader extends StatelessWidget {
  const OrrerySectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: OrreryTypography.sectionTitle(colors.ink),
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(width: 8),
            OrreryPressable(
              onTap: onAction,
              semanticLabel: actionLabel,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Text(
                  actionLabel!,
                  style: OrreryTypography.label(colors.brand)
                      .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class OrreryEmptyState extends StatelessWidget {
  const OrreryEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return OrreryCard(
      padding: EdgeInsets.all(compact ? 18 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: colors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: colors.brand, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: OrreryTypography.cardTitle(colors.ink)),
          const SizedBox(height: 4),
          Text(body, style: OrreryTypography.bodySmall(colors.muted)),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 14),
            OrreryPill(
              label: actionLabel!,
              icon: OrrerySymbols.add_rounded,
              background: colors.brand,
              foreground: colors.onBrand,
              onTap: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Progress bar with an interruptible fill animation. Hidden values render as
/// an empty track so private budget ratios are never revealed.
class OrreryProgressBar extends StatefulWidget {
  const OrreryProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.height = 8,
    this.hidden = false,
    this.semanticLabel,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;
  final bool hidden;
  final String? semanticLabel;

  @override
  State<OrreryProgressBar> createState() => _OrreryProgressBarState();
}

class _OrreryProgressBarState extends State<OrreryProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _from = 0;
  double _to = 0;

  double get _target => widget.hidden ? 0 : widget.value.clamp(0.0, 1.0);

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _from = 0;
    _to = _target;
    _controller = AnimationController(
      vsync: this,
      duration: OrreryMotion.progress,
      value: 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (OrreryMotion.reduced(context) || widget.hidden || _to <= 0) {
      _controller.value = 1;
      _from = _to;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant OrreryProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double next = _target;
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || widget.hidden || oldWidget.hidden || _to == next) {
      _controller.stop();
      _controller.value = 1;
      _from = next;
      _to = next;
      return;
    }
    _from =
        lerpDouble(
          _from,
          _to,
          Curves.easeOutCubic.transform(_controller.value),
        ) ??
        _to;
    _to = next;
    _controller.duration = OrreryMotion.progress;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget bar = AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_controller.value);
        final double value = (_from + (_to - _from) * t).clamp(0.0, 1.0);
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Stack(
              children: <Widget>[
                Container(
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: widget.trackColor,
                    borderRadius: BorderRadius.circular(widget.height),
                  ),
                ),
                if (value > 0)
                  Container(
                    height: widget.height,
                    width: constraints.maxWidth * value,
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(widget.height),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
    if (widget.semanticLabel == null) return bar;
    return Semantics(label: widget.semanticLabel, child: bar);
  }
}

/// Amount text that interpolates display values over the V4 balance duration.
/// Authoritative values stay integer minor units; interpolation is display
/// only and rounds to the nearest minor unit. Hidden values never animate or
/// leak a previous value when privacy is toggled.
class OrreryAnimatedMoney extends StatefulWidget {
  const OrreryAnimatedMoney({
    super.key,
    required this.valueMinor,
    required this.languageCode,
    required this.style,
    required this.hiddenText,
    required this.hiddenLabel,
    this.hidden = false,
    this.showPlus = false,
    this.currency = 'IDR',
    this.animate = true,
    this.textAlign,
    this.maxLines,
  });

  final int valueMinor;
  final String languageCode;
  final TextStyle style;
  final String hiddenText;
  final String hiddenLabel;
  final bool hidden;
  final bool showPlus;
  final String currency;
  final bool animate;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  State<OrreryAnimatedMoney> createState() => _OrreryAnimatedMoneyState();
}

class _OrreryAnimatedMoneyState extends State<OrreryAnimatedMoney>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _from = 0;
  double _to = 0;

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _from = 0;
    _to = widget.valueMinor.toDouble();
    _controller = AnimationController(
      vsync: this,
      duration: OrreryMotion.balance,
      value: 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!widget.animate ||
        widget.hidden ||
        widget.valueMinor == 0 ||
        OrreryMotion.reduced(context)) {
      _controller.value = 1;
      _from = _to;
      return;
    }
    _controller.forward(from: 0);
  }

  double get _current =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_controller.value);

  @override
  void didUpdateWidget(covariant OrreryAnimatedMoney oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double next = widget.valueMinor.toDouble();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.hidden ||
        oldWidget.hidden ||
        reduce ||
        !widget.animate ||
        oldWidget.valueMinor == widget.valueMinor) {
      _controller.stop();
      _controller.value = 1;
      _from = next;
      _to = next;
      return;
    }
    _from = _current;
    _to = next;
    _controller.duration = OrreryMotion.balance;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hidden) {
      return Text(
        widget.hiddenText,
        style: widget.style,
        textAlign: widget.textAlign,
        maxLines: widget.maxLines,
        semanticsLabel: widget.hiddenLabel,
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final String text = _format();
        return Text(
          text,
          style: widget.style,
          textAlign: widget.textAlign,
          maxLines: widget.maxLines,
        );
      },
    );
  }

  String _format() {
    return Money.format(
      _current.round(),
      widget.languageCode,
      showPlus: widget.showPlus,
      currency: widget.currency,
    );
  }
}
