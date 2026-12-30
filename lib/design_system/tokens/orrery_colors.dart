import 'package:material_ui/material_ui.dart';

enum OrreryAccent { violet, ocean, forest, orange }

/// Semantic color tokens for Orrery V4 (Solar, Lunar, AMOLED) exposed as a
/// [ThemeExtension]. Widgets read colors through `context.colors`; raw hex
/// values live only in this file.
@immutable
class OrreryColors extends ThemeExtension<OrreryColors> {
  const OrreryColors({
    required this.bg,
    required this.surface,
    required this.soft,
    required this.brand,
    required this.tint,
    required this.ink,
    required this.muted,
    required this.good,
    required this.bad,
    required this.warn,
    required this.onBrand,
    required this.mint,
    required this.peach,
    required this.sky,
    required this.outline,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.heroTrack,
    required this.heroProgress,
    required this.navSurface,
    required this.scrim,
    required this.shadow,
    required this.walletOcean,
    required this.walletViolet,
    required this.walletForest,
    required this.walletSunset,
    required this.onWallet,
    required this.isAmoled,
    required this.isDynamic,
  });

  final Color bg;
  final Color surface;
  final Color soft;
  final Color brand;
  final Color tint;
  final Color ink;
  final Color muted;
  final Color good;
  final Color bad;
  final Color warn;
  final Color onBrand;
  final Color mint;
  final Color peach;
  final Color sky;
  final Color outline;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color heroTrack;
  final Color heroProgress;
  final Color navSurface;
  final Color scrim;
  final Color shadow;
  final Color walletOcean;
  final Color walletViolet;
  final Color walletForest;
  final Color walletSunset;
  final Color onWallet;
  final bool isAmoled;
  final bool isDynamic;

  // Derived tonal surfaces. Keeping alpha blending here means UI widgets never
  // invent colors of their own.
  Color get brandSoft =>
      Color.alphaBlend(brand.withValues(alpha: 0.13), surface);
  Color get goodSoft => Color.alphaBlend(good.withValues(alpha: 0.14), surface);
  Color get badSoft => Color.alphaBlend(bad.withValues(alpha: 0.13), surface);
  Color get warnSoft => Color.alphaBlend(warn.withValues(alpha: 0.14), surface);
  Color get skySoft => Color.alphaBlend(sky.withValues(alpha: 0.8), surface);
  Color get peachSoft =>
      Color.alphaBlend(peach.withValues(alpha: 0.9), surface);
  Color get mintSoft => Color.alphaBlend(mint.withValues(alpha: 0.9), surface);
  Color get onTint => ink;
  Color get onMint => ink;
  Color get onPeach => ink;
  Color get onSky => ink;
  Color get hairline => outline;
  Color get disabled =>
      Color.alphaBlend(muted.withValues(alpha: 0.45), surface);
  Color get heroMuted => onHero.withValues(alpha: 0.84);
  Color get heroSubtle => onHero.withValues(alpha: 0.68);

  static const Color _bgLight = Color(0xFFF7F7FB);
  static const Color _surfaceLight = Color(0xFFFFFFFF);
  static const Color _softLight = Color(0xFFEFF0F7);
  static const Color _inkLight = Color(0xFF19182A);
  static const Color _mutedLight = Color(0xFF656579);
  static const Color _goodLight = Color(0xFF08785B);
  static const Color _badLight = Color(0xFFC33D46);
  static const Color _warnLight = Color(0xFFA75C00);
  static const Color _mintLight = Color(0xFFD2F4E6);
  static const Color _peachLight = Color(0xFFFFE3D4);
  static const Color _skyLight = Color(0xFFDCE9FD);
  static const Color _outlineLight = Color(0xFFE6E7F0);
  static const Color _scrim = Color(0x73101023);
  static const Color _shadowLight = Color(0x1714102E);
  static const Color _onHero = Color(0xFFFFFFFF);
  static const Color _heroTrack = Color(0x40FFFFFF);
  static const Color _heroProgress = Color(0xFFB8F4D8);
  static const Color _walletOceanLight = Color(0xFF214579);
  static const Color _walletForestLight = Color(0xFF147556);
  static const Color _walletSunsetLight = Color(0xFFB4521F);
  static const Color _onWallet = Color(0xFFFFFFFF);

