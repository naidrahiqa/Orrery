import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/features/focus/domain/focus_math.dart';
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

Future<void> _openQuickFeature(WidgetTester tester, String label) async {
  await tester.tap(_key('nav-quick-add'));
  await tester.pumpAndSettle();
  final Finder target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder target) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _confirmDelete(WidgetTester tester) async {
  await tester.tap(find.text('Delete'));
  await tester.pumpAndSettle();
}

Future<void> _scrollThrough(WidgetTester tester) async {
  final Finder scroll = find.byType(Scrollable).first;
  for (int i = 0; i < 6; i++) {
    await tester.drag(scroll, const Offset(0, -480));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('budget flow edits limits, warns, and deletes a budget', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');

    expect(find.text('Budget'), findsOneWidget);
    expect(_key('budget-summary'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('IDR 1,480,000'), findsOneWidget);

    // Month navigation to an empty month and back.
    await tester.tap(_key('budget-prev-month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(_key('budget-empty'), findsOneWidget);
    await tester.tap(_key('budget-next-month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(_key('budget-summary'), findsOneWidget);

    // Category breakdown shows seeded allocations and spending.
    await _scrollTo(tester, _key('budget-category-cat_food'));
    expect(
      find.descendant(
        of: _key('budget-category-cat_food'),
        matching: find.text('Food'),
      ),
      findsOneWidget,
    );
    await _jumpTop(tester);

    await tester.tap(_key('budget-edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit budget'), findsOneWidget);
    expect(find.text('Warnings'), findsOneWidget);

    // Allocations above the total are rejected inline.
    await tester.enterText(_key('budget-total-field'), '4000000');
    await _tapVisible(tester, _key('budget-editor-save'));
    expect(
      find.text('Category limits can’t exceed the total budget.'),
      findsOneWidget,
    );

    await tester.enterText(_key('budget-total-field'), '6000000');
    await tester.enterText(_key('budget-cat-cat_food'), '2000000');
    final Finder warn80 = find.descendant(
      of: _key('budget-warn-80'),
      matching: find.byType(Switch),
    );
    await tester.ensureVisible(warn80);
    await tester.pumpAndSettle();
    await tester.tap(warn80);
    await tester.pumpAndSettle();
    await _tapVisible(tester, _key('budget-editor-save'));
    expect(find.text('Budget saved'), findsOneWidget);
    expect(find.text('IDR 2,480,000'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final MonthlyBudget budget = snapshot.monthlyBudgets.single;
    expect(budget.totalLimitMinor, 600000000);
    expect(budget.warnAt80, isFalse);
    expect(budget.warnAtLimit, isTrue);
    expect(
      snapshot.budgetAllocations
          .firstWhere(
            (BudgetAllocation a) =>
                a.month == '2026-12' && a.category == 'cat_food',
          )
          .limitMinor,
      200000000,
    );

    // Delete the budget and return to the shell.
    await tester.tap(_key('budget-edit'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, _key('budget-editor-delete'));
    expect(find.text('Delete December 2026?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Budget deleted'), findsOneWidget);
    expect(_key('budget-empty'), findsOneWidget);
    snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.monthlyBudgets, isEmpty);
    expect(snapshot.budgetAllocations, isEmpty);

    await tester.tap(_key('budget-back'));
    await tester.pumpAndSettle();
    expect(_key('nav-quick-add'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('bills flow adds, edits, pays, and deletes a bill', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');
    await tester.tap(_key('budget-open-bills'));
    await tester.pumpAndSettle();

    expect(find.text('Bills'), findsOneWidget);
    expect(_key('bills-summary'), findsOneWidget);
    expect(find.text('IDR 500,000'), findsOneWidget);

    // Add validation and creation.
    await tester.tap(_key('bills-add'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, _key('bill-save'));
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid amount.'), findsOneWidget);
    expect(find.text('Choose a day between 1 and 31.'), findsOneWidget);

    await tester.enterText(_key('bill-name-field'), 'Spotify');
    await tester.enterText(_key('bill-amount-field'), '54000');
    await tester.enterText(_key('bill-day-field'), '15');
    await _tapVisible(tester, _key('bill-save'));
    expect(find.text('Bill saved'), findsOneWidget);
    expect(find.text('Spotify'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final Bill added = snapshot.bills.firstWhere(
      (Bill b) => b.name == 'Spotify',
    );
    expect(added.amountMinor, 5400000);
    expect(added.dueDay, 15);
    expect(added.walletId, isNull);
    expect(added.reminderDays, 2);

    // Edit the bill amount.
    await _scrollTo(tester, _key('bill-edit-${added.id}'));
    await _tapVisible(tester, _key('bill-edit-${added.id}'));
    await tester.enterText(_key('bill-amount-field'), '60000');
    await _tapVisible(tester, _key('bill-save'));
    snapshot = await harness.demo.loadSnapshot();
    expect(
      snapshot.bills.firstWhere((Bill b) => b.id == added.id).amountMinor,
      6000000,
    );

    // Pay the overdue internet bill from its default wallet.
    await _jumpTop(tester);
    await _scrollTo(tester, _key('bill-pay-bill_internet'));
    final int bcaBefore = snapshot.balanceOfWallet('w_bca');
    await _tapVisible(tester, _key('bill-pay-bill_internet'));
    expect(find.text('Record payment?'), findsOneWidget);
    expect(find.text('IDR 350,000'), findsWidgets);
    await _tapVisible(tester, _key('bill-pay-confirm'));
    expect(find.text('Payment recorded'), findsOneWidget);

    snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.billPayments.length, 2);
    expect(snapshot.balanceOfWallet('w_bca'), bcaBefore - 35000000);
    final Entry payment = snapshot.entries.firstWhere(
      (Entry e) => e.source == 'bill:bill_internet:2026-12',
    );
    expect(payment.category, 'cat_bills');
    expect(payment.kind, kindExpense);
    expect(payment.amountMinor, 35000000);
    expect(payment.walletId, 'w_bca');
    expect(find.text('IDR 150,000'), findsWidgets);

    // Delete the added bill after scrolling to its card.
    await _scrollTo(tester, _key('bill-delete-${added.id}'));
    await _tapVisible(tester, _key('bill-delete-${added.id}'));
    expect(find.text('Delete Spotify?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Bill deleted'), findsOneWidget);
    snapshot = await harness.demo.loadSnapshot();
    expect(snapshot.bills.any((Bill b) => b.id == added.id), isFalse);

    await tester.tap(_key('bills-back'));
    await tester.pumpAndSettle();
    expect(_key('budget-summary'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets('wishlist flow adds, simulates, and purchases an item', (
    WidgetTester tester,
  ) async {
    final Harness harness = await pumpOrrery(tester);
    await onboardDemo(tester);
    await _openQuickFeature(tester, 'Budget');
    await tester.tap(_key('budget-open-wishlist'));
    await tester.pumpAndSettle();

    expect(find.text('Wishlist'), findsOneWidget);
    expect(_key('wishlist-summary'), findsOneWidget);
    expect(find.text('IDR 1,480,000'), findsOneWidget);
    expect(find.text('Running shoes'), findsOneWidget);
    expect(find.text('Headphones'), findsOneWidget);

    // Add item validation and creation.
    await tester.tap(_key('wishlist-add'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, _key('wishlist-save'));
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a valid price.'), findsOneWidget);
    await tester.enterText(_key('wishlist-name-field'), 'Keyboard');
    await tester.enterText(_key('wishlist-price-field'), '1200000');
    await _tapVisible(tester, _key('wishlist-save'));
    expect(find.text('Item saved'), findsOneWidget);
    expect(find.text('Keyboard'), findsOneWidget);

    LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
    final WishlistItem keyboard = snapshot.wishlistItems.firstWhere(
      (WishlistItem i) => i.name == 'Keyboard',
    );
    expect(keyboard.priceMinor, 120000000);

    // Simulate purchase of the seeded shoes and record it.
    await _scrollTo(tester, _key('wishlist-simulate-wish_shoes'));
    await _tapVisible(tester, _key('wishlist-simulate-wish_shoes'));
    expect(find.text('Purchase simulation'), findsWidgets);
    expect(find.text('IDR 1,480,000'), findsWidgets);
    expect(find.text('IDR 830,000'), findsOneWidget);
    expect(
      find.text(
        'If bought today, about IDR 415,000 per day is left for the next 2 days.',
      ),
      findsOneWidget,
    );
    final int bcaBefore = snapshot.balanceOfWallet('w_bca');
    await _tapVisible(tester, _key('wishlist-wallet-w_bca'));
    await _tapVisible(tester, _key('wishlist-record-purchase'));
    expect(find.text('Purchase recorded'), findsOneWidget);

    snapshot = await harness.demo.loadSnapshot();
    expect(
      snapshot.wishlistItems
          .firstWhere((WishlistItem i) => i.id == 'wish_shoes')
          .archived,
      isTrue,
    );
    expect(snapshot.balanceOfWallet('w_bca'), bcaBefore - 65000000);
    final Entry bought = snapshot.entries.firstWhere(
      (Entry e) => e.source == 'wishlist:wish_shoes',
    );
    expect(bought.category, 'cat_shopping');
    expect(bought.amountMinor, 65000000);
    expect(find.text('Running shoes'), findsNothing);

    // Delete the added wishlist item.
    await _jumpTop(tester);
    await _scrollTo(tester, _key('wishlist-delete-${keyboard.id}'));
    await _tapVisible(tester, _key('wishlist-delete-${keyboard.id}'));
    expect(find.text('Delete Keyboard?'), findsOneWidget);
    await _confirmDelete(tester);
    expect(find.text('Item deleted'), findsOneWidget);
    snapshot = await harness.demo.loadSnapshot();
    expect(
      snapshot.wishlistItems.any((WishlistItem i) => i.id == keyboard.id),
      isFalse,
    );

    await tester.tap(_key('wishlist-back'));
    await tester.pumpAndSettle();
    expect(_key('budget-summary'), findsOneWidget);
    await _drainTimers(tester);
  });

  testWidgets(
    'focus flow starts, pauses, ends early, completes, and shows stats',
    (WidgetTester tester) async {
      final Harness harness = await pumpOrrery(tester);
      await onboardDemo(tester);
      await _openQuickFeature(tester, 'Focus');

      expect(find.text('Ready to focus'), findsWidgets);
      expect(_key('focus-activity-field'), findsOneWidget);
      expect(find.text('Concept presentation'), findsOneWidget);
      expect(find.text('25 min'), findsWidgets);

      // Empty activity is rejected without writing a session.
      await _tapVisible(tester, _key('focus-start'));
      expect(find.text('Enter an activity first.'), findsOneWidget);
      expect((await harness.demo.loadSnapshot()).focusSessions.length, 6);

      await tester.ensureVisible(_key('focus-activity-field'));
      await tester.pumpAndSettle();
      await tester.enterText(_key('focus-activity-field'), 'Deep work');
      await _tapVisible(tester, _key('focus-duration-15'));
      await _tapVisible(tester, _key('focus-start'));
      expect(find.text('Focus session'), findsOneWidget);
      expect(find.text('Deep work'), findsOneWidget);
      expect(find.text('15:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('14:58'), findsOneWidget);

      // Pause freezes the countdown; resume continues it.
      await _tapVisible(tester, _key('focus-pause'));
      expect(find.text('Paused'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('14:58'), findsOneWidget);
      await _tapVisible(tester, _key('focus-resume'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('14:57'), findsOneWidget);

      // Finish early keeps focused time and logs an interrupted session.
      await _tapVisible(tester, _key('focus-finish'));
      expect(find.text('End session early?'), findsOneWidget);
      await _tapVisible(tester, _key('focus-end-confirm'));
      await tester.pumpAndSettle();
      expect(_key('focus-completed'), findsOneWidget);
      expect(find.text('Session interrupted'), findsWidgets);
      LedgerSnapshot snapshot = await harness.demo.loadSnapshot();
      expect(snapshot.focusSessions.length, 7);
      final FocusSession early = snapshot.focusSessions.firstWhere(
        (FocusSession s) => s.title == 'Deep work',
      );
      expect(early.status, focusStatusEndedEarly);
      expect(early.plannedMinutes, 15);
      expect(early.focusedSeconds, 3);
      expect(early.iconKey, 'timer');

      // Run a full 15 minute session through to the break and completion.
      await _tapVisible(tester, _key('focus-next-session'));
      expect(find.text('Ready to focus'), findsWidgets);
      await _tapVisible(tester, _key('focus-start'));
      expect(find.text('15:00'), findsOneWidget);
      await tester.pump(const Duration(minutes: 15));
      await tester.pumpAndSettle();
      expect(_key('focus-break'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      snapshot = await harness.demo.loadSnapshot();
      expect(snapshot.focusSessions.length, 8);
      final FocusSession completed = snapshot.focusSessions
          .where((FocusSession s) => s.status == focusStatusCompleted)
          .first;
      expect(completed.focusedSeconds, 900);
      expect(completed.plannedMinutes, 15);

      await _tapVisible(tester, _key('focus-skip-break'));
      expect(_key('focus-completed'), findsOneWidget);
      expect(find.text('Session complete'), findsWidgets);

      // History groups sessions and links to statistics.
      await _tapVisible(tester, _key('focus-completed-history'));
      expect(find.text('Focus history'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Deep work'), findsNWidgets(2));
      await _scrollTo(tester, _key('focus-history-open-stats'));
      await _tapVisible(tester, _key('focus-history-open-stats'));
      expect(find.text('Focus statistics'), findsOneWidget);
      expect(_key('focus-stats-summary'), findsOneWidget);
      expect(_key('focus-stats-chart'), findsOneWidget);
      expect(find.text('265 minutes'), findsWidgets);

      final LedgerSnapshot stats = await harness.demo.loadSnapshot();
      expect(focusTotalMinutes(stats.focusSessions), 265);
      expect(focusAverageMinutes(stats.focusSessions), 33);
      await _drainTimers(tester);
    },
  );

  testWidgets(
    'phase seven planning screens support 2x text on a narrow phone',
    (WidgetTester tester) async {
      await pumpOrrery(
        tester,
        size: const Size(320, 640),
        initialPrefs: <String, Object>{
          'appearance_v4': jsonEncode(<String, Object?>{
            'theme': 'solar',
            'accent': 'violet',
            'locale': 'english',
            'reducedMotion': true,
            'textScale': 'huge',
            'haptics': 'full',
            'dynamicColor': false,
          }),
        },
      );
      await onboardDemo(tester);

      await _openQuickFeature(tester, 'Budget');
      expect(_key('budget-summary'), findsOneWidget);
      await tester.tap(_key('budget-edit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit budget'), findsOneWidget);
      await _tapVisible(tester, find.text('Cancel'));
      await _scrollThrough(tester);
      await _jumpTop(tester);
      await _scrollTo(tester, _key('budget-open-bills'));
      await _tapVisible(tester, _key('budget-open-bills'));
      expect(find.text('Bills'), findsOneWidget);
      await tester.tap(_key('bills-add'));
      await tester.pumpAndSettle();
      expect(find.text('New bill'), findsOneWidget);
      await _tapVisible(tester, find.text('Cancel'));
      await _scrollThrough(tester);
      await tester.tap(_key('bills-back'));
      await tester.pumpAndSettle();
      await _jumpTop(tester);
      expect(_key('budget-summary'), findsOneWidget);

      await _scrollTo(tester, _key('budget-open-wishlist'));
      await _tapVisible(tester, _key('budget-open-wishlist'));
      expect(find.text('Wishlist'), findsOneWidget);
      await tester.tap(_key('wishlist-add'));
      await tester.pumpAndSettle();
      expect(find.text('Add item'), findsOneWidget);
      await _tapVisible(tester, find.text('Cancel'));
      await _scrollThrough(tester);
      await tester.tap(_key('wishlist-back'));
      await tester.pumpAndSettle();
      await tester.tap(_key('budget-back'));
      await tester.pumpAndSettle();

      await _openQuickFeature(tester, 'Focus');
      expect(find.text('Ready to focus'), findsWidgets);
      await _scrollThrough(tester);
      await _jumpTop(tester);
      await _scrollTo(tester, _key('focus-activity-field'));
      await tester.enterText(_key('focus-activity-field'), 'Deep work');
      await _scrollTo(tester, _key('focus-start'));
      await _tapVisible(tester, _key('focus-start'));
      expect(_key('focus-running'), findsOneWidget);
      await _tapVisible(tester, _key('focus-pause'));
      expect(find.text('Paused'), findsOneWidget);
      await _tapVisible(tester, _key('focus-finish'));
      expect(find.text('End session early?'), findsOneWidget);
      await _tapVisible(tester, _key('focus-end-confirm'));
      expect(find.text('Ready to focus'), findsWidgets);
      await _scrollThrough(tester);
      await _scrollTo(tester, _key('focus-open-history'));
      await _tapVisible(tester, _key('focus-open-history'));
      expect(find.text('Focus history'), findsOneWidget);
      await _scrollThrough(tester);
      await _scrollTo(tester, _key('focus-history-open-stats'));
      await _tapVisible(tester, _key('focus-history-open-stats'));
      expect(find.text('Focus statistics'), findsOneWidget);
      await _scrollThrough(tester);
      await _drainTimers(tester);
    },
  );
}
