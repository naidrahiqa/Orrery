import 'package:material_ui/material_ui.dart';

enum OriAiProvider { local, groq, gemini, openrouter }

extension OriAiProviderX on OriAiProvider {
  bool get isCloud => this != OriAiProvider.local;

  String get displayName {
    switch (this) {
      case OriAiProvider.local:
        return 'Local';
      case OriAiProvider.groq:
        return 'Groq';
      case OriAiProvider.gemini:
        return 'Google Gemini';
      case OriAiProvider.openrouter:
        return 'OpenRouter';
    }
  }

  String get baseUrl {
    switch (this) {
      case OriAiProvider.local:
        return '';
      case OriAiProvider.groq:
        return 'https://api.groq.com/openai/v1';
      case OriAiProvider.gemini:
        return 'https://generativelanguage.googleapis.com/v1beta/openai';
      case OriAiProvider.openrouter:
        return 'https://openrouter.ai/api/v1';
    }
  }

  String get defaultModel {
    switch (this) {
      case OriAiProvider.local:
        return '';
      case OriAiProvider.groq:
        return 'llama-3.3-70b-versatile';
      case OriAiProvider.gemini:
        return 'gemini-2.5-flash';
      case OriAiProvider.openrouter:
        return 'meta-llama/llama-3.3-70b-instruct:free';
    }
  }
}

@immutable
class OriAiSettings {
  const OriAiSettings({
    this.provider = OriAiProvider.local,
    this.apiKey = '',
    this.model = '',
  });

  final OriAiProvider provider;
  final String apiKey;
  final String model;

  bool get enabled => provider.isCloud && apiKey.trim().isNotEmpty;
  String get effectiveModel =>
      model.trim().isEmpty ? provider.defaultModel : model.trim();

  OriAiSettings copyWith({
    OriAiProvider? provider,
    String? apiKey,
    String? model,
  }) {
    return OriAiSettings(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      model: model ?? this.model,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'provider': provider.name,
    'apiKey': apiKey,
    'model': model,
  };

  static OriAiSettings fromJson(Object? raw) {
    if (raw is! Map) return const OriAiSettings();
    OriAiProvider provider = OriAiProvider.local;
    final Object? rawProvider = raw['provider'];
    if (rawProvider is String) {
      for (final OriAiProvider candidate in OriAiProvider.values) {
        if (candidate.name == rawProvider) provider = candidate;
      }
    }
    return OriAiSettings(
      provider: provider,
      apiKey: raw['apiKey'] is String ? raw['apiKey'] as String : '',
      model: raw['model'] is String ? raw['model'] as String : '',
    );
  }
}
