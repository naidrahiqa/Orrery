import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../widgets/orrery_motion.dart';
import 'orrery_colors.dart';
import 'orrery_typography.dart';

enum OrreryThemeVariant { solar, lunar, amoled }

abstract final class OrreryTheme {
  static ThemeData build({
    required OrreryThemeVariant variant,
    OrreryAccent accent = OrreryAccent.violet,
    ColorScheme? dynamicScheme,
    Brightness? systemBrightness,
  }) {
    final bool dark = variant != OrreryThemeVariant.solar;
    final OrreryColors colors;
    switch (variant) {
      case OrreryThemeVariant.solar:
        colors = OrreryColors.solar(
          accent: accent,
          dynamicScheme: dynamicScheme,
        );
      case OrreryThemeVariant.lunar:
        colors = OrreryColors.lunar(
          accent: accent,
          dynamicScheme: dynamicScheme,
        );
      case OrreryThemeVariant.amoled:
        colors = OrreryColors.amoled(
          accent: accent,
          dynamicScheme: dynamicScheme,
        );
    }

    final ColorScheme scheme = ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: colors.brand,
      onPrimary: colors.onBrand,
      primaryContainer: colors.tint,
      onPrimaryContainer: colors.ink,
      secondary: colors.good,
      onSecondary: colors.surface,
      secondaryContainer: colors.mint,
      onSecondaryContainer: colors.ink,
      tertiary: colors.warn,
      onTertiary: colors.surface,
      error: colors.bad,
      onError: colors.surface,
      surface: colors.surface,
      onSurface: colors.ink,
      surfaceContainerLowest: colors.bg,
      surfaceContainerLow: colors.bg,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.soft,
      surfaceContainerHighest: colors.soft,
      onSurfaceVariant: colors.muted,
      outline: colors.outline,
      outlineVariant: colors.outline,
      shadow: colors.shadow,
      scrim: colors.scrim,
      inverseSurface: dark ? colors.ink : colors.soft,
      onInverseSurface: dark ? colors.bg : colors.ink,
      inversePrimary: colors.brand,
    );

    final TextTheme text = OrreryTypography.textTheme(colors.ink, colors.muted);

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.bg,
      canvasColor: colors.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: colors.soft.withValues(alpha: 0.6),
      fontFamily: OrreryTypography.bodyFamily,
      textTheme: text,
      primaryTextTheme: text,
      dividerColor: colors.outline,
      dividerTheme: DividerThemeData(color: colors.outline, thickness: 1),
      iconTheme: IconThemeData(color: colors.ink, size: 22),
      extensions: <ThemeExtension<dynamic>>[colors],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.brand,
          foregroundColor: colors.onBrand,
          disabledBackgroundColor: colors.disabled,
          disabledForegroundColor: colors.muted,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(99)),
          ),
          textStyle: OrreryTypography.button(colors.onBrand),
          elevation: 0,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.brand,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: colors.outline),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(99)),
          ),
          textStyle: OrreryTypography.button(colors.brand),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.brand,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(48, 40),
          textStyle: OrreryTypography.label(colors.brand),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(99)),
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: colors.ink,
          minimumSize: const Size(48, 48),
          shape: const CircleBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.soft,
        hintStyle: OrreryTypography.body(colors.muted),
        labelStyle: OrreryTypography.label(colors.muted),
        floatingLabelStyle: OrreryTypography.label(colors.brand),
        errorStyle: OrreryTypography.labelSmall(colors.bad),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colors.brand, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colors.bad),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colors.bad, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? colors.ink : colors.ink,
        contentTextStyle: OrreryTypography.bodySmall(
          dark ? colors.bg : colors.surface,
        ),
        actionTextColor: dark ? colors.brand : colors.heroProgress,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: OrreryTypography.sectionTitle(colors.ink),
        contentTextStyle: OrreryTypography.bodySmall(colors.muted),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBackgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: colors.tint,
        headerForegroundColor: colors.ink,
        dayForegroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) return colors.onBrand;
          if (states.contains(WidgetState.disabled)) return colors.muted;
          return colors.ink;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) return colors.brand;
          return Colors.transparent;
        }),
        todayBorder: BorderSide(color: colors.brand),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((Set<WidgetState> s) {
          if (s.contains(WidgetState.selected)) return colors.onBrand;
          return colors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((Set<WidgetState> s) {
          if (s.contains(WidgetState.selected)) return colors.brand;
          return colors.soft;
        }),
        trackOutlineColor: WidgetStatePropertyAll<Color>(colors.outline),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          for (final TargetPlatform platform in TargetPlatform.values)
            platform: const OrrerySharedAxisPageTransitionsBuilder(),
        },
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brand,
        linearTrackColor: colors.soft,
        circularTrackColor: colors.soft,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.ink,
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: OrreryTypography.labelSmall(colors.surface),
      ),
    );
  }

  static ThemeData get solar => build(variant: OrreryThemeVariant.solar);
  static ThemeData get lunar => build(variant: OrreryThemeVariant.lunar);
  static ThemeData get amoled => build(variant: OrreryThemeVariant.amoled);
}
