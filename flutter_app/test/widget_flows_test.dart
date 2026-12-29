import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/design_system/tokens/orrery_haptics.dart';
import 'package:orrery_v4/design_system/widgets/orrery_buttons.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';

import 'support/harness.dart';

Finder _key(String key) => find.byKey(ValueKey<String>(key));

Future<void> _scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    220,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _jumpTop(WidgetTester tester) async {
  final ScrollableState scrollable = tester.state<ScrollableState>(
    find.byType(Scrollable).first,
  );
  scrollable.position.jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> _drainTimers(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'onboarding demo → home → start and complete dinner updates budget',
    (WidgetTester tester) async {
      final Harness harness = await pumpOrrery(tester);
      await onboardDemo(tester);

      expect(find.text('IDR 92,000'), findsOneWidget);
      expect(find.text('IDR 12,480,000'), findsWidgets);

      final Finder dinnerAction = _key('agenda-action-a_dinner');
      await _scrollTo(tester, dinnerAction);
      await tester.tap(dinnerAction);
      await tester.pumpAndSettle();

      LedgerSnapshot snap = await harness.demo.loadSnapshot();
      expect(snap.reservedMinor, 5000000);
      expect(snap.availableForDay(harness.now), 4200000);
      expect(snap.totalBalanceMinor, 1248000000);

      await _jumpTop(tester);
      expect(find.text('IDR 42,000'), findsOneWidget);
      expect(find.text('IDR 12,480,000'), findsWidgets);

      // Complete the running agenda with 30,000 actual spending.
      await _scrollTo(tester, dinnerAction);
      await tester.tap(dinnerAction);
      await tester.pumpAndSettle();
      expect(find.text('Complete agenda'), findsOneWidget);
      await tester.enterText(_key('agenda-actual-field'), '30000');
      await tester.pump();
      final Finder completeButton = find.widgetWithText(
        OrreryPrimaryButton,
        'Complete',
      );
      await tester.ensureVisible(completeButton);
      await tester.pumpAndSettle();
      await tester.tap(completeButton);
      await tester.pumpAndSettle();

      expect(find.text('Agenda completed'), findsOneWidget);
      snap = await harness.demo.loadSnapshot();
      expect(snap.spentOn(harness.now), 8800000);
      expect(snap.reservedMinor, 0);
      expect(snap.availableForDay(harness.now), 6200000);
      expect(snap.totalBalanceMinor, 1245000000);
      expect(snap.balanceOfWallet('w_dana'), 245000000);

      await _jumpTop(tester);
      expect(find.text('IDR 62,000'), findsOneWidget);
      expect(find.text('IDR 12,450,000'), findsWidgets);
      await _drainTimers(tester);
    },
  );

  testWidgets(
    'finance privacy, search, period navigation and budget shortcut',
    (WidgetTester tester) async {
      final Harness harness = await pumpOrrery(tester);
      await onboardDemo(tester);
      await tester.tap(_key('nav-finance'));
      await tester.pumpAndSettle();

      expect(find.text('Finance'), findsWidgets);
      expect(find.text('Total balance'), findsOneWidget);
      expect(find.text('IDR 12,480,000'), findsOneWidget);
      expect(find.text('Wallet 1 of 3'), findsOneWidget);

      // Privacy hides every money figure and chart proportions mask.
      await tester.tap(_key('finance-privacy'));
      await tester.pumpAndSettle();
      expect(find.text('Rp••••••'), findsWidgets);
      expect(find.text('IDR 12,480,000'), findsNothing);
      expect(find.text('IDR 2,480,000'), findsNothing);

      await tester.tap(_key('finance-privacy'));
      await tester.pumpAndSettle();
      expect(find.text('IDR 12,480,000'), findsOneWidget);

      // Search filters by title and shows the empty state for no matches.
      await tester.tap(_key('finance-search-toggle'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('finance-search-field'), 'Breakfast');
      await tester.pumpAndSettle();
      expect(find.text('Breakfast'), findsOneWidget);
      expect(find.text('Gojek'), findsNothing);
      await tester.enterText(_key('finance-search-field'), 'zzz-none');
      await tester.pumpAndSettle();
      await _scrollTo(tester, find.text('No matching transactions.'));
      expect(find.text('No matching transactions.'), findsOneWidget);
      await _jumpTop(tester);
      await tester.tap(_key('finance-search-toggle'));
      await tester.pumpAndSettle();

      // Month navigation goes to November and back.
      await _scrollTo(tester, _key('finance-period-prev'));
      await tester.tap(_key('finance-period-prev'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsWidgets);
      expect(find.text('No transactions this month yet.'), findsOneWidget);
      await tester.tap(_key('finance-period-next'));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsWidgets);

      // Chart bucket tooltip works and respects privacy.
      await _jumpTop(tester);
      await _scrollTo(tester, _key('finance-bucket-0'));
      await tester.tap(_key('finance-bucket-0'));
      await tester.pumpAndSettle();
      expect(_key('finance-chart-tooltip'), findsOneWidget);
      expect(find.textContaining('Income IDR 8,000,000'), findsWidgets);

      // Budget shortcut opens the daily budget sheet and saves a new limit.
      await _scrollTo(tester, _key('finance-shortcut-budget'));
      await tester.tap(_key('finance-shortcut-budget'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('daily-budget-field'), '200000');
      await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
      await tester.pumpAndSettle();
      expect(_key('daily-budget-field'), findsNothing);
      final LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
      expect(snapshot.dailyLimitMinor, 20000000);
      expect(snapshot.availableForDay(harness.now), 14200000);
      await _drainTimers(tester);
    },
  );

  testWidgets('finance add wallet validates and updates total immediately', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, _key('finance-add-wallet'));
    await tester.tap(_key('finance-add-wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Add wallet'), findsWidgets);

    // Empty name is rejected with an inline message.
    await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet name is required.'), findsOneWidget);

    await tester.enterText(_key('wallet-name-field'), 'Bank Baru');
    await tester.enterText(_key('wallet-opening-field'), '125000');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Wallet 1 of 4'), findsOneWidget);
    final LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.wallets.length, 4);
    expect(snapshot.totalBalanceMinor, 1260500000);
    await _jumpTop(tester);
    expect(find.text('IDR 12,605,000'), findsWidgets);
  });

  testWidgets(
    'quick add composer saves, detects duplicates, undoes and rejects overdraft',
    (WidgetTester tester) async {
      final Harness harness = await pumpOrrery(tester);
      await onboardDemo(tester);

      Future<void> openExpenseComposer() async {
        await tester.tap(_key('nav-quick-add'));
        await tester.pumpAndSettle();
        expect(find.text('Quick add'), findsOneWidget);
        await tester.tap(find.text('Expense'));
        await tester.pumpAndSettle();
        expect(find.text('Record expense'), findsOneWidget);
      }

      Future<void> fillComposer({
        required String title,
        required String digits,
      }) async {
        for (final String digit in digits.split('')) {
          await tester.tap(_key('keypad-$digit'));
          await tester.pump();
        }
        await tester.enterText(_key('composer-title-field'), title);
        await tester.pump();
      }

      // Save a 12,000 expense and undo it from the snackbar.
      await openExpenseComposer();
      await fillComposer(title: 'Kopi', digits: '12000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(_key('composer-save'));
      await tester.pumpAndSettle();
      expect(find.text('Expense saved'), findsOneWidget);
      LedgerSnapshot snap = await harness.demo.loadSnapshot();
      expect(snap.spentOn(harness.now), 7000000);
      expect(snap.balanceOfWallet('w_dana'), 246800000);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      snap = await harness.demo.loadSnapshot();
      expect(snap.spentOn(harness.now), 5800000);
      expect(snap.balanceOfWallet('w_dana'), 248000000);
      await _drainTimers(tester);

      // Save again, then repeat to trigger the duplicate confirmation.
      await openExpenseComposer();
      await fillComposer(title: 'Kopi', digits: '12000');
      await tester.tap(_key('composer-save'));
      await tester.pumpAndSettle();
      await _drainTimers(tester);

      await openExpenseComposer();
      await fillComposer(title: 'Kopi', digits: '12000');
      await tester.tap(_key('composer-save'));
      await tester.pumpAndSettle();
      expect(find.text('This looks like a duplicate'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Record expense'), findsOneWidget);
      snap = await harness.demo.loadSnapshot();
      expect(
        snap.entries
            .where((Entry e) => e.title == 'Kopi' && e.voidedAt == null)
            .length,
        1,
      );

      await tester.tap(_key('composer-save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save anyway'));
      await tester.pumpAndSettle();
      snap = await harness.demo.loadSnapshot();
      expect(
        snap.entries
            .where((Entry e) => e.title == 'Kopi' && e.voidedAt == null)
            .length,
        2,
      );
      await _drainTimers(tester);

      // Overdraft is rejected with an honest inline error and no write.
      await openExpenseComposer();
      await fillComposer(title: 'Terlalu besar', digits: '90000000');
      await tester.tap(_key('composer-save'));
      await tester.pumpAndSettle();
      expect(
        find.text('This wallet doesn’t have enough balance for that expense.'),
        findsOneWidget,
      );
      snap = await harness.demo.loadSnapshot();
      expect(
        snap.entries.where((Entry e) => e.title == 'Terlalu besar'),
        isEmpty,
      );
      expect(snap.spentOn(harness.now), 8200000);
    },
  );

  testWidgets(
    'agenda screen adds agenda and completes using linked existing expense',
    (WidgetTester tester) async {
      final Harness harness = await pumpOrrery(tester);
      await onboardDemo(tester);
      await tester.tap(_key('nav-agenda'));
      await tester.pumpAndSettle();
      expect(find.text('Agenda'), findsWidgets);
      expect(find.text('3 of 5 done'), findsOneWidget);

      // Add a planned agenda with an estimate and wallet.
      await tester.tap(_key('agenda-add'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('agenda-title-field'), 'Kopi sore');
      await tester.enterText(_key('agenda-time-field'), '15:00');
      await tester.enterText(_key('agenda-estimate-field'), '20000');
      await tester.tap(find.text('DANA').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Kopi sore'), findsOneWidget);

      // Start dinner from the agenda card.
      final Finder startDinner = _key('agenda-start-a_dinner');
      await _scrollTo(tester, startDinner);
      await tester.tap(startDinner);
      await tester.pumpAndSettle();
      LedgerSnapshot snap = await harness.demo.loadSnapshot();
      expect(snap.reservedMinor, 5000000);
      final Agenda dinner = snap.agendas.firstWhere(
        (Agenda a) => a.id == 'a_dinner',
      );
      expect(dinner.stage, stageRunning);

      // Record an existing expense, then link it via the completion sheet.
      final String expenseId = await harness.demo.recordEntry(
        kind: kindExpense,
        title: 'Makan malam',
        category: 'cat_food',
        amountMinor: 3000000,
        walletId: 'w_dana',
        occurredAt: DateTime(2026, 12, 29, 19, 10),
      );
      await tester.pumpAndSettle();
      final Finder completeDinner = _key('agenda-complete-a_dinner');
      await _scrollTo(tester, completeDinner);
      await tester.tap(completeDinner);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Link an expense you already recorded'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Makan malam').last);
      await tester.pumpAndSettle();
      final Finder completeButton = find.widgetWithText(
        OrreryPrimaryButton,
        'Complete',
      );
      await tester.ensureVisible(completeButton);
      await tester.pumpAndSettle();
      await tester.tap(completeButton);
      await tester.pumpAndSettle();

      expect(find.text('Agenda completed'), findsOneWidget);
      snap = await harness.demo.loadSnapshot();
      expect(snap.reservedMinor, 0);
      expect(snap.spentOn(harness.now), 8800000);
      expect(snap.availableForDay(harness.now), 6200000);
      expect(snap.totalBalanceMinor, 1245000000);
      expect(snap.settlementForAgenda('a_dinner')?.entryId, expenseId);
      await _drainTimers(tester);
    },
  );

  testWidgets('appearance settings change live and persist', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);

    await tester.tap(_key('home-appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);

    await tester.tap(_key('theme-lunar'));
    await tester.pumpAndSettle();
    final BuildContext ctx = tester.element(find.text('Appearance').first);
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await _scrollTo(tester, _key('language-indonesian'));
    await tester.tap(_key('language-indonesian'));
    await tester.pumpAndSettle();
    await _jumpTop(tester);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Rp42.000'), findsOneWidget);
    expect(find.text('IDR 42,000'), findsNothing);

    await _scrollTo(tester, _key('text-scale-huge'));
    await tester.tap(_key('text-scale-huge'));
    await tester.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(tester.element(find.byType(ListView).first))
          .scale(10),
      20,
    );

    await _scrollTo(tester, _key('motion-reduced'));
    await tester.tap(_key('motion-reduced'));
    await tester.pumpAndSettle();
    expect(
      MediaQuery.disableAnimationsOf(
        tester.element(find.byType(ListView).first),
      ),
      isTrue,
    );

    await _scrollTo(tester, _key('haptics-off'));
    await tester.tap(_key('haptics-off'));
    await tester.pumpAndSettle();
    expect(OrreryHaptics.level, OrreryHapticLevel.off);

    await _jumpTop(tester);
    await _scrollTo(tester, _key('accent-ocean'));
    await tester.tap(_key('accent-ocean'));
    await tester.pumpAndSettle();

    final String? saved = harness.prefs.getString('appearance_v4');
    expect(saved, isNotNull);
    final Map<String, dynamic> map = jsonDecode(saved!) as Map<String, dynamic>;
    expect(map['theme'], 'lunar');
    expect(map['locale'], 'indonesian');
    expect(map['textScale'], 'huge');
    expect(map['reducedMotion'], true);
    expect(map['haptics'], 'off');
    expect(map['accent'], 'ocean');
    await _drainTimers(tester);
  });

  testWidgets('onboarding local empty state adds wallet and budget', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await tester.tap(_key('onboarding-local'));
    await tester.pumpAndSettle();

    expect(find.text('Start with your wallet'), findsOneWidget);
    await tester.tap(find.text('Add a wallet').first);
    await tester.pumpAndSettle();
    await tester.enterText(_key('wallet-name-field'), 'Dompet');
    await tester.enterText(_key('wallet-opening-field'), '100000');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
    await tester.pumpAndSettle();

    // Home immediately asks for a daily budget after the first wallet.
    expect(_key('daily-budget-field'), findsOneWidget);
    await tester.enterText(_key('daily-budget-field'), '50000');
    await tester.tap(find.widgetWithText(OrreryPrimaryButton, 'Save'));
    await tester.pumpAndSettle();

    final LedgerSnapshot snapshot = await harness.local.loadSnapshot();
    expect(snapshot.totalBalanceMinor, 10000000);
    expect(snapshot.dailyLimitMinor, 5000000);
    expect(find.text('IDR 100,000'), findsWidgets);
    expect(find.text('IDR 50,000'), findsWidgets);
    await _drainTimers(tester);
  });

  testWidgets('Ori local replies recompute live under privacy mode', (
    WidgetTester tester,
  ) async {
    await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();

    expect(find.text('Local mode · cloud AI off'), findsOneWidget);
    await tester.tap(_key('ori-suggestion-0'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Today’s remaining budget is IDR 92,000 (IDR 58,000 spent, IDR 0 reserved).',
      ),
      findsOneWidget,
    );

    // Typed question resolves the next agenda.
    await tester.enterText(_key('ori-input'), 'What is my next agenda?');
    await tester.pump();
    await tester.tap(_key('ori-send'));
    await tester.pumpAndSettle();
    expect(
      find.text('Next agenda: 10:00 — Concept presentation.'),
      findsOneWidget,
    );

    // Turning on privacy on Home masks the stored assistant reply too.
    await tester.tap(_key('nav-home'));
    await tester.pumpAndSettle();
    await tester.tap(_key('home-privacy'));
    await tester.pumpAndSettle();
    expect(find.text('Rp••••••'), findsWidgets);
    await tester.tap(_key('nav-ori'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Today’s remaining budget is Rp•••••• (Rp•••••• spent, Rp•••••• reserved).',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'extreme text scale 2× on a 320-wide screen renders without overflow',
    (WidgetTester tester) async {
      final Map<String, Object> prefs = <String, Object>{
        'appearance_v4': jsonEncode(<String, Object?>{
          'theme': 'solar',
          'accent': 'violet',
          'locale': 'english',
          'reducedMotion': true,
          'textScale': 'huge',
          'haptics': 'off',
          'dynamicColor': false,
        }),
      };
      await pumpOrrery(tester, size: const Size(320, 640), initialPrefs: prefs);
      expect(find.text('One place for your money and time.'), findsOneWidget);

      // Appearance is reachable before onboarding.
      await tester.tap(_key('welcome-appearance'));
      await tester.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      await tester.tap(_key('appearance-back'));
      await tester.pumpAndSettle();

      await onboardDemo(tester);
      expect(find.text('Available today'), findsOneWidget);

      for (final String tab in <String>[
        'nav-finance',
        'nav-agenda',
        'nav-ori',
        'nav-home',
      ]) {
        await tester.tap(_key(tab));
        await tester.pumpAndSettle();
      }

      // Quick add composer at 2× text and 320px width.
      await tester.tap(_key('nav-quick-add'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Expense'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expense'));
      await tester.pumpAndSettle();
      expect(find.text('Record expense'), findsOneWidget);
      await _drainTimers(tester);
    },
  );
}
