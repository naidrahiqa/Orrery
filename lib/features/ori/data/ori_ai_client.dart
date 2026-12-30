import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../domain/ori_ai_settings.dart';

class OriAiException implements Exception {
  const OriAiException(this.message);
  final String message;
  @override
  String toString() => 'OriAiException: $message';
}

final Provider<OriAiClient> oriAiClientProvider = Provider<OriAiClient>(
  (Ref ref) => OriAiClient(),
);

/// OpenAI-compatible chat completions client used by Groq, Google Gemini's
/// OpenAI endpoint, and OpenRouter. The user's key is only sent to the chosen
/// provider; it is never logged or committed.
class OriAiClient {
  OriAiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<String> complete({
    required OriAiSettings settings,
    required String systemPrompt,
    required List<Map<String, String>> history,
    required String userPrompt,
  }) async {
    if (!settings.enabled) {
      throw const OriAiException('missing api key');
    }
    final Uri endpoint = Uri.parse(
      '${settings.provider.baseUrl}/chat/completions',
    );
    final http.Response response;
    try {
      response = await _client
          .post(
            endpoint,
            headers: <String, String>{
              'Authorization': 'Bearer ${settings.apiKey.trim()}',
              'Content-Type': 'application/json',
              'X-Title': 'Orrery',
            },
            body: jsonEncode(<String, Object?>{
              'model': settings.effectiveModel,
              'messages': <Map<String, String>>[
                <String, String>{'role': 'system', 'content': systemPrompt},
                ...history,
                <String, String>{'role': 'user', 'content': userPrompt},
              ],
              'temperature': 0.4,
              'max_tokens': 450,
            }),
          )
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const OriAiException('timeout');
    } on Object {
      throw const OriAiException('network');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw OriAiException('status ${response.statusCode}');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on Object {
      throw const OriAiException('invalid json');
    }
    if (decoded is! Map) throw const OriAiException('invalid payload');
    final Object? choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const OriAiException('no choices');
    }
    final Object? first = choices.first;
    if (first is! Map) throw const OriAiException('no choice');
    final Object? message = first['message'];
    if (message is! Map) throw const OriAiException('no message');
    final Object? content = message['content'];
    if (content is! String || content.trim().isEmpty) {
      throw const OriAiException('empty reply');
    }
    return content.trim();
  }
}
