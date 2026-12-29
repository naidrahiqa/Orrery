import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../core/formatting/money.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_elevation.dart';
import '../../../design_system/tokens/orrery_haptics.dart';
import '../../../design_system/tokens/orrery_tokens.dart';
import '../../../design_system/tokens/orrery_typography.dart';
import '../../../design_system/widgets/orrery_buttons.dart';
import '../../../design_system/widgets/orrery_inputs.dart';
import '../../../design_system/widgets/orrery_motion.dart';
import '../../../design_system/widgets/orrery_pressable.dart';
import '../../../design_system/widgets/orrery_surfaces.dart';
import '../../../l10n/app_localizations.dart';
import '../application/appearance_controller.dart';
import '../domain/appearance_settings.dart';
import 'dynamic_palette_scope.dart';

class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrreryColors colors = context.colors;
    final AppearanceSettings settings = ref.watch(appearanceControllerProvider);
    final AppearanceController controller = ref.read(
      appearanceControllerProvider.notifier,
    );
    final String languageCode = Localizations.localeOf(context).languageCode;
    final bool dynamicSupported = DynamicPaletteScope.supportedOf(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;

    Widget sectionCard({required String title, required Widget child}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OrreryCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: OrreryTypography.cardTitle(colors.ink),
                ),
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 8, 20, safeBottom + 24),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    OrreryIconButton(
                      key: const Key('appearance-back'),
                      icon: Icons.arrow_back_rounded,
                      label: l10n.actionBack,
                      background: colors.surface,
                      onTap: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/home');
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          l10n.appearanceTitle,
                          style: OrreryTypography.screenTitle(colors.ink),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _PreviewCard(languageCode: languageCode, l10n: l10n),
                const SizedBox(height: 14),
                sectionCard(
                  title: l10n.appearanceTheme,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final OrreryThemeChoice choice
                          in OrreryThemeChoice.values)
                        OrreryChoiceChip(
                          key: ValueKey<String>('theme-${choice.name}'),
                          label: _themeLabel(l10n, choice),
                          selected: settings.theme == choice,
                          onTap: () => controller.setTheme(choice),
                        ),
                    ],
                  ),
                ),
                sectionCard(
                  title: l10n.appearanceAccent,
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: <Widget>[
                      for (final OrreryAccent accent in OrreryAccent.values)
                        _AccentSwatch(
                          key: ValueKey<String>('accent-${accent.name}'),
                          color: dark
                              ? OrreryColors.lunar(accent: accent).brand
                              : OrreryColors.solar(accent: accent).brand,
                          label: _accentLabel(l10n, accent),
                          selected: settings.accent == accent,
                          onTap: () => controller.setAccent(accent),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OrreryCard(
                    padding: const EdgeInsets.all(16),
                    child: OrrerySwitchRow(
                      key: const Key('appearance-dynamic-switch'),
                      title: l10n.appearanceDynamicColor,
                      subtitle: dynamicSupported
                          ? null
                          : l10n.appearanceDynamicUnsupported,
                      value: settings.dynamicColor && dynamicSupported,
                      onChanged: dynamicSupported
                          ? (bool value) => controller.setDynamicColor(value)
                          : null,
                    ),
                  ),
                ),
                sectionCard(
                  title: l10n.appearanceLanguage,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final OrreryLocaleChoice choice
                          in OrreryLocaleChoice.values)
                        OrreryChoiceChip(
                          key: ValueKey<String>('language-${choice.name}'),
                          label: _localeLabel(l10n, choice),
                          selected: settings.locale == choice,
                          onTap: () => controller.setLocale(choice),
                        ),
                    ],
                  ),
                ),
                sectionCard(
                  title: l10n.appearanceMotion,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      OrreryChoiceChip(
                        key: const Key('motion-full'),
                        label: l10n.motionFull,
                        selected: !settings.reducedMotion,
                        onTap: () => controller.setReducedMotion(false),
                      ),
                      OrreryChoiceChip(
                        key: const Key('motion-reduced'),
                        label: l10n.motionReduced,
                        selected: settings.reducedMotion,
                        onTap: () => controller.setReducedMotion(true),
                      ),
                    ],
                  ),
                ),
                sectionCard(
                  title: l10n.appearanceTextScale,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final OrreryTextScaleChoice choice
                          in OrreryTextScaleChoice.values)
                        OrreryChoiceChip(
                          key: ValueKey<String>('text-scale-${choice.name}'),
                          label: _scaleLabel(l10n, choice),
                          selected: settings.textScale == choice,
                          onTap: () => controller.setTextScale(choice),
                        ),
                    ],
                  ),
                ),
                sectionCard(
                  title: l10n.appearanceHaptics,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final OrreryHapticLevel level
                          in OrreryHapticLevel.values)
                        OrreryChoiceChip(
                          key: ValueKey<String>('haptics-${level.name}'),
                          label: _hapticLabel(l10n, level),
                          selected: settings.haptics == level,
                          onTap: () => controller.setHaptics(level),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    l10n.versionLabel(AppInfo.version),
                    style: OrreryTypography.caption(colors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _themeLabel(AppLocalizations l10n, OrreryThemeChoice choice) {
    switch (choice) {
      case OrreryThemeChoice.solar:
        return l10n.themeSolar;
      case OrreryThemeChoice.lunar:
        return l10n.themeLunar;
      case OrreryThemeChoice.amoled:
        return l10n.themeAmoled;
      case OrreryThemeChoice.system:
        return l10n.themeSystem;
    }
  }

  static String _accentLabel(AppLocalizations l10n, OrreryAccent accent) {
    switch (accent) {
      case OrreryAccent.violet:
        return l10n.accentViolet;
      case OrreryAccent.ocean:
        return l10n.accentOcean;
      case OrreryAccent.forest:
        return l10n.accentForest;
      case OrreryAccent.orange:
        return l10n.accentOrange;
    }
  }

  static String _localeLabel(AppLocalizations l10n, OrreryLocaleChoice choice) {
    switch (choice) {
      case OrreryLocaleChoice.system:
        return l10n.languageSystem;
      case OrreryLocaleChoice.indonesian:
        return l10n.languageIndonesian;
      case OrreryLocaleChoice.english:
        return l10n.languageEnglish;
    }
  }

  static String _scaleLabel(
    AppLocalizations l10n,
    OrreryTextScaleChoice choice,
  ) {
    switch (choice) {
      case OrreryTextScaleChoice.normal:
        return l10n.textScaleNormal;
      case OrreryTextScaleChoice.large:
        return l10n.textScaleLarge;
      case OrreryTextScaleChoice.extraLarge:
        return l10n.textScaleExtraLarge;
      case OrreryTextScaleChoice.huge:
        return l10n.textScaleHuge;
    }
  }

  static String _hapticLabel(AppLocalizations l10n, OrreryHapticLevel level) {
    switch (level) {
      case OrreryHapticLevel.off:
        return l10n.hapticsOff;
      case OrreryHapticLevel.light:
        return l10n.hapticsLight;
      case OrreryHapticLevel.full:
        return l10n.hapticsFull;
    }
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.languageCode, required this.l10n});

  final String languageCode;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(18),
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
                  count: 16,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.appearancePreview,
                style: OrreryTypography.label(colors.heroMuted),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Money.format(4200000, languageCode),
                  style: OrreryTypography.heroAmount(colors.onHero),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homeAvailableToday,
                style: OrreryTypography.bodySmall(colors.heroMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  OrreryPill(
                    label: l10n.financeIncome,
                    icon: Icons.south_west_rounded,
                    background: colors.onHero.withValues(alpha: 0.16),
                    foreground: colors.onHero,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: OrreryPill(
                      label: l10n.financeExpense,
                      icon: Icons.north_east_rounded,
                      background: colors.heroProgress,
                      foreground: colors.ink,
                    ),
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

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final OrreryColors colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: OrreryPressable(
        onTap: onTap,
        semanticLabel: label,
        child: SizedBox(
          width: 66,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: OrreryMotion.of(context, OrreryMotion.fast),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.ink : colors.surface,
                    width: selected ? 3 : 2,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, color: colors.surface, size: 20)
                    : null,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: OrreryTypography.labelSmall(
                  selected ? colors.ink : colors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
