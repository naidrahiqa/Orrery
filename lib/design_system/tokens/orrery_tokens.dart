import 'package:flutter/widgets.dart';

abstract final class OrrerySpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double tiny = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double giant = 48;
  static const double screen = 20;
  static const double maxContentWidth = 720;
  static const double navHeight = 70;
  static const double navBottomGap = 12;
  static const double navClearance = 112;
}

abstract final class OrreryRadius {
  static const double xs = 12;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 26;
  static const double xxl = 28;
  static const double frame = 34;
  static const double hero = 32;
  static const double sheet = 36;
  static const double pill = 99;

  static const BorderRadius card = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius smallCard = BorderRadius.all(Radius.circular(20));
  static const BorderRadius heroShape = BorderRadius.only(
    topLeft: Radius.circular(32),
    topRight: Radius.circular(32),
    bottomLeft: Radius.circular(32),
    bottomRight: Radius.circular(10),
  );
  static const BorderRadius mintCard = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(26),
    bottomRight: Radius.circular(26),
    bottomLeft: Radius.circular(26),
  );
  static const BorderRadius walletCard = BorderRadius.only(
    topLeft: Radius.circular(28),
    topRight: Radius.circular(28),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(28),
  );
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static const BorderRadius pillShape = BorderRadius.all(Radius.circular(pill));
}

abstract final class OrreryMotion {
  // Core duration scale.
  static const Duration instant = Duration(milliseconds: 80);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration celebration = Duration(milliseconds: 700);

  // Semantic timings from the V4 motion page.
  static const Duration press = Duration(milliseconds: 100);
  static const Duration nav = Duration(milliseconds: 200);
  static const Duration card = Duration(milliseconds: 280);
  static const Duration shared = Duration(milliseconds: 320);
  static const Duration sheet = Duration(milliseconds: 340);
  static const Duration chart = Duration(milliseconds: 380);
  static const Duration progress = Duration(milliseconds: 380);
  static const Duration balance = Duration(milliseconds: 420);
  static const Duration task = Duration(milliseconds: 620);
  static const Duration ori = Duration(milliseconds: 680);
  static const Duration theme = Duration(milliseconds: 300);
  static const Duration swipe = Duration(milliseconds: 200);
  static const Duration refresh = Duration(milliseconds: 300);
  static const double staggerStepMs = 24;
  static const double staggerMaxMs = 96;
  static const double quickAddRotationRadians = 0.3926990817; // 22.5°
  static const double pressScale = 0.97;
  static const double tabHapticScale = 0.96;

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve standardCurve = Curves.easeOutCubic;

  /// Spring used for interruptible, damped surfaces such as Quick Add.
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 360,
    damping: 36,
  );

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  /// Returns zero duration when reduced motion is active, so every widget can
  /// keep its animation code without playing it.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  static Duration stagger(BuildContext context, int index) {
    if (reduced(context)) return Duration.zero;
    final double raw = index * staggerStepMs;
    final double clamped = raw > staggerMaxMs ? staggerMaxMs : raw;
    final double capped = clamped < 0 ? 0 : clamped;
    return Duration(milliseconds: capped.round());
  }

  static Curve curve(BuildContext context, [Curve curve = enterCurve]) =>
      reduced(context) ? Curves.linear : curve;
}

abstract final class OrreryLayout {
  static const double railBreakpoint = 840;
  static const double compactHeight = 640;

  static bool useRail(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= railBreakpoint;

  /// Extra space every scrollable screen adds below its content so neither the
  /// floating nav nor the gesture area covers the final row.
  static double bottomClearance(BuildContext context) {
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    if (useRail(context)) return OrrerySpacing.xxl + safeBottom;
    return OrrerySpacing.navClearance + safeBottom;
  }

  /// Horizontal margin that keeps content within [maxContentWidth] and at
  /// least [screen] from every edge. Callers are already inside the rail on
  /// wide layouts, so this only looks at the width available to the screen.
  static double horizontalInset(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width <= OrrerySpacing.maxContentWidth + OrrerySpacing.screen * 2) {
      return OrrerySpacing.screen;
    }
    return (width - OrrerySpacing.maxContentWidth) / 2;
  }

  /// Scales a fixed height gently with text size while avoiding unbounded
  /// growth at 200% text.
  static double scaledHeight(
    BuildContext context,
    double base, {
    double extra = 48,
    double maxFactor = 1.75,
  }) {
    final double scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final double factor = scale.clamp(1.0, maxFactor);
    return base + (factor - 1) * extra;
  }
}
