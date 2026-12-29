import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../design_system/tokens/orrery_colors.dart';
import '../../../design_system/tokens/orrery_haptics.dart';

enum OrreryThemeChoice { solar, lunar, amoled, system }

enum OrreryLocaleChoice { system, indonesian, english }

enum OrreryTextScaleChoice {
  normal(1.0, 'normal'),
  large(1.3, 'large'),
  extraLarge(1.6, 'extraLarge'),
  huge(2.0, 'huge');

  const OrreryTextScaleChoice(this.factor, this.storageKey);

  final double factor;
  final String storageKey;

  static OrreryTextScaleChoice fromKey(String? key) {
    for (final OrreryTextScaleChoice choice in values) {
      if (choice.storageKey == key) return choice;
    }
    return OrreryTextScaleChoice.normal;
  }
}

class AppearanceSettings {
  const AppearanceSettings({
    this.theme = OrreryThemeChoice.system,
    this.accent = OrreryAccent.violet,
    this.locale = OrreryLocaleChoice.system,
    this.reducedMotion = false,
    this.textScale = OrreryTextScaleChoice.normal,
    this.haptics = OrreryHapticLevel.full,
    this.dynamicColor = false,
    this.privacyMode = false,
  });

  static const String storageKey = 'appearance_v4';
  static const String privacyStorageKey = 'privacy_v4';

  final OrreryThemeChoice theme;
  final OrreryAccent accent;
  final OrreryLocaleChoice locale;
  final bool reducedMotion;
  final OrreryTextScaleChoice textScale;
  final OrreryHapticLevel haptics;
  final bool dynamicColor;
  final bool privacyMode;

  String? get languageCode {
    switch (locale) {
      case OrreryLocaleChoice.system:
        return null;
      case OrreryLocaleChoice.indonesian:
        return 'id';
      case OrreryLocaleChoice.english:
        return 'en';
    }
  }

  AppearanceSettings copyWith({
    OrreryThemeChoice? theme,
    OrreryAccent? accent,
    OrreryLocaleChoice? locale,
    bool? reducedMotion,
    OrreryTextScaleChoice? textScale,
    OrreryHapticLevel? haptics,
    bool? dynamicColor,
    bool? privacyMode,
  }) {
    return AppearanceSettings(
      theme: theme ?? this.theme,
      accent: accent ?? this.accent,
      locale: locale ?? this.locale,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      textScale: textScale ?? this.textScale,
      haptics: haptics ?? this.haptics,
      dynamicColor: dynamicColor ?? this.dynamicColor,
      privacyMode: privacyMode ?? this.privacyMode,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'theme': theme.name,
    'accent': accent.name,
    'locale': locale.name,
    'reducedMotion': reducedMotion,
    'textScale': textScale.storageKey,
    'haptics': haptics.name,
    'dynamicColor': dynamicColor,
  };

  static AppearanceSettings load(SharedPreferences preferences) {
    final String? raw = preferences.getString(storageKey);
    Map<String, Object?> map = const <String, Object?>{};
    if (raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) map = decoded;
      } on FormatException {
        map = const <String, Object?>{};
      }
    }
    return AppearanceSettings(
      theme: _enumByName(
        OrreryThemeChoice.values,
        map['theme'],
        OrreryThemeChoice.system,
      ),
      accent: _enumByName(
        OrreryAccent.values,
        map['accent'],
        OrreryAccent.violet,
      ),
      locale: _enumByName(
        OrreryLocaleChoice.values,
        map['locale'],
        OrreryLocaleChoice.system,
      ),
      reducedMotion: map['reducedMotion'] == true,
      textScale: OrreryTextScaleChoice.fromKey(map['textScale'] as String?),
      haptics: _enumByName(
        OrreryHapticLevel.values,
        map['haptics'],
        OrreryHapticLevel.full,
      ),
      dynamicColor: map['dynamicColor'] == true,
      privacyMode: preferences.getBool(privacyStorageKey) ?? false,
    );
  }

  Future<void> save(SharedPreferences preferences) async {
    await preferences.setString(storageKey, jsonEncode(toJson()));
    await preferences.setBool(privacyStorageKey, privacyMode);
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    if (raw is String) {
      for (final T value in values) {
        if (value.name == raw) return value;
      }
    }
    return fallback;
  }
}
