import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../domain/ori_ai_settings.dart';

const String oriAiStorageKey = 'ori_ai_v4';

final NotifierProvider<OriAiController, OriAiSettings> oriAiProvider =
    NotifierProvider<OriAiController, OriAiSettings>(OriAiController.new);

class OriAiController extends Notifier<OriAiSettings> {
  late SharedPreferences _prefs;

  @override
  OriAiSettings build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(oriAiStorageKey);
    if (raw == null || raw.isEmpty) return const OriAiSettings();
    try {
      return OriAiSettings.fromJson(jsonDecode(raw));
    } on Object {
      return const OriAiSettings();
    }
  }

  Future<void> save({
    required OriAiProvider provider,
    required String apiKey,
    required String model,
  }) async {
    final OriAiSettings next = OriAiSettings(
      provider: provider,
      apiKey: apiKey.trim(),
      model: model.trim(),
    );
    state = next;
    await _prefs.setString(oriAiStorageKey, jsonEncode(next.toJson()));
  }
}
