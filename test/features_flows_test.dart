import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
  testWidgets('quick add type parses local text and prefills composer', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);

    // Text without an amount keeps the sheet open and explains the hint.
    await tester.tap(_key('nav-quick-add'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('quick-add-ai-field'), 'kopi saja');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'I couldn’t find an amount in that text. Add one, like “coffee 25k”.',
      ),
      findsOneWidget,
    );

    // A valid phrase opens the expense composer with amount, title and
    // category already filled in.
    await tester.enterText(_key('quick-add-ai-field'), 'kopi 25rb');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Record expense'), findsOneWidget);
    final TextField titleField = tester.widget<TextField>(
      _key('composer-title-field'),
    );
    expect(titleField.controller?.text, 'Kopi');
    expect(find.text('IDR 25,000'), findsOneWidget);

    await tester.tap(_key('composer-save'));
    await tester.pumpAndSettle();
    final LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final List<Entry> entries = snapshot.entries
        .where((Entry e) => e.title == 'Kopi' && e.voidedAt == null)
        .toList();
    expect(entries.length, 1);
    expect(entries.single.amountMinor, 2500000);
    expect(entries.single.category, 'cat_food');
    expect(entries.single.kind, kindExpense);
    expect(snapshot.spentOn(harness.now), 8300000);
    await _drainTimers(tester);
  });

  testWidgets('quick add transfer records paired legs and undo restores', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    final LedgerSnapshot before = await harness.demo.loadSnapshot();
    final ({int incomeMinor, int expenseMinor}) totalsBefore = monthTotalsMinor(
      before.entries,
      harness.now,
    );
    final String fromId = before.wallets[0].id;
    final String toId = before.wallets[1].id;
    final int fromBefore = before.balanceOfWallet(fromId);
    final int toBefore = before.balanceOfWallet(toId);

    await tester.tap(_key('nav-quick-add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);

    // Overdraft shows an inline error and writes nothing.
    for (final String digit in '99999999'.split('')) {
      await tester.tap(_key('keypad-$digit'));
      await tester.pump();
    }
    await tester.tap(_key('transfer-save'));
    await tester.pumpAndSettle();
    expect(
      find.text('The source wallet doesn’t have enough balance.'),
      findsOneWidget,
    );
    LedgerSnapshot failed = await harness.demo.loadSnapshot();
    expect(failed.entries.length, before.entries.length);

    for (int i = 0; i < 8; i++) {
      await tester.tap(_key('keypad-delete'));
      await tester.pump();
    }
    for (final String digit in <String>['5', '0', '0', '0', '0']) {
      await tester.tap(_key('keypad-$digit'));
      await tester.pump();
    }
    await tester.tap(_key('transfer-save'));
    await tester.pumpAndSettle();
    expect(find.text('Transfer saved'), findsOneWidget);

    LedgerSnapshot after = await harness.demo.loadSnapshot();
    expect(after.entries.length, before.entries.length + 2);
    expect(after.totalBalanceMinor, before.totalBalanceMinor);
    expect(after.balanceOfWallet(fromId), fromBefore - 5000000);
    expect(after.balanceOfWallet(toId), toBefore + 5000000);
    final ({int incomeMinor, int expenseMinor}) totalsAfter = monthTotalsMinor(
      after.entries,
      harness.now,
    );
    expect(totalsAfter.incomeMinor, totalsBefore.incomeMinor);
    expect(totalsAfter.expenseMinor, totalsBefore.expenseMinor);
    expect(after.spentOn(harness.now), before.spentOn(harness.now));
    final List<Entry> legs = after.entries
        .where((Entry entry) => isTransferSource(entry.source))
        .toList();
    expect(legs.length, 2);
    expect(legs.map((Entry e) => e.kind).toSet(), <String>{
      kindTransferOut,
      kindTransferIn,
    });
    expect(legs.map((Entry e) => e.source).toSet().length, 1);

    // Undo from the snackbar voids both legs and restores balances.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    after = await harness.demo.loadSnapshot();
    expect(after.balanceOfWallet(fromId), fromBefore);
    expect(after.balanceOfWallet(toId), toBefore);
    expect(
      after.entries
          .where((Entry entry) => isTransferSource(entry.source))
          .every((Entry entry) => entry.voidedAt != null),
      isTrue,
    );
    await _drainTimers(tester);
  });

  testWidgets('finance shortcuts open statistics and transfer screens', (
    WidgetTester tester,
  ) async {
    await pumpOrrery(tester);
    await onboardDemo(tester);
    await tester.tap(_key('nav-finance'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, _key('finance-shortcut-statistics'));
    await tester.tap(_key('finance-shortcut-statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Net this month'), findsOneWidget);
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('Daily spending'), findsOneWidget);
    expect(_key('statistics-category-cat_food'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);

    // Previous month is empty and shows the friendly empty message.
    await tester.tap(_key('statistics-period-prev'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('No spending recorded this month yet.'), findsOneWidget);
    await tester.tap(_key('statistics-period-next'));
    await tester.pumpAndSettle();

    await tester.tap(_key('statistics-back'));
    await tester.pumpAndSettle();
    await _jumpTop(tester);
    await _scrollTo(tester, _key('finance-shortcut-transfer'));
    await tester.tap(_key('finance-shortcut-transfer'));
    await tester.pumpAndSettle();
    expect(find.text('From'), findsOneWidget);
    expect(find.text('To'), findsOneWidget);
    expect(_key('transfer-save'), findsOneWidget);
    await tester.tap(_key('transfer-back'));
    await tester.pumpAndSettle();
    expect(find.text('Finance'), findsWidgets);
    await _drainTimers(tester);
  });
}