  static const Color _bgDark = Color(0xFF0C0D13);
  static const Color _surfaceDark = Color(0xFF171923);
  static const Color _softDark = Color(0xFF222431);
  static const Color _inkDark = Color(0xFFF5F4FC);
  static const Color _mutedDark = Color(0xFFAEAEC2);
  static const Color _goodDark = Color(0xFF7DE2BC);
  static const Color _badDark = Color(0xFFFF948D);
  static const Color _warnDark = Color(0xFFFFD18C);
  static const Color _mintDark = Color(0xFF133A32);
  static const Color _peachDark = Color(0xFF43292A);
  static const Color _skyDark = Color(0xFF1C3047);
  static const Color _outlineDark = Color(0xFF2B2D3C);
  static const Color _shadowDark = Color(0x59000000);
  static const Color _heroTrackDark = Color(0x33FFFFFF);
  static const Color _walletOceanDark = Color(0xFF274C80);
  static const Color _walletForestDark = Color(0xFF1C5F4A);
  static const Color _walletSunsetDark = Color(0xFF8A4428);
  static const Color _scrimDark = Color(0x99000000);

  static _AccentSpec _spec(OrreryAccent accent, {required bool dark}) {
    switch (accent) {
      case OrreryAccent.violet:
        return dark
            ? const _AccentSpec(
                brand: Color(0xFFBBA2FF),
                tint: Color(0xFF382B57),
                onBrand: Color(0xFF19182A),
                heroStart: Color(0xFF8968CB),
                heroEnd: Color(0xFF292245),
              )
            : const _AccentSpec(
                brand: Color(0xFF7047E8),
                tint: Color(0xFFE9DFFF),
                onBrand: Color(0xFFFFFFFF),
                heroStart: Color(0xFF8968CB),
                heroEnd: Color(0xFF292245),
              );
      case OrreryAccent.ocean:
        return dark
            ? const _AccentSpec(
                brand: Color(0xFF9CC6FF),
                tint: Color(0xFF1B3354),
                onBrand: Color(0xFF10233D),
                heroStart: Color(0xFF4279C2),
                heroEnd: Color(0xFF152744),
              )
            : const _AccentSpec(
                brand: Color(0xFF1564BD),
                tint: Color(0xFFDCEBFF),
                onBrand: Color(0xFFFFFFFF),
                heroStart: Color(0xFF4E8ED8),
                heroEnd: Color(0xFF1B3252),
              );
      case OrreryAccent.forest:
        return dark
            ? const _AccentSpec(
                brand: Color(0xFF7DE2BC),
                tint: Color(0xFF153A31),
                onBrand: Color(0xFF0D2B23),
                heroStart: Color(0xFF2F846A),
                heroEnd: Color(0xFF12312A),
              )
            : const _AccentSpec(
                brand: Color(0xFF147556),
                tint: Color(0xFFD7F3E8),
                onBrand: Color(0xFFFFFFFF),
                heroStart: Color(0xFF3E9B7F),
                heroEnd: Color(0xFF173D34),
              );
      case OrreryAccent.orange:
        return dark
            ? const _AccentSpec(
                brand: Color(0xFFFFB48F),
                tint: Color(0xFF4A2B20),
                onBrand: Color(0xFF34180D),
                heroStart: Color(0xFFBC6A3F),
                heroEnd: Color(0xFF3B231B),
              )
            : const _AccentSpec(
                brand: Color(0xFFB74A14),
                tint: Color(0xFFFFE6D8),
                onBrand: Color(0xFFFFFFFF),
                heroStart: Color(0xFFD88152),
                heroEnd: Color(0xFF4A2B22),
              );
    }
  }

