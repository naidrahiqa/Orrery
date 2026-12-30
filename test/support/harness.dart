import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/app/app.dart';
import 'package:orrery_v4/core/providers/core_providers.dart';
import 'package:orrery_v4/features/ledger/application/ledger_providers.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Harness {
  Harness({
    required this.prefs,
    required this.demo,
    required this.local,
    required this.now,
  });

  final SharedPreferences prefs;
  final LedgerRepository demo;
  final LedgerRepository local;
  final DateTime now;
}

Future<Harness> pumpOrrery(
  WidgetTester tester, {
  DateTime? now,
  Size size = const Size(390, 844),
  double devicePixelRatio = 1.0,
  Map<String, Object> initialPrefs = const <String, Object>{},
  List<Override> overrides = const <Override>[],
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues(initialPrefs);
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final DateTime clockNow = now ?? DateTime(2026, 12, 29, 12, 0);
  final LedgerRepository demo = LedgerRepository.memory(clock: () => clockNow);
  final LedgerRepository local = LedgerRepository.memory(clock: () => clockNow);
  tester.view.physicalSize = size * devicePixelRatio;
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(() async {
    await demo.close();
    await local.close();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => clockNow),
        demoLedgerRepositoryProvider.overrideWithValue(demo),
        localLedgerRepositoryProvider.overrideWithValue(local),
        ...overrides,
      ],
      child: const RepaintBoundary(
        key: Key('golden-boundary'),
        child: OrreryApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return Harness(prefs: prefs, demo: demo, local: local, now: clockNow);
}

Future<void> onboardDemo(WidgetTester tester) async {
  final Finder button = find.byKey(const Key('onboarding-demo'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
