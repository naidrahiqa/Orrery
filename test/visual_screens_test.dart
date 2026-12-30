import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> _loadFonts() async {
  final FontLoader roboto = FontLoader('Roboto');
  for (final String weight in <String>[
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
  ]) {
    roboto.addFont(rootBundle.load('assets/fonts/Roboto-$weight.ttf'));
  }
  await roboto.load();
  final FontLoader flex = FontLoader('Roboto Flex');
  for (final String weight in <String>['600', '700']) {
    flex.addFont(rootBundle.load('assets/fonts/RobotoFlex-$weight.ttf'));
  }
  await flex.load();
  final FontLoader symbols = FontLoader('MaterialSymbolsRounded');
  symbols.addFont(rootBundle.load('assets/fonts/MaterialSymbolsRounded.ttf'));
  await symbols.load();
}

Map<String, Object> _appearance({
  String theme = 'solar',
  String accent = 'violet',
  String locale = 'english',
  String textScale = 'normal',
  bool reducedMotion = false,
  bool privacy = false,
}) {
  return <String, Object>{
    'appearance_v4': jsonEncode(<String, Object?>{
      'theme': theme,
      'accent': accent,
      'locale': locale,
      'reducedMotion': reducedMotion,
      'textScale': textScale,
      'haptics': 'full',
      'dynamicColor': false,
    }),
    'privacy_v4': privacy,
  };
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
  });
  await tester.pumpAndSettle();
  await expectLater(
    find.byKey(const Key('golden-boundary')),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Finder _key(String key) => find.byKey(ValueKey<String>(key));

Future<void> _openQuickFeature(WidgetTester tester, String label) async {
  await tester.tap(_key('nav-quick-add'));
  await tester.pumpAndSettle();
  final Finder target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    220,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('welcome solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await _capture(tester, 'welcome_solar_en');
  });

  testWidgets('home solar english', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _capture(tester, 'home_solar_en');
  });

  testWidgets('home solar indonesian privacy', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(locale: 'indonesian', privacy: true),
    );
    await onboardDemo(tester);
    await _capture(tester, 'home_solar_id_privacy');
  });

  testWidgets('home lunar english', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar'),
    );
    await onboardDemo(tester);
    await _capture(tester, 'home_lunar_en');
  });

  testWidgets('home amoled ocean', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'amoled', accent: 'ocean'),
    );
    await onboardDemo(tester);
    await _capture(tester, 'home_amoled_ocean');
  });

  testWidgets('finance solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();
    await _capture(tester, 'finance_solar_en');
  });

  testWidgets('agenda solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-agenda'));
    await tester.pumpAndSettle();
    await _capture(tester, 'agenda_solar_en');
  });

  testWidgets('ori solar with reply', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-suggestion-0'));
    await tester.pumpAndSettle();
    await _capture(tester, 'ori_solar_en');
  });

  testWidgets('appearance lunar', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('home-appearance'));
    await tester.pumpAndSettle();
    await _capture(tester, 'appearance_lunar_en');
  });

  testWidgets('quick add sheet', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-quick-add'));
    await tester.pumpAndSettle();
    await _capture(tester, 'quick_add_solar_en');
  });

  testWidgets('composer expense', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-quick-add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expense'));
    await tester.pumpAndSettle();
    for (final String digit in <String>['4', '2', '0', '0', '0']) {
      await tester.tap(_key('keypad-$digit'));
      await tester.pump();
    }
    await tester.enterText(_key('composer-title-field'), 'Makan siang');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await _capture(tester, 'composer_expense_solar_en');
  });

  testWidgets('home large text narrow', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      size: const Size(320, 640),
      devicePixelRatio: 2,
      initialPrefs: _appearance(textScale: 'huge', reducedMotion: true),
    );
    await onboardDemo(tester);
    await _capture(tester, 'home_large_text_320');
  });

  testWidgets('tablet rail layout', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      size: const Size(1100, 800),
      devicePixelRatio: 1.5,
      initialPrefs: _appearance(),
    );
    await onboardDemo(tester);
    await _capture(tester, 'tablet_home_rail');
  });

  testWidgets('welcome lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await _capture(tester, 'welcome_lunar_id');
  });

  testWidgets('finance lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();
    await _capture(tester, 'finance_lunar_id');
  });

  testWidgets('agenda lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-agenda'));
    await tester.pumpAndSettle();
    await _capture(tester, 'agenda_lunar_id');
  });

  testWidgets('ori lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    await tester.tap(_key('ori-suggestion-0'));
    await tester.pumpAndSettle();
    await _capture(tester, 'ori_lunar_id');
  });

  testWidgets('appearance solar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('home-appearance'));
    await tester.pumpAndSettle();
    await _capture(tester, 'appearance_solar_id');
  });

  testWidgets('statistics solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      _key('finance-shortcut-statistics'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('finance-shortcut-statistics'));
    await tester.pumpAndSettle();
    await _capture(tester, 'statistics_solar_en');
  });

  testWidgets('transfer solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      _key('finance-shortcut-transfer'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('finance-shortcut-transfer'));
    await tester.pumpAndSettle();
    for (final String digit in <String>['1', '0', '0', '0', '0', '0']) {
      await tester.tap(_key('keypad-$digit'));
      await tester.pump();
    }
    await _capture(tester, 'transfer_solar_en');
  });

  testWidgets('composer expense solar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await tester.tap(_key('nav-quick-add'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Pengeluaran'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pengeluaran'));
    await tester.pumpAndSettle();
    for (final String digit in <String>['4', '2', '0', '0', '0']) {
      await tester.tap(_key('keypad-$digit'));
      await tester.pump();
    }
    await tester.enterText(_key('composer-title-field'), 'Makan siang');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await _capture(tester, 'composer_expense_solar_id');
  });

  testWidgets('savings solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Savings');
    await _capture(tester, 'savings_solar_en');
  });

  testWidgets('debts solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Debt');
    await _capture(tester, 'debts_solar_en');
  });

  testWidgets('habits solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Habits');
    await _capture(tester, 'habits_solar_en');
  });

  testWidgets('investments solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Investment');
    await _capture(tester, 'investments_solar_en');
  });

  testWidgets('trading lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Jurnal trading');
    await _capture(tester, 'trading_lunar_id');
  });

  testWidgets('budget solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');
    await _capture(tester, 'budget_solar_en');
  });

  testWidgets('budget lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Anggaran');
    await _capture(tester, 'budget_lunar_id');
  });

  testWidgets('bills solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');
    await tester.tap(_key('budget-open-bills'));
    await tester.pumpAndSettle();
    await _capture(tester, 'bills_solar_en');
  });

  testWidgets('wishlist lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Anggaran');
    await tester.tap(_key('budget-open-wishlist'));
    await tester.pumpAndSettle();
    await _capture(tester, 'wishlist_lunar_id');
  });

  testWidgets('focus ready solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Focus');
    await _capture(tester, 'focus_ready_solar_en');
  });

  testWidgets('focus running solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Focus');
    await tester.enterText(
      _key('focus-activity-field'),
      'Concept presentation',
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('focus-start'));
    await tester.pump(const Duration(seconds: 2));
    await _capture(tester, 'focus_running_solar_en');
    await tester.tap(_key('focus-pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('focus history lunar indonesian', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      devicePixelRatio: 2,
      initialPrefs: _appearance(theme: 'lunar', locale: 'indonesian'),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Fokus');
    await _scrollTo(tester, _key('focus-open-history'));
    await tester.tap(_key('focus-open-history'));
    await tester.pumpAndSettle();
    await _capture(tester, 'focus_history_lunar_id');
  });

  testWidgets('focus stats solar', (WidgetTester tester) async {
    await pumpOrrery(tester, devicePixelRatio: 2, initialPrefs: _appearance());
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Focus');
    await _scrollTo(tester, _key('focus-open-history'));
    await tester.tap(_key('focus-open-history'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, _key('focus-history-open-stats'));
    await tester.tap(_key('focus-history-open-stats'));
    await tester.pumpAndSettle();
    await _capture(tester, 'focus_stats_solar_en');
  });

  testWidgets('budget large text narrow', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      size: const Size(320, 640),
      devicePixelRatio: 2,
      initialPrefs: _appearance(textScale: 'huge', reducedMotion: true),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');
    await _capture(tester, 'budget_large_text_320');
  });

  testWidgets('focus ready large text narrow', (WidgetTester tester) async {
    await pumpOrrery(
      tester,
      size: const Size(320, 640),
      devicePixelRatio: 2,
      initialPrefs: _appearance(textScale: 'huge', reducedMotion: true),
    );
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Focus');
    await _capture(tester, 'focus_ready_large_text_320');
  });
}