  /// Solar (light) palette from the V4 design source.
  factory OrreryColors.solar({
    OrreryAccent accent = OrreryAccent.violet,
    ColorScheme? dynamicScheme,
  }) {
    final _AccentSpec spec = _spec(accent, dark: false);
    return OrreryColors(
      bg: _bgLight,
      surface: _surfaceLight,
      soft: _softLight,
      brand: spec.brand,
      tint: spec.tint,
      ink: _inkLight,
      muted: _mutedLight,
      good: _goodLight,
      bad: _badLight,
      warn: _warnLight,
      onBrand: spec.onBrand,
      mint: _mintLight,
      peach: _peachLight,
      sky: _skyLight,
      outline: _outlineLight,
      heroStart: spec.heroStart,
      heroEnd: spec.heroEnd,
      onHero: _onHero,
      heroTrack: _heroTrack,
      heroProgress: _heroProgress,
      navSurface: _surfaceLight,
      scrim: _scrim,
      shadow: _shadowLight,
      walletOcean: _walletOceanLight,
      walletViolet: spec.brand,
      walletForest: _walletForestLight,
      walletSunset: _walletSunsetLight,
      onWallet: _onWallet,
      isAmoled: false,
      isDynamic: false,
    )._withDynamic(dynamicScheme, dark: false);
  }

  /// Lunar (dark) palette from the V4 design source.
  factory OrreryColors.lunar({
    OrreryAccent accent = OrreryAccent.violet,
    ColorScheme? dynamicScheme,
  }) {
    final _AccentSpec spec = _spec(accent, dark: true);
    return OrreryColors(
      bg: _bgDark,
      surface: _surfaceDark,
      soft: _softDark,
      brand: spec.brand,
      tint: spec.tint,
      ink: _inkDark,
      muted: _mutedDark,
      good: _goodDark,
      bad: _badDark,
      warn: _warnDark,
      onBrand: spec.onBrand,
      mint: _mintDark,
      peach: _peachDark,
      sky: _skyDark,
      outline: _outlineDark,
      heroStart: spec.heroStart,
      heroEnd: spec.heroEnd,
      onHero: _onHero,
      heroTrack: _heroTrackDark,
      heroProgress: _heroProgress,
      navSurface: _surfaceDark,
      scrim: _scrimDark,
      shadow: _shadowDark,
      walletOcean: _walletOceanDark,
      walletViolet: spec.brand,
      walletForest: _walletForestDark,
      walletSunset: _walletSunsetDark,
      onWallet: _onWallet,
      isAmoled: false,
      isDynamic: false,
    )._withDynamic(dynamicScheme, dark: true);
  }

  /// True-black AMOLED palette for dark OLED displays.
  factory OrreryColors.amoled({
    OrreryAccent accent = OrreryAccent.violet,
    ColorScheme? dynamicScheme,
  }) {
    final _AccentSpec spec = _spec(accent, dark: true);
    return OrreryColors(
      bg: const Color(0xFF000000),
      surface: const Color(0xFF0B0B12),
      soft: const Color(0xFF17171F),
      brand: spec.brand,
      tint: spec.tint,
      ink: _inkDark,
      muted: _mutedDark,
      good: _goodDark,
      bad: _badDark,
      warn: _warnDark,
      onBrand: spec.onBrand,
      mint: _mintDark,
      peach: _peachDark,
      sky: _skyDark,
      outline: const Color(0xFF242432),
      heroStart: spec.heroStart,
      heroEnd: spec.heroEnd,
      onHero: _onHero,
      heroTrack: _heroTrackDark,
      heroProgress: _heroProgress,
      navSurface: const Color(0xFF0B0B12),
      scrim: _scrimDark,
      shadow: _shadowDark,
      walletOcean: _walletOceanDark,
      walletViolet: spec.brand,
      walletForest: _walletForestDark,
      walletSunset: _walletSunsetDark,
      onWallet: _onWallet,
      isAmoled: true,
      isDynamic: false,
    )._withDynamic(dynamicScheme, dark: true);
  }

  /// Applies dynamic wallpaper colors as accents while keeping Orrery's
  /// surface hierarchy intact.
  OrreryColors _withDynamic(ColorScheme? scheme, {required bool dark}) {
    if (scheme == null) return this;
    final Color dynamicBrand = scheme.primary;
    final Color dynamicTint = scheme.primaryContainer;
    final Color dynamicOnBrand = scheme.onPrimary;
    final Color dynamicHeroStart = scheme.primaryContainer;
    final Color dynamicHeroEnd = scheme.secondaryContainer;
    final Color dynamicOnHero = scheme.onPrimaryContainer;
    return copyWith(
      brand: dynamicBrand,
      tint: dynamicTint,
      onBrand: dynamicOnBrand,
      heroStart: dynamicHeroStart,
      heroEnd: dynamicHeroEnd,
      onHero: dynamicOnHero,
      heroTrack: dynamicOnHero.withValues(alpha: 0.22),
      walletViolet: scheme.primary,
      isDynamic: true,
    );
  }

