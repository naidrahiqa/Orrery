import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/orrery_theme.dart';
import '../design_system/tokens/orrery_tokens.dart';
import '../features/appearance/application/appearance_controller.dart';
import '../features/appearance/domain/appearance_settings.dart';
import '../features/appearance/presentation/dynamic_palette_scope.dart';
import '../features/ledger/application/ledger_providers.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';

class OrreryApp extends ConsumerStatefulWidget {
  const OrreryApp({super.key});

  @override
  ConsumerState<OrreryApp> createState() => _OrreryAppState();
}

class _OrreryAppState extends ConsumerState<OrreryApp> {
  late final ProfileRefreshListenable _refresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _refresh = ProfileRefreshListenable();
    _router = createOrreryRouter(
      refresh: _refresh,
      readProfile: () => ref.read(activeProfileProvider),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DataProfile>(activeProfileProvider, (
      DataProfile? previous,
      DataProfile next,
    ) {
      _refresh.refresh();
    });
    final AppearanceSettings settings = ref.watch(appearanceControllerProvider);
    final Locale? locale = settings.languageCode == null
        ? null
        : Locale(settings.languageCode!);
    final Brightness platformBrightness = MediaQuery.platformBrightnessOf(
      context,
    );

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        final bool dynamicSupported =
            lightDynamic != null || darkDynamic != null;
        final bool useDynamic = settings.dynamicColor && dynamicSupported;
        final ThemeData lightTheme = OrreryTheme.build(
          variant: OrreryThemeVariant.solar,
          accent: settings.accent,
          dynamicScheme: useDynamic ? lightDynamic : null,
        );
        final ThemeData darkTheme = OrreryTheme.build(
          variant: settings.theme == OrreryThemeChoice.amoled
              ? OrreryThemeVariant.amoled
              : OrreryThemeVariant.lunar,
          accent: settings.accent,
          dynamicScheme: useDynamic ? darkDynamic : null,
        );
        final ThemeMode mode;
        switch (settings.theme) {
          case OrreryThemeChoice.solar:
            mode = ThemeMode.light;
          case OrreryThemeChoice.lunar:
          case OrreryThemeChoice.amoled:
            mode = ThemeMode.dark;
          case OrreryThemeChoice.system:
            mode = ThemeMode.system;
        }
        final bool dark =
            settings.theme == OrreryThemeChoice.lunar ||
            settings.theme == OrreryThemeChoice.amoled ||
            (settings.theme == OrreryThemeChoice.system &&
                platformBrightness == Brightness.dark);

        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appName,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: mode,
          themeAnimationDuration: settings.reducedMotion
              ? Duration.zero
              : OrreryMotion.theme,
          themeAnimationCurve: Curves.easeOutCubic,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: _router,
          builder: (BuildContext context, Widget? child) {
            final MediaQueryData media = MediaQuery.of(context);
            final double systemFactor = media.textScaler.scale(14) / 14;
            final double effective = (systemFactor * settings.textScale.factor)
                .clamp(0.8, 2.0);
            final bool reduced =
                settings.reducedMotion || media.disableAnimations;
            return DynamicPaletteScope(
              supported: dynamicSupported,
              light: lightDynamic,
              dark: darkDynamic,
              child: MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(effective),
                  disableAnimations: reduced,
                ),
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
