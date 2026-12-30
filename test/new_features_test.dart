import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/features/integrations/application/external_info_controller.dart';
import 'package:orrery_v4/features/integrations/data/external_info_service.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';
import 'package:orrery_v4/features/ori/application/ori_ai_controller.dart';
import 'package:orrery_v4/features/ori/data/ori_ai_client.dart';

import 'support/harness.dart';

Finder _key(String key) => find.byKey(ValueKey<String>(key));

Future<void> _drainTimers(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('profile sheet changes preset avatar and display name', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('home-appearance'));
    await tester.pumpAndSettle();
    expect(_key('appearance-profile'), findsOneWidget);
    await tester.tap(_key('appearance-profile'));
    await tester.pumpAndSettle();

    await tester.tap(_key('profile-preset-1'));
    await tester.pumpAndSettle();
    final String? avatarRaw = harness.prefs.getString('profile_avatar_v4_demo');
    expect(avatarRaw, isNotNull);
    expect(avatarRaw, contains('preset'));
    expect(avatarRaw, contains('"presetIndex":1'));

    await tester.enterText(_key('profile-name-field'), 'Nadia');
    await tester.ensureVisible(_key('profile-name-save'));
    await tester.pumpAndSettle();
    await tester.tap(_key('profile-name-save'));
    await tester.pumpAndSettle();
    final LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.profile?.name, 'Nadia');
    expect(find.text('Name updated.'), findsOneWidget);

    await _drainTimers(tester);
  });

  testWidgets('home widgets can be hidden, restored, and reordered', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    expect(_key('home-info-card'), findsOneWidget);

    await tester.tap(_key('home-widgets'));
    await tester.pumpAndSettle();
    final Finder hideInfo = _key('reorder-visibility-info');
    await tester.ensureVisible(hideInfo);
    await tester.pumpAndSettle();
    await tester.tap(hideInfo);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(_key('home-info-card'), findsNothing);
    expect(harness.prefs.getStringList('home_hidden_v4'), contains('info'));

    await tester.tap(_key('home-widgets'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('reorder-visibility-info'));
    await tester.pumpAndSettle();
    await tester.tap(_key('reorder-visibility-info'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(_key('home-info-card'), findsOneWidget);
    expect(
      harness.prefs.getStringList('home_hidden_v4') ?? <String>[],
      isNot(contains('info')),
    );
  });

  testWidgets('info card renders cached rates and holidays offline', (
    WidgetTester tester,
  ) async {
    final Map<String, Object> prefs = <String, Object>{
      'external_info_v4': jsonEncode(<String, Object?>{
        'rates': <String, Object?>{
          'base': 'IDR',
          'fetchedAt': DateTime(2026, 12, 29, 9, 15).toIso8601String(),
          'rates': <String, double>{'USD': 16000},
        },
        'holidays': <Map<String, String>>[
          <String, String>{
            'date': '2027-01-01',
            'localName': 'Tahun Baru Masehi',
            'name': "New Year's Day",
          },
        ],
      }),
    };
    await pumpOrrery(tester, initialPrefs: prefs);
    await onboardDemo(tester);
    expect(find.text('1 USD = IDR 16,000'), findsOneWidget);
    expect(find.textContaining("New Year's Day"), findsOneWidget);
    expect(_key('info-refresh'), findsOneWidget);
  });

  testWidgets('info card loads free public data on demand', (
    WidgetTester tester,
  ) async {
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
      return http.Response('[]', 200);
    });
    final Harness harness = await pumpOrrery(
      tester,
      overrides: [
        externalInfoServiceProvider.overrideWithValue(
          ExternalInfoService(client: client),
        ),
      ],
    );
    await onboardDemo(tester);
    expect(_key('info-load'), findsOneWidget);
    await tester.ensureVisible(_key('info-load'));
    await tester.pumpAndSettle();
    await tester.tap(_key('info-load'));
    await tester.pumpAndSettle();
    expect(find.text('1 USD = IDR 16,000'), findsOneWidget);
    expect(harness.prefs.getString(externalInfoStorageKey), isNotNull);
  });

  testWidgets('Ori AI settings save provider, key, and model locally', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-settings'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-provider-gemini'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('ori-api-key'), 'test-gemini-key');
    await tester.enterText(_key('ori-model'), 'gemini-2.0-flash');
    await tester.ensureVisible(_key('ori-ai-save'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-ai-save'));
    await tester.pumpAndSettle();
    expect(find.text('Cloud AI · Google Gemini'), findsOneWidget);
    final String? raw = harness.prefs.getString(oriAiStorageKey);
    expect(raw, isNotNull);
    expect(raw, contains('gemini'));
    expect(raw, contains('test-gemini-key'));
  });

  testWidgets('Ori cloud reply renders and sends ledger context', (
    WidgetTester tester,
  ) async {
    late http.Request captured;
    final MockClient client = MockClient((http.Request request) async {
      captured = request;
      return http.Response(
        jsonEncode(<String, Object?>{
          'choices': <Map<String, Object?>>[
            <String, Object?>{
              'message': <String, String>{
                'role': 'assistant',
                'content': 'Cloud says your budget is healthy.',
              },
            },
          ],
        }),
        200,
      );
    });
    await pumpOrrery(
      tester,
      initialPrefs: <String, Object>{
        oriAiStorageKey: jsonEncode(<String, Object?>{
          'provider': 'groq',
          'apiKey': 'test-key',
          'model': '',
        }),
      },
      overrides: [
        oriAiClientProvider.overrideWithValue(OriAiClient(client: client)),
      ],
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    expect(find.text('Cloud AI · Groq'), findsOneWidget);
    await tester.tap(_key('ori-suggestion-0'));
    await tester.pumpAndSettle();
    expect(find.text('Cloud says your budget is healthy.'), findsOneWidget);
    expect(captured.headers['Authorization'], 'Bearer test-key');
    final Map<String, dynamic> body =
        jsonDecode(captured.body) as Map<String, dynamic>;
    final List<dynamic> messages = body['messages'] as List<dynamic>;
    expect(
      (messages.first as Map<String, dynamic>)['content'],
      contains('IDR 92,000'),
    );
    expect(body['model'], 'llama-3.3-70b-versatile');
  });

  testWidgets('Ori cloud failure falls back to local answer with notice', (
    WidgetTester tester,
  ) async {
    final MockClient client = MockClient(
      (http.Request request) async => http.Response('server error', 500),
    );
    await pumpOrrery(
      tester,
      initialPrefs: <String, Object>{
        oriAiStorageKey: jsonEncode(<String, Object?>{
          'provider': 'openrouter',
          'apiKey': 'test-key',
          'model': '',
        }),
      },
      overrides: [
        oriAiClientProvider.overrideWithValue(OriAiClient(client: client)),
      ],
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-suggestion-0'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Today’s remaining budget is IDR 92,000 (IDR 58,000 spent, IDR 0 reserved).',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Cloud AI couldn’t be reached — showing the local answer.'),
      findsOneWidget,
    );
  });
}