  Color walletColor(String key) {
    switch (key) {
      case 'ocean':
        return walletOcean;
      case 'forest':
        return walletForest;
      case 'sunset':
        return walletSunset;
      case 'violet':
      default:
        return walletViolet;
    }
  }

  @override
  OrreryColors copyWith({
    Color? bg,
    Color? surface,
    Color? soft,
    Color? brand,
    Color? tint,
    Color? ink,
    Color? muted,
    Color? good,
    Color? bad,
    Color? warn,
    Color? onBrand,
    Color? mint,
    Color? peach,
    Color? sky,
    Color? outline,
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? heroTrack,
    Color? heroProgress,
    Color? navSurface,
    Color? scrim,
    Color? shadow,
    Color? walletOcean,
    Color? walletViolet,
    Color? walletForest,
    Color? walletSunset,
    Color? onWallet,
    bool? isAmoled,
    bool? isDynamic,
  }) {
    return OrreryColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      soft: soft ?? this.soft,
      brand: brand ?? this.brand,
      tint: tint ?? this.tint,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      good: good ?? this.good,
      bad: bad ?? this.bad,
      warn: warn ?? this.warn,
      onBrand: onBrand ?? this.onBrand,
      mint: mint ?? this.mint,
      peach: peach ?? this.peach,
      sky: sky ?? this.sky,
      outline: outline ?? this.outline,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      onHero: onHero ?? this.onHero,
      heroTrack: heroTrack ?? this.heroTrack,
      heroProgress: heroProgress ?? this.heroProgress,
      navSurface: navSurface ?? this.navSurface,
      scrim: scrim ?? this.scrim,
      shadow: shadow ?? this.shadow,
      walletOcean: walletOcean ?? this.walletOcean,
      walletViolet: walletViolet ?? this.walletViolet,
      walletForest: walletForest ?? this.walletForest,
      walletSunset: walletSunset ?? this.walletSunset,
      onWallet: onWallet ?? this.onWallet,
      isAmoled: isAmoled ?? this.isAmoled,
      isDynamic: isDynamic ?? this.isDynamic,
    );
  }

  @override
  OrreryColors lerp(covariant ThemeExtension<OrreryColors>? other, double t) {
    if (other is! OrreryColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return OrreryColors(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      soft: l(soft, other.soft),
      brand: l(brand, other.brand),
      tint: l(tint, other.tint),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      good: l(good, other.good),
      bad: l(bad, other.bad),
      warn: l(warn, other.warn),
      onBrand: l(onBrand, other.onBrand),
      mint: l(mint, other.mint),
      peach: l(peach, other.peach),
      sky: l(sky, other.sky),
      outline: l(outline, other.outline),
      heroStart: l(heroStart, other.heroStart),
      heroEnd: l(heroEnd, other.heroEnd),
      onHero: l(onHero, other.onHero),
      heroTrack: l(heroTrack, other.heroTrack),
      heroProgress: l(heroProgress, other.heroProgress),
      navSurface: l(navSurface, other.navSurface),
      scrim: l(scrim, other.scrim),
      shadow: l(shadow, other.shadow),
      walletOcean: l(walletOcean, other.walletOcean),
      walletViolet: l(walletViolet, other.walletViolet),
      walletForest: l(walletForest, other.walletForest),
      walletSunset: l(walletSunset, other.walletSunset),
      onWallet: l(onWallet, other.onWallet),
      isAmoled: t < 0.5 ? isAmoled : other.isAmoled,
      isDynamic: t < 0.5 ? isDynamic : other.isDynamic,
    );
  }
}

class _AccentSpec {
  const _AccentSpec({
    required this.brand,
    required this.tint,
    required this.onBrand,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color brand;
  final Color tint;
  final Color onBrand;
  final Color heroStart;
  final Color heroEnd;
}

extension OrreryColorsContext on BuildContext {
  OrreryColors get colors => Theme.of(this).extension<OrreryColors>()!;
}
