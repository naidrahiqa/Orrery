import 'dart:math' as math;

import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/orrery_tokens.dart';

export '../tokens/orrery_tokens.dart' show OrreryMotion;

/// One-shot fade + slide used to stagger dashboard sections (24 ms per item,
/// capped at 96 ms). It never loops, so tests and battery are not affected by
/// invisible continuous animations. Reduced motion renders the child as-is.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.offset = 14,
    this.scaleFrom = 1,
    this.rotationFrom = 0,
  });

  final int index;
  final Widget child;
  final double offset;
  final double scaleFrom;
  final double rotationFrom;

  @override
  Widget build(BuildContext context) {
    if (OrreryMotion.reduced(context)) return child;
    final int delayMs = (index * OrreryMotion.staggerStepMs)
        .clamp(0, OrreryMotion.staggerMaxMs)
        .round();
    const int baseMs = 280;
    final int totalMs = baseMs + delayMs;
    final double begin = delayMs / totalMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(begin, 1, curve: Curves.easeOutCubic),
      builder: (BuildContext context, double t, Widget? child) {
        final double eased = t.clamp(0.0, 1.0);
        Widget result = Transform.translate(
          offset: Offset(0, offset * (1 - eased)),
          child: child,
        );
        if (scaleFrom != 1) {
          result = Transform.scale(
            scale: scaleFrom + (1 - scaleFrom) * eased,
            child: result,
          );
        }
        if (rotationFrom != 0) {
          result = Transform.rotate(
            angle: rotationFrom * (1 - eased),
            child: result,
          );
        }
        return Opacity(opacity: eased, child: result);
      },
      child: child,
    );
  }
}

/// Shared-axis page transition built with Flutter's `animations` package.
/// All platforms use the same horizontal motion so detail screens feel like a
/// deliberate drill-down, and reduced motion skips the transition entirely.
class OrrerySharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const OrrerySharedAxisPageTransitionsBuilder();

  @override
  Duration get transitionDuration => OrreryMotion.shared;

  @override
  Duration get reverseTransitionDuration => OrreryMotion.normal;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (OrreryMotion.reduced(context)) return child;
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.horizontal,
      fillColor: Theme.of(context).canvasColor,
      child: child,
    );
  }
}

/// Interruptible scale-on-press wrapper for the Quick Add centre button. The
/// plus rotates 22.5° while pressed and recovers with a damped spring curve.
class OrreryRotatingPressable extends StatefulWidget {
  const OrreryRotatingPressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.semanticLabel,
  });

  final Widget child;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  State<OrreryRotatingPressable> createState() =>
      _OrreryRotatingPressableState();
}

class _OrreryRotatingPressableState extends State<OrreryRotatingPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: OrreryMotion.fast,
      value: 0,
    );
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.value = value ? 1 : 0;
      return;
    }
    _controller.duration = value ? OrreryMotion.press : OrreryMotion.medium;
    _controller.animateTo(
      value ? 1 : 0,
      curve: value ? Curves.easeOutCubic : Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) {
          _setPressed(false);
          widget.onTap();
        },
        onTapCancel: () => _setPressed(false),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            final double t = _controller.value;
            final double rotation =
                OrreryMotion.quickAddRotationRadians *
                Curves.easeOutCubic.transform(t);
            final double scale = 1 - (1 - OrreryMotion.pressScale) * t;
            return Transform.scale(
              scale: scale,
              child: Transform.rotate(angle: rotation, child: child),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

/// Small deterministic starfield used behind hero and onboarding art. It
/// paints once and has no animation.
class OrreryStarfieldPainter extends CustomPainter {
  const OrreryStarfieldPainter({required this.color, this.count = 26});

  final Color color;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < count; i++) {
      final double fx = ((i * 37) % 101) / 101;
      final double fy = ((i * 61 + 17) % 97) / 97;
      final double r = 0.7 + ((i * 13) % 5) * 0.35;
      final double opacity = 0.25 + ((i * 7) % 5) * 0.11;
      paint.color = color.withValues(alpha: opacity.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(fx * size.width, fy * size.height), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant OrreryStarfieldPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.count != count;
}

/// Decorative orbital rings for the welcome and Ori headers. Painted with
/// palette colors only.
class OrreryOrbitPainter extends CustomPainter {
  const OrreryOrbitPainter({
    required this.ring,
    required this.dotA,
    required this.dotB,
    required this.dotC,
  });

  final Color ring;
  final Color dotA;
  final Color dotB;
  final Color dotC;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.52);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ring;
    final List<double> radii = <double>[
      size.shortestSide * 0.28,
      size.shortestSide * 0.40,
      size.shortestSide * 0.53,
    ];
    for (int i = 0; i < radii.length; i++) {
      final Rect rect = Rect.fromCircle(center: center, radius: radii[i]);
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: rect.width * (1.25 - i * 0.1),
          height: rect.height * 0.62,
        ),
        stroke,
      );
    }
    void dot(double angle, double rx, double ry, double radius, Color color) {
      final Offset p =
          center + Offset(math.cos(angle) * rx, math.sin(angle) * ry);
      canvas.drawCircle(p, radius, Paint()..color = color);
    }

    dot(-0.55, size.width * 0.37, size.height * 0.21, 7, dotA);
    dot(2.35, size.width * 0.31, size.height * 0.17, 5, dotB);
    dot(0.95, size.width * 0.42, size.height * 0.24, 4, dotC);
  }

  @override
  bool shouldRepaint(covariant OrreryOrbitPainter oldDelegate) =>
      oldDelegate.ring != ring ||
      oldDelegate.dotA != dotA ||
      oldDelegate.dotB != dotB ||
      oldDelegate.dotC != dotC;
}
