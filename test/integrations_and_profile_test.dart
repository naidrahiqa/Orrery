import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/core/providers/core_providers.dart';
import 'package:orrery_v4/features/integrations/application/external_info_controller.dart';
import 'package:orrery_v4/features/integrations/data/external_info_service.dart';
import 'package:orrery_v4/features/integrations/domain/external_info.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';
import 'package:orrery_v4/features/ori/data/ori_ai_client.dart';
import 'package:orrery_v4/features/ori/domain/ori_ai_settings.dart';
import 'package:orrery_v4/features/ori/domain/ori_context.dart';
import 'package:orrery_v4/features/profile/application/profile_avatar_controller.dart';
import 'package:orrery_v4/features/profile/domain/profile_avatar.dart';
import 'package:orrery_v4/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('en');
    await initializeDateFormatting('id');
  });

  test('exchange rate client inverts IDR rates and parses holidays', () async {
    final MockClient client = MockClient((http.Request request) async {
      if (request.url.toString() == 'https://open.er-api.com/v6/latest/IDR') {
        return http.Response(
          jsonEncode(<String, Object?>{
            'result': 'success',
            'rates': <String, Object?>{
              'USD': 0.0000625,
              'SGD': 0.000084,
              'MYR': 0.00028,
              'EUR': 0.000058,
              'JPY': 0.0097,
            },
          }),
          200,
        );
      }
      final String path = request.url.path;
      if (path.endsWith('/2026/ID')) {
        return http.Response(
          jsonEncode(<Map<String, String>>[
            <String, String>{
              'date': '2026-12-25',
              'localName': 'Hari Raya Natal',
              'name': 'Christmas Day',
            },
          ]),
          200,
        );
      }
      if (path.endsWith('/2027/ID')) {
        return http.Response(
          jsonEncode(<Map<String, String>>[
            <String, String>{
              'date': '2027-01-01',
              'localName': 'Tahun Baru Masehi',
              'name': "New Year's Day",
            },
          ]),
          200,
        );
      }
      return http.Response('not found', 404);
    });
    final ExternalInfoService service = ExternalInfoService(
      client: client,
      clock: () => DateTime(2026, 12, 30, 9, 30),
    );
    final ExchangeRates rates = await service.fetchRates();
    expect(rates.base, 'IDR');
    expect(rates.rates['USD'], closeTo(16000, 0.01));
    expect(rates.rates['SGD'], closeTo(11904.76, 0.1));
    final List<PublicHoliday> holidays = await service.fetchHolidays(2026);
    expect(holidays.length, 2);
    expect(holidays.first.date, DateTime(2026, 12, 25));
    expect(holidays.first.displayName('en'), 'Christmas Day');
    expect(holidays.first.displayName('id'), 'Hari Raya Natal');
    expect(holidays.last.date, DateTime(2027, 1, 1));
  });

  test('external info controller refreshes and persists cache', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final MockClient client = MockClient((http.Request request) async {
      if (request.url.toString() == 'https://open.er-api.com/v6/latest/IDR') {
        return http.Response(
          jsonEncode(<String, Object?>{
            'result': 'success',
            'rates': <String, Object?>{'USD': 0.0000625},
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode(<Map<String, String>>[
          <String, String>{
            'date': '2027-01-01',
            'localName': 'Tahun Baru Masehi',
            'name': "New Year's Day",
          },
        ]),
        200,
      );
    });
    final ProviderContainer container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 30)),
        externalInfoServiceProvider.overrideWithValue(
          ExternalInfoService(client: client),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(externalInfoProvider).hasData, isFalse);
    await container.read(externalInfoProvider.notifier).refresh();
    final ExternalInfoState state = container.read(externalInfoProvider);
    expect(state.loading, isFalse);
    expect(state.error, isFalse);
    expect(state.rates?.rates['USD'], closeTo(16000, 0.01));
    expect(state.holidays.length, 1);
    expect(
      state.nextHoliday(DateTime(2026, 12, 30))?.date,
      DateTime(2027, 1, 1),
    );
    expect(prefs.getString(externalInfoStorageKey), isNotNull);

    final ProviderContainer restored = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(restored.dispose);
    final ExternalInfoState cached = restored.read(externalInfoProvider);
    expect(cached.rates?.rates['USD'], closeTo(16000, 0.01));
    expect(cached.holidays.length, 1);
  });

  test('profile avatar controller persists presets and clears', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'profile_mode_v4': 'demo',
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final ProviderContainer container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    expect(container.read(profileAvatarProvider).isInitial, isTrue);
    await container.read(profileAvatarProvider.notifier).setPreset(2);
    expect(
      container.read(profileAvatarProvider).kind,
      ProfileAvatarKind.preset,
    );
    expect(container.read(profileAvatarProvider).presetIndex, 2);
    expect(prefs.getString('${profileAvatarStoragePrefix}demo'), isNotNull);
    await container.read(profileAvatarProvider.notifier).clear();
    expect(container.read(profileAvatarProvider).isInitial, isTrue);
  });

  test(
    'Ori AI client calls OpenAI-compatible endpoint and parses reply',
    () async {
      late http.Request captured;
      final MockClient client = MockClient((http.Request request) async {
        captured = request;
        return http.Response(
          jsonEncode(<String, Object?>{
            'choices': <Map<String, Object?>>[
              <String, Object?>{
                'message': <String, String>{
                  'role': 'assistant',
                  'content': '  Budget aman hari ini.  ',
                },
              },
            ],
          }),
          200,
        );
      });
      final OriAiClient ai = OriAiClient(client: client);
      final String reply = await ai.complete(
        settings: const OriAiSettings(
          provider: OriAiProvider.groq,
          apiKey: 'test-key',
        ),
        systemPrompt: 'system prompt',
        history: const <Map<String, String>>[
          <String, String>{'role': 'user', 'content': 'halo'},
        ],
        userPrompt: 'berapa sisa budget?',
      );
      expect(reply, 'Budget aman hari ini.');
      expect(
        captured.url.toString(),
        'https://api.groq.com/openai/v1/chat/completions',
      );
      expect(captured.headers['Authorization'], 'Bearer test-key');
      final Map<String, dynamic> body =
          jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['model'], 'llama-3.3-70b-versatile');
      expect((body['messages'] as List<dynamic>).length, 3);
    },
  );

  test('Ori AI client rejects non-2xx responses', () async {
    final MockClient client = MockClient(
      (http.Request request) async => http.Response('unauthorized', 401),
    );
    final OriAiClient ai = OriAiClient(client: client);
    expect(
      () => ai.complete(
        settings: const OriAiSettings(
          provider: OriAiProvider.openrouter,
          apiKey: 'bad-key',
        ),
        systemPrompt: 'system',
        history: const <Map<String, String>>[],
        userPrompt: 'hi',
      ),
      throwsA(isA<OriAiException>()),
    );
  });

  test('Ori cloud prompt masks every amount under privacy mode', () async {
    final LedgerRepository repo = LedgerRepository.memory(
      clock: () => DateTime(2026, 12, 29, 12, 0),
    );
    addTearDown(repo.close);
    await repo.seedDemo();
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    const OriAiSettings settings = OriAiSettings();
    expect(settings.enabled, isFalse);
    final String publicPrompt = buildOriSystemPrompt(
      snapshot: snapshot,
      now: DateTime(2026, 12, 29, 12, 0),
      languageCode: 'en',
      l10n: en,
      privacy: false,
    );
    expect(publicPrompt, contains('IDR 92,000'));
    final String privatePrompt = buildOriSystemPrompt(
      snapshot: snapshot,
      now: DateTime(2026, 12, 29, 12, 0),
      languageCode: 'en',
      l10n: en,
      privacy: true,
    );
    expect(privatePrompt, contains('Rp••••••'));
    expect(privatePrompt, isNot(contains('92,000')));
    expect(privatePrompt, isNot(contains('12,480,000')));
    expect(privatePrompt, isNot(contains('3,520,000')));
  });
}
