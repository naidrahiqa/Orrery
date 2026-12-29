import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';
import 'package:orrery_v4/features/planning/domain/planning_math.dart';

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

Future<void> _openQuickFeature(WidgetTester tester, String label) async {
  await tester.tap(_key('nav-quick-add'));
  await tester.pumpAndSettle();
  final Finder target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _confirmDelete(WidgetTester tester) async {
  await tester.tap(find.text('Delete'));
  await tester.pumpAndSettle();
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

void main() {
  testWidgets('savings flow adds, deposits, validates, and deletes a goal', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Savings');
    expect(find.text('Savings'), findsOneWidget);
    expect(find.text('IDR 4,750,000'), findsOneWidget);
    expect(find.text('Emergency fund'), findsOneWidget);

    await tester.tap(_key('savings-add'));
    await tester.pumpAndSettle();
    // Empty form shows inline validation and writes nothing.
    await tester.tap(_key('savings-save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid amount.'), findsOneWidget);
    expect((await harness.demo.loadSnapshot()).savingsGoals.length, 2);

    await tester.enterText(_key('savings-name-field'), 'Camera');
    await tester.enterText(_key('savings-target-field'), '8000000');
    await tester.enterText(_key('savings-saved-field'), '9000000');
    await tester.tap(_key('savings-save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saved amount can’t be more than the target.'),
      findsOneWidget,
    );

    await tester.enterText(_key('savings-saved-field'), '1000000');
    await tester.tap(_key('savings-color-ocean'));
    await tester.pumpAndSettle();
    await tester.tap(_key('savings-save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    final LedgerSnapshot added = await harness.demo.loadSnapshot();
    final SavingsGoal goal = added.savingsGoals.firstWhere(
      (SavingsGoal g) => g.name == 'Camera',
    );
    expect(goal.targetMinor, 800000000);
    expect(goal.savedMinor, 100000000);
    expect(goal.colorKey, 'ocean');
    expect(find.text('Camera'), findsOneWidget);

    await _scrollTo(tester, _key('savings-deposit-${goal.id}'));
    await tester.tap(_key('savings-deposit-${goal.id}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('savings-deposit-field'), '2500000');
    await tester.tap(_key('savings-deposit-save'));
    await tester.pumpAndSettle();
    expect(find.text('Funds added'), findsOneWidget);
    final LedgerSnapshot deposited = await harness.demo.loadSnapshot();
    expect(
      deposited.savingsGoals
          .firstWhere((SavingsGoal g) => g.id == goal.id)
          .savedMinor,
      350000000,
    );

    await _scrollTo(tester, _key('savings-delete-${goal.id}'));
    await tester.tap(_key('savings-delete-${goal.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Camera?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Deleted'), findsOneWidget);
    expect(find.text('Camera'), findsNothing);
    expect((await harness.demo.loadSnapshot()).savingsGoals.length, 2);

    await tester.tap(_key('savings-back'));
    await tester.pumpAndSettle();
    expect(_key('nav-quick-add'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('debts flow records payment with and without a wallet', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Debt');
    expect(find.text('Debts'), findsOneWidget);
    expect(find.text('Net position'), findsOneWidget);
    expect(find.text('Laptop installment'), findsOneWidget);

    await tester.tap(_key('debts-add'));
    await tester.pumpAndSettle();
    await tester.tap(_key('debt-save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid amount.'), findsOneWidget);

    await tester.enterText(_key('debt-name-field'), 'Kartu kredit');
    await tester.enterText(_key('debt-total-field'), '3000000');
    await tester.enterText(_key('debt-note-field'), 'Bunga rendah');
    await tester.tap(_key('debt-direction-owed_by_me'));
    await tester.pumpAndSettle();
    await tester.tap(_key('debt-save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final Debt debt = snapshot.debts.firstWhere(
      (Debt d) => d.name == 'Kartu kredit',
    );
    expect(debt.totalMinor, 300000000);
    expect(debt.note, 'Bunga rendah');

    // Pay without linking a wallet: only the debt changes.
    await _scrollTo(tester, _key('debt-pay-${debt.id}'));
    final int entriesBefore = snapshot.entries.length;
    await tester.tap(_key('debt-pay-${debt.id}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('debt-payment-field'), '1000000');
    await tester.tap(_key('debt-payment-save'));
    await tester.pumpAndSettle();
    expect(find.text('Payment recorded'), findsOneWidget);
    snapshot = await harness.demo.loadSnapshot();
    expect(
      snapshot.debts.firstWhere((Debt d) => d.id == debt.id).paidMinor,
      100000000,
    );
    expect(snapshot.entries.length, entriesBefore);

    // Pay with DANA linked: a ledger expense and balance change appear.
    final int danaBefore = snapshot.balanceOfWallet('w_dana');
    await _scrollTo(tester, _key('debt-pay-${debt.id}'));
    await tester.tap(_key('debt-pay-${debt.id}'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('debt-payment-field'), '500000');
    await tester.ensureVisible(_key('debt-payment-wallet-w_dana'));
    await tester.pumpAndSettle();
    await tester.tap(_key('debt-payment-wallet-w_dana'));
    await tester.pumpAndSettle();
    await tester.tap(_key('debt-payment-save'));
    await tester.pumpAndSettle();
    snapshot = await harness.demo.loadSnapshot();
    expect(
      snapshot.debts.firstWhere((Debt d) => d.id == debt.id).paidMinor,
      150000000,
    );
    expect(snapshot.entries.length, entriesBefore + 1);
    final Entry created = snapshot.entries.firstWhere(
      (Entry e) => e.source == 'debt:${debt.id}',
    );
    expect(created.kind, kindExpense);
    expect(created.category, 'cat_other');
    expect(created.amountMinor, 50000000);
    expect(snapshot.balanceOfWallet('w_dana'), danaBefore - 50000000);

    await _scrollTo(tester, _key('debt-delete-${debt.id}'));
    await tester.tap(_key('debt-delete-${debt.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Kartu kredit?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Deleted'), findsOneWidget);
    expect((await harness.demo.loadSnapshot()).debts.length, 2);

    await tester.tap(_key('debts-back'));
    await tester.pumpAndSettle();
    expect(_key('nav-quick-add'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('habits flow toggles days, builds streak, adds and deletes', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Habits');
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('4 day streak'), findsOneWidget);
    expect(find.text('Not done yet today'), findsOneWidget);

    await tester.tap(_key('habit-day-habit_exercise-2026-12-29'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 done'), findsOneWidget);
    expect(find.text('2 day streak'), findsWidgets);
    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.isHabitDone('habit_exercise', '2026-12-29'), isTrue);

    await tester.tap(_key('habits-add'));
    await tester.pumpAndSettle();
    await tester.tap(_key('habit-save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    await tester.enterText(_key('habit-name-field'), 'Meditate');
    await tester.tap(_key('habit-color-sunset'));
    await tester.pumpAndSettle();
    await tester.tap(_key('habit-save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    snapshot = await harness.demo.loadSnapshot();
    final Habit habit = snapshot.habits.firstWhere(
      (Habit h) => h.name == 'Meditate',
    );
    expect(habit.colorKey, 'sunset');
    expect(find.text('3 of 3 done'), findsNothing);
    expect(find.text('2 of 3 done'), findsOneWidget);

    await _scrollTo(tester, _key('habit-day-${habit.id}-2026-12-29'));
    await tester.tap(_key('habit-day-${habit.id}-2026-12-29'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 done'), findsOneWidget);

    await _scrollTo(tester, _key('habit-delete-${habit.id}'));
    await tester.tap(_key('habit-delete-${habit.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Meditate?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Deleted'), findsOneWidget);
    snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.habits.any((Habit h) => h.id == habit.id), isFalse);
    expect(
      snapshot.habitLogs.any((HabitLog l) => l.habitId == habit.id),
      isFalse,
    );

    await tester.tap(_key('habits-back'));
    await tester.pumpAndSettle();
    expect(_key('nav-quick-add'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('investments flow updates value, adds, and deletes holdings', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, _key('finance-shortcut-investments'));
    await tester.tap(_key('finance-shortcut-investments'));
    await tester.pumpAndSettle();
    expect(find.text('Investments'), findsOneWidget);
    expect(find.text('Portfolio value'), findsOneWidget);
    expect(find.text('IDR 8,030,000'), findsOneWidget);

    await _scrollTo(tester, _key('investment-update-inv_bbca'));
    await tester.tap(_key('investment-update-inv_bbca'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('investment-value-edit-field'), '4500000');
    await tester.tap(_key('investment-value-save'));
    await tester.pumpAndSettle();
    expect(find.text('Value updated'), findsOneWidget);
    await _jumpTop(tester);
    expect(find.text('IDR 8,180,000'), findsOneWidget);
    await tester.tap(_key('investments-add'));
    await tester.pumpAndSettle();
    await tester.tap(_key('investment-save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid amount.'), findsOneWidget);

    await tester.enterText(_key('investment-name-field'), 'SBN');
    await tester.tap(_key('investment-type-bond'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('investment-cost-field'), '1000000');
    await tester.enterText(_key('investment-value-field'), '1050000');
    await tester.tap(_key('investment-save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final Investment added = snapshot.investments.firstWhere(
      (Investment i) => i.name == 'SBN',
    );
    expect(added.type, investmentTypeBond);
    expect(added.costMinor, 100000000);
    expect(added.valueMinor, 105000000);
    expect(totalPortfolioValueMinor(snapshot.investments), 923000000);

    await _scrollTo(tester, _key('investment-delete-${added.id}'));
    await tester.tap(_key('investment-delete-${added.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Delete SBN?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Deleted'), findsOneWidget);
    expect((await harness.demo.loadSnapshot()).investments.length, 3);

    await tester.tap(_key('investments-back'));
    await tester.pumpAndSettle();
    expect(find.text('Finance'), findsWidgets);
    await _drainTimers(tester);
  });

  testWidgets('trading flow closes an open trade and adds a short trade', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Trading journal');
    expect(find.text('Trading journal'), findsOneWidget);
    expect(find.text('Realized P&L'), findsOneWidget);
    Finder inSummary(String text) =>
        find.descendant(of: _key('trading-summary'), matching: find.text(text));
    expect(inSummary('+IDR 335,000'), findsOneWidget);
    expect(find.text('TLKM'), findsOneWidget);
    expect(find.text('BBCA'), findsOneWidget);

    await tester.tap(_key('trade-close-trade_tlkm'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('trade-exit-field'), '4000');
    await tester.pumpAndSettle();
    expect(find.text('+IDR 30,000'), findsOneWidget);
    await tester.tap(_key('trade-close-save'));
    await tester.pumpAndSettle();
    expect(find.text('Trade closed'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final Trade closed = snapshot.trades.firstWhere(
      (Trade t) => t.id == 'trade_tlkm',
    );
    expect(closed.exitPriceMinor, 400000);
    expect(tradePnlOf(closed), 3000000);
    expect(realizedTradePnlMinor(snapshot.trades), 36500000);
    expect(inSummary('+IDR 365,000'), findsOneWidget);
    expect(find.text('Closed'), findsWidgets);

    await _jumpTop(tester);
    await tester.tap(_key('trading-add'));
    await tester.pumpAndSettle();
    await tester.tap(_key('trade-save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a symbol.'), findsOneWidget);
    expect(find.text('Quantity must be greater than zero.'), findsOneWidget);
    expect(find.text('Enter a valid price.'), findsOneWidget);

    await tester.enterText(_key('trade-symbol-field'), 'aapl');
    await tester.tap(_key('trade-direction-short'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('trade-qty-field'), '5');
    await tester.enterText(_key('trade-entry-field'), '200000');
    await tester.enterText(_key('trade-fee-field'), '1000');
    await tester.tap(_key('trade-save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    snapshot = await harness.demo.loadSnapshot();
    final Trade added = snapshot.trades.firstWhere(
      (Trade t) => t.symbol == 'AAPL',
    );
    expect(added.direction, tradeDirectionShort);
    expect(added.quantity, 5);
    expect(added.exitPriceMinor, isNull);

    await _scrollTo(tester, _key('trade-delete-${added.id}'));
    await tester.tap(_key('trade-delete-${added.id}'));
    await tester.pumpAndSettle();
    expect(find.text('Delete AAPL?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Deleted'), findsOneWidget);
    expect((await harness.demo.loadSnapshot()).trades.length, 2);

    await tester.tap(_key('trading-back'));
    await tester.pumpAndSettle();
    expect(_key('nav-quick-add'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('privacy mode masks amounts on all planning screens', (
    WidgetTester tester,
  ) async {
    await pumpOrrery(tester, initialPrefs: _appearance(privacy: true));
    await onboardDemo(tester);

    await _openQuickFeature(tester, 'Savings');
    expect(find.text('IDR 4,750,000'), findsNothing);
    expect(find.text('IDR 3,500,000'), findsNothing);
    expect(find.text('Rp••••••'), findsWidgets);
    await tester.tap(_key('savings-back'));
    await tester.pumpAndSettle();

    await _openQuickFeature(tester, 'Debt');
    expect(find.text('IDR 4,500,000'), findsNothing);
    expect(find.text('IDR 300,000'), findsNothing);
    expect(find.text('Rp••••••'), findsWidgets);
    await tester.tap(_key('debts-back'));
    await tester.pumpAndSettle();

    await _openQuickFeature(tester, 'Investment');
    expect(find.text('IDR 8,030,000'), findsNothing);
    expect(find.text('IDR 4,350,000'), findsNothing);
    expect(find.text('Rp••••••'), findsWidgets);
    await tester.tap(_key('investments-back'));
    await tester.pumpAndSettle();

    await _openQuickFeature(tester, 'Trading journal');
    expect(find.text('+IDR 335,000'), findsNothing);
    expect(find.text('Amount hidden'), findsWidgets);
    expect(find.text('Rp••••••'), findsWidgets);
    await tester.tap(_key('trading-back'));
    await tester.pumpAndSettle();
    await _drainTimers(tester);
  });

  testWidgets('planning screens fit a 320-wide screen at 2× text', (
    WidgetTester tester,
  ) async {
    await pumpOrrery(
      tester,
      size: const Size(320, 640),
      initialPrefs: _appearance(textScale: 'huge', reducedMotion: true),
    );
    await onboardDemo(tester);

    for (final String feature in <String>[
      'Savings',
      'Debt',
      'Habits',
      'Investment',
      'Trading journal',
    ]) {
      await _openQuickFeature(tester, feature);
      expect(tester.takeException(), isNull, reason: '$feature overflowed');
      final Finder list = find.byType(ListView).first;
      for (int i = 0; i < 6; i++) {
        await tester.drag(list, const Offset(0, -360));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '$feature overflowed while scrolling',
        );
      }
      await _jumpTop(tester);
      final Finder back = switch (feature) {
        'Savings' => _key('savings-back'),
        'Debt' => _key('debts-back'),
        'Habits' => _key('habits-back'),
        'Investment' => _key('investments-back'),
        _ => _key('trading-back'),
      };
      await tester.ensureVisible(back);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$feature back failed');
    }
    await _drainTimers(tester);
  });
}
