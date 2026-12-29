import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_haptics.dart';
import '../domain/appearance_settings.dart';

final NotifierProvider<AppearanceController, AppearanceSettings>
appearanceControllerProvider =
    NotifierProvider<AppearanceController, AppearanceSettings>(
      AppearanceController.new,
    );

class AppearanceController extends Notifier<AppearanceSettings> {
  @override
  AppearanceSettings build() {
    final SharedPreferences prefs = ref.watch(sharedPreferencesProvider);
    final AppearanceSettings loaded = AppearanceSettings.load(prefs);
    OrreryHaptics.level = loaded.haptics;
    return loaded;
  }

  void _commit(AppearanceSettings next) {
    state = next;
    OrreryHaptics.level = next.haptics;
    final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
    unawaited(next.save(prefs));
  }

  void setTheme(OrreryThemeChoice theme) =>
      _commit(state.copyWith(theme: theme));

  void setAccent(OrreryAccent accent) =>
      _commit(state.copyWith(accent: accent, dynamicColor: false));

  void setLocale(OrreryLocaleChoice locale) =>
      _commit(state.copyWith(locale: locale));

  void setReducedMotion(bool reduced) =>
      _commit(state.copyWith(reducedMotion: reduced));

  void setTextScale(OrreryTextScaleChoice scale) =>
      _commit(state.copyWith(textScale: scale));

  void setHaptics(OrreryHapticLevel haptics) =>
      _commit(state.copyWith(haptics: haptics));

  void setDynamicColor(bool enabled) =>
      _commit(state.copyWith(dynamicColor: enabled));

  void togglePrivacy() =>
      _commit(state.copyWith(privacyMode: !state.privacyMode));

  void setPrivacy(bool hidden) => _commit(state.copyWith(privacyMode: hidden));
}
