import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/core/formatting/dates.dart';
import 'package:orrery_v4/features/budget/domain/budget_math.dart';
import 'package:orrery_v4/features/focus/domain/focus_math.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_exceptions.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';

int rp(int whole) => whole * 100;

Entry _entry({
  required String id,
  required String category,
  required int amountMinor,
  String kind = kindExpense,
  String day = '2026-12-10',
  DateTime? voidedAt,
}) {
  return Entry(
    id: id,
    walletId: 'w_cash',
    title: id,
    category: category,
    amountMinor: amountMinor,
    kind: kind,
    day: day,
    occurredAt: DateTime(2026, 12, 10, 9, 0),
    note: '',
    source: '',
    voidedAt: voidedAt,
    createdAt: DateTime(2026, 12, 10, 9, 0),
  );
}

Bill _bill({
  required String id,
  required int amountMinor,
  int dueDay = 15,
  bool archived = false,
  String? walletId = 'w_bca',
}) {
  return Bill(
    id: id,
    name: id,
    amountMinor: amountMinor,
    dueDay: dueDay,
    repeatRule: billRepeatMonthly,
    walletId: walletId,
    reminderDays: 2,
    iconKey: 'receipt',
    archived: archived,
    createdAt: DateTime(2026, 12, 1, 8, 0),
  );
}

BillPayment _payment({
  required String id,
  required String billId,
  required String month,
  required int amountMinor,
}) {
  return BillPayment(
    id: id,
    billId: billId,
    month: month,
    entryId: null,
    amountMinor: amountMinor,
    paidAt: DateTime(2026, 12, 5, 10, 0),
  );
}

void main() {
  final DateTime now = DateTime(2026, 12, 29, 12, 0);
  late LedgerRepository repo;

  setUp(() {
    repo = LedgerRepository.memory(clock: () => now);
  });

  tearDown(() async {
    await repo.close();
  });

  group('seed data', () {
    test(
      'seedDemo includes budget, bills, wishlist, and focus sample',
      () async {
        await repo.seedDemo();
        final LedgerSnapshot snapshot = await repo.loadSnapshot();

        final MonthlyBudget budget = snapshot.monthlyBudgets.single;
        expect(budget.month, '2026-12');
        expect(budget.totalLimitMinor, rp(5000000));
        expect(budget.warnAt80, isTrue);
        expect(budget.warnAtLimit, isTrue);
        expect(allocationTotalMinor(snapshot.budgetAllocations), rp(5000000));
        expect(allocationLimitsOf(snapshot.budgetAllocations), <String, int>{
          'cat_bills': rp(1600000),
          'cat_food': rp(1400000),
          'cat_home': rp(1000000),
          'cat_transport': rp(1000000),
        });

        expect(budgetTotalSpentMinor(snapshot.entries, '2026-12'), rp(3520000));
        expect(
          budgetAvailableMinor(
            totalLimitMinor: budget.totalLimitMinor,
            spentMinor: rp(3520000),
          ),
          rp(1480000),
        );
        final Map<String, int> spentByCategory = budgetSpentByCategory(
          snapshot.entries,
          '2026-12',
        );
        expect(
          spentByCategory.values.fold<int>(0, (int a, int b) => a + b),
          rp(3520000),
        );

        expect(activeBills(snapshot.bills).length, 3);
        final List<BillPayment> payments = snapshot.billPayments;
        expect(payments.single.billId, 'bill_rent');
        expect(payments.single.entryId, 'e_rent');
        expect(
          billPaidTotalMinor(
            bills: snapshot.bills,
            month: '2026-12',
            payments: payments,
          ),
          rp(1000000),
        );
        expect(
          billUnpaidTotalMinor(
            bills: snapshot.bills,
            month: '2026-12',
            payments: payments,
          ),
          rp(500000),
        );
        expect(
          billsForMonth(
            bills: snapshot.bills,
            month: now,
            payments: payments,
          ).map((Bill b) => b.id),
          <String>['bill_internet', 'bill_electricity'],
        );
        expect(
          billBudgetLimitMinor(
            allocations: snapshot.budgetAllocations,
            month: '2026-12',
            bills: snapshot.bills,
            payments: payments,
          ),
          rp(1600000),
        );

        expect(
          snapshot.wishlistItems.where((WishlistItem i) => !i.archived).length,
          2,
        );
        expect(snapshot.focusSessions.length, 6);
        expect(focusTotalMinutes(snapshot.focusSessions), 250);
        final groups = groupFocusSessions(snapshot.focusSessions, now);
        expect(groups.today.length, 1);
        expect(groups.yesterday.length, 2);
        expect(groups.older.length, 3);
        expect(focusWeekDays(now).length, 7);
        expect(focusWeekDays(now).first, DateTime(2026, 12, 23));
        expect(focusWeekDays(now).last, DateTime(2026, 12, 29));
        expect(focusMinutesOnDay(snapshot.focusSessions, dayKey(now)), 25);

        // Ledger seed totals stay untouched.
        expect(snapshot.totalBalanceMinor, rp(12480000));
        expect(
          monthTotalsMinor(snapshot.entries, now).expenseMinor,
          rp(3520000),
        );
      },
    );

    test(
      'seedLocal clears budget, bills, wishlist, and focus tables',
      () async {
        await repo.seedDemo();
        await repo.seedLocal();
        final LedgerSnapshot snapshot = await repo.loadSnapshot();
        expect(snapshot.monthlyBudgets, isEmpty);
        expect(snapshot.budgetAllocations, isEmpty);
        expect(snapshot.bills, isEmpty);
        expect(snapshot.billPayments, isEmpty);
        expect(snapshot.wishlistItems, isEmpty);
        expect(snapshot.focusSessions, isEmpty);
      },
    );
  });

  group('monthly budgets', () {
    test(
      'save validates, replaces allocations, and delete removes all',
      () async {
        await repo.seedLocal();
        await expectLater(
          repo.saveMonthlyBudget(
            month: '2026-13',
            totalLimitMinor: rp(1000000),
            allocations: <String, int>{},
          ),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.saveMonthlyBudget(
            month: '2026-12',
            totalLimitMinor: 0,
            allocations: <String, int>{},
          ),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.saveMonthlyBudget(
            month: '2026-12',
            totalLimitMinor: rp(1000000),
            allocations: <String, int>{'cat_unknown': rp(100000)},
          ),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.saveMonthlyBudget(
            month: '2026-12',
            totalLimitMinor: rp(1000000),
            allocations: <String, int>{
              'cat_food': rp(700000),
              'cat_home': rp(400000),
            },
          ),
          throwsA(isA<InvalidLedgerInputException>()),
        );

        await repo.saveMonthlyBudget(
          month: '2026-12',
          totalLimitMinor: rp(3000000),
          allocations: <String, int>{
            'cat_food': rp(1200000),
            'cat_home': rp(800000),
            'cat_bills': 0,
          },
          warnAt80: false,
        );
        LedgerSnapshot snapshot = await repo.loadSnapshot();
        expect(snapshot.monthlyBudgets.single.totalLimitMinor, rp(3000000));
        expect(snapshot.monthlyBudgets.single.warnAt80, isFalse);
        expect(snapshot.monthlyBudgets.single.warnAtLimit, isTrue);
        expect(snapshot.budgetAllocations.length, 2);
        expect(allocationTotalMinor(snapshot.budgetAllocations), rp(2000000));

        await repo.saveMonthlyBudget(
          month: '2026-12',
          totalLimitMinor: rp(4000000),
          allocations: <String, int>{'cat_transport': rp(500000)},
        );
        snapshot = await repo.loadSnapshot();
        expect(snapshot.monthlyBudgets.single.totalLimitMinor, rp(4000000));
        expect(
          allocationsForMonth(
            snapshot.budgetAllocations,
            '2026-12',
          ).map((BudgetAllocation a) => a.category),
          <String>['cat_transport'],
        );

        await repo.deleteMonthlyBudget('2026-12');
        snapshot = await repo.loadSnapshot();
        expect(snapshot.monthlyBudgets, isEmpty);
        expect(snapshot.budgetAllocations, isEmpty);
        await expectLater(
          repo.deleteMonthlyBudget('bad'),
          throwsA(isA<InvalidLedgerInputException>()),
        );
      },
    );

    test('math calculates spend, health, and usage', () {
      final List<Entry> entries = <Entry>[
        _entry(id: 'a', category: 'cat_food', amountMinor: rp(80000)),
        _entry(id: 'b', category: 'cat_food', amountMinor: rp(20000)),
        _entry(id: 'c', category: 'cat_other', amountMinor: rp(50000)),
        _entry(
          id: 'void',
          category: 'cat_food',
          amountMinor: rp(999000),
          voidedAt: DateTime(2026, 12, 11),
        ),
        _entry(
          id: 'income',
          category: 'cat_food',
          amountMinor: rp(500000),
          kind: kindIncome,
        ),
        _entry(
          id: 'transfer',
          category: 'cat_transport',
          amountMinor: rp(100000),
          kind: kindTransferOut,
        ),
        _entry(
          id: 'nov',
          category: 'cat_food',
          amountMinor: rp(400000),
          day: '2026-11-30',
        ),
      ];
      final Map<String, int> byCategory = budgetSpentByCategory(
        entries,
        '2026-12',
      );
      expect(byCategory, <String, int>{
        'cat_food': rp(100000),
        'cat_other': rp(50000),
      });
      expect(budgetTotalSpentMinor(entries, '2026-12'), rp(150000));

      expect(
        budgetUsageRatio(spentMinor: rp(500000), limitMinor: rp(1000000)),
        0.5,
      );
      expect(
        budgetUsageRatio(spentMinor: rp(1500000), limitMinor: rp(1000000)),
        1,
      );
      expect(budgetUsageRatio(spentMinor: 0, limitMinor: rp(1000000)), 0);
      expect(
        budgetUsagePercent(spentMinor: rp(333000), limitMinor: rp(1000000)),
        33,
      );
      expect(
        budgetHealth(spentMinor: rp(799000), limitMinor: rp(1000000)),
        BudgetHealth.normal,
      );
      expect(
        budgetHealth(spentMinor: rp(800000), limitMinor: rp(1000000)),
        BudgetHealth.warning,
      );
      expect(
        budgetHealth(spentMinor: rp(1000000), limitMinor: rp(1000000)),
        BudgetHealth.reached,
      );
      expect(
        budgetHealth(spentMinor: rp(1000001), limitMinor: rp(1000000)),
        BudgetHealth.over,
      );
      expect(
        budgetHealth(spentMinor: rp(100), limitMinor: 0),
        BudgetHealth.normal,
      );
      expect(monthFromKey('2026-12'), DateTime(2026, 12));
      expect(isMonthKey('2026-12'), isTrue);
      expect(isMonthKey('2026-00'), isFalse);
    });
  });

  group('bills', () {
    test(
      'record payment writes ledger atomically and guards duplicates',
      () async {
        await repo.seedDemo();
        final LedgerSnapshot before = await repo.loadSnapshot();
        final int balanceBefore = before.balanceOfWallet('w_bca');
        final int expenseBefore = monthTotalsMinor(
          before.entries,
          now,
        ).expenseMinor;

        final String entryId = await repo.recordBillPayment(
          billId: 'bill_internet',
          month: '2026-12',
        );
        LedgerSnapshot after = await repo.loadSnapshot();
        final Entry entry = after.entries.firstWhere(
          (Entry e) => e.id == entryId,
        );
        expect(entry.category, 'cat_bills');
        expect(entry.kind, kindExpense);
        expect(entry.amountMinor, rp(350000));
        expect(entry.walletId, 'w_bca');
        expect(entry.source, 'bill:bill_internet:2026-12');
        expect(entry.title, '@seed:bill_internet');
        expect(after.balanceOfWallet('w_bca'), balanceBefore - rp(350000));
        expect(
          monthTotalsMinor(after.entries, now).expenseMinor,
          expenseBefore + rp(350000),
        );
        expect(
          isBillPaid('bill_internet', '2026-12', after.billPayments),
          isTrue,
        );
        expect(
          billUnpaidTotalMinor(
            bills: after.bills,
            month: '2026-12',
            payments: after.billPayments,
          ),
          rp(150000),
        );

        await expectLater(
          repo.recordBillPayment(billId: 'bill_internet', month: '2026-12'),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.voidEntry(entryId),
          throwsA(isA<LinkedEntryException>()),
        );
        final LedgerSnapshot unchanged = await repo.loadSnapshot();
        expect(unchanged.billPayments.length, 2);
        expect(unchanged.balanceOfWallet('w_bca'), balanceBefore - rp(350000));

        // Deleting the bill removes its schedule/payment link but keeps ledger.
        await repo.deleteBill('bill_internet');
        after = await repo.loadSnapshot();
        expect(after.bills.any((Bill b) => b.id == 'bill_internet'), isFalse);
        expect(after.billPayments.length, 1);
        expect(after.entries.any((Entry e) => e.id == entryId), isTrue);
        await expectLater(
          repo.deleteBill('bill_internet'),
          throwsA(isA<NotFoundLedgerException>()),
        );
      },
    );

    test(
      'add/update validates and payment supports override and funds',
      () async {
        await repo.seedDemo();
        await expectLater(
          repo.addBill(name: '  ', amountMinor: rp(10000), dueDay: 1),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.addBill(name: 'Netflix', amountMinor: 0, dueDay: 1),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.addBill(name: 'Netflix', amountMinor: rp(10000), dueDay: 32),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.addBill(
            name: 'Netflix',
            amountMinor: rp(10000),
            dueDay: 10,
            reminderDays: 31,
          ),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        await expectLater(
          repo.addBill(
            name: 'Netflix',
            amountMinor: rp(10000),
            dueDay: 10,
            walletId: 'missing',
          ),
          throwsA(isA<NotFoundLedgerException>()),
        );

        final String id = await repo.addBill(
          name: '  Netflix  ',
          amountMinor: rp(54000),
          dueDay: 10,
          reminderDays: 3,
          iconKey: 'receipt',
        );
        LedgerSnapshot snapshot = await repo.loadSnapshot();
        Bill bill = snapshot.bills.firstWhere((Bill b) => b.id == id);
        expect(bill.name, 'Netflix');
        expect(bill.amountMinor, rp(54000));
        expect(bill.reminderDays, 3);
        expect(bill.walletId, isNull);

        await expectLater(
          repo.recordBillPayment(billId: id, month: '2026-12'),
          throwsA(isA<InvalidLedgerInputException>()),
        );
        final String entryId = await repo.recordBillPayment(
          billId: id,
          month: '2026-12',
          walletIdOverride: 'w_dana',
        );
        snapshot = await repo.loadSnapshot();
        expect(
          snapshot.entries.firstWhere((Entry e) => e.id == entryId).walletId,
          'w_dana',
        );

        await repo.updateBill(
          billId: id,
          name: 'Netflix Family',
          amountMinor: rp(75000),
          dueDay: 12,
          walletId: 'w_cash',
          reminderDays: 1,
        );
        snapshot = await repo.loadSnapshot();
        bill = snapshot.bills.firstWhere((Bill b) => b.id == id);
        expect(bill.name, 'Netflix Family');
        expect(bill.amountMinor, rp(75000));
        expect(bill.dueDay, 12);
        expect(bill.walletId, 'w_cash');
        await expectLater(
          repo.updateBill(
            billId: 'missing',
            name: 'X',
            amountMinor: rp(1000),
            dueDay: 1,
          ),
          throwsA(isA<NotFoundLedgerException>()),
        );

        // Overdrawing the wallet rolls back the payment and entry.
        final String cashId = await repo.addBill(
          name: 'Big',
          amountMinor: rp(5000000),
          dueDay: 28,
          walletId: 'w_cash',
        );
        final int entriesBefore = (await repo.loadSnapshot()).entries.length;
        final int paymentsBefore =
            (await repo.loadSnapshot()).billPayments.length;
        await expectLater(
          repo.recordBillPayment(billId: cashId, month: '2026-12'),
          throwsA(isA<InsufficientFundsException>()),
        );
        snapshot = await repo.loadSnapshot();
        expect(snapshot.entries.length, entriesBefore);
        expect(snapshot.billPayments.length, paymentsBefore);
      },
    );

    test('math handles due dates, totals, and budget fallback', () {
      final Bill feb = _bill(id: 'feb', amountMinor: rp(50000), dueDay: 31);
      expect(billDueDate(feb, DateTime(2026, 2, 1)), DateTime(2026, 2, 28));
      expect(billDueDate(feb, DateTime(2028, 2, 1)), DateTime(2028, 2, 29));
      expect(billDueDate(feb, DateTime(2026, 4, 1)), DateTime(2026, 4, 30));

      final List<Bill> bills = <Bill>[
        _bill(id: 'a', amountMinor: rp(100000), dueDay: 20),
        _bill(id: 'b', amountMinor: rp(50000), dueDay: 5),
        _bill(
          id: 'archived',
          amountMinor: rp(900000),
          dueDay: 1,
          archived: true,
        ),
      ];
      final List<BillPayment> payments = <BillPayment>[
        _payment(
          id: 'p',
          billId: 'a',
          month: '2026-12',
          amountMinor: rp(100000),
        ),
      ];
      expect(activeBills(bills).map((Bill b) => b.id), <String>['b', 'a']);
      expect(
        billPaidTotalMinor(bills: bills, month: '2026-12', payments: payments),
        rp(100000),
      );
      expect(
        billUnpaidTotalMinor(
          bills: bills,
          month: '2026-12',
          payments: payments,
        ),
        rp(50000),
      );
      expect(billPaymentFor('a', '2026-12', payments)?.id, 'p');
      expect(
        billBudgetLimitMinor(
          allocations: const <BudgetAllocation>[],
          month: '2026-12',
          bills: bills,
          payments: payments,
        ),
        rp(150000),
      );
      expect(
        billBudgetLimitMinor(
          allocations: <BudgetAllocation>[
            BudgetAllocation(
              id: 'x',
              month: '2026-12',
              category: 'cat_bills',
              limitMinor: rp(400000),
            ),
          ],
          month: '2026-12',
          bills: bills,
          payments: payments,
        ),
        rp(400000),
      );
    });
  });

  group('wishlist', () {
    test('add/update/delete and purchase writes ledger expense', () async {
      await repo.seedDemo();
      await expectLater(
        repo.addWishlistItem(name: ' ', priceMinor: rp(1000)),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addWishlistItem(name: 'Watch', priceMinor: 0),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      final String id = await repo.addWishlistItem(
        name: '  Watch  ',
        priceMinor: rp(900000),
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      WishlistItem item = snapshot.wishlistItems.firstWhere(
        (WishlistItem i) => i.id == id,
      );
      expect(item.name, 'Watch');
      expect(item.priceMinor, rp(900000));
      expect(item.archived, isFalse);

      await repo.updateWishlistItem(
        itemId: id,
        name: 'Watch Pro',
        priceMinor: rp(1200000),
      );
      snapshot = await repo.loadSnapshot();
      item = snapshot.wishlistItems.firstWhere((WishlistItem i) => i.id == id);
      expect(item.name, 'Watch Pro');
      expect(item.priceMinor, rp(1200000));
      await expectLater(
        repo.updateWishlistItem(
          itemId: 'missing',
          name: 'X',
          priceMinor: rp(1),
        ),
        throwsA(isA<NotFoundLedgerException>()),
      );

      final String beforeWallet = 'w_bca';
      final int balanceBefore = snapshot.balanceOfWallet(beforeWallet);
      final int expenseBefore = monthTotalsMinor(
        snapshot.entries,
        now,
      ).expenseMinor;
      await repo.purchaseWishlistItem(itemId: 'wish_shoes', walletId: 'w_bca');
      snapshot = await repo.loadSnapshot();
      final WishlistItem shoes = snapshot.wishlistItems.firstWhere(
        (WishlistItem i) => i.id == 'wish_shoes',
      );
      expect(shoes.archived, isTrue);
      final Entry purchase = snapshot.entries.firstWhere(
        (Entry e) => e.source == 'wishlist:wish_shoes',
      );
      expect(purchase.category, 'cat_shopping');
      expect(purchase.amountMinor, rp(650000));
      expect(purchase.walletId, 'w_bca');
      expect(purchase.title, '@seed:wishlist_shoes');
      expect(
        snapshot.balanceOfWallet(beforeWallet),
        balanceBefore - rp(650000),
      );
      expect(
        monthTotalsMinor(snapshot.entries, now).expenseMinor,
        expenseBefore + rp(650000),
      );
      await expectLater(
        repo.purchaseWishlistItem(itemId: 'wish_shoes', walletId: 'w_bca'),
        throwsA(isA<NotFoundLedgerException>()),
      );

      final String bigId = await repo.addWishlistItem(
        name: 'Car',
        priceMinor: rp(50000000),
      );
      await expectLater(
        repo.purchaseWishlistItem(itemId: bigId, walletId: 'w_cash'),
        throwsA(isA<InsufficientFundsException>()),
      );
      await repo.deleteWishlistItem(bigId);
      await expectLater(
        repo.deleteWishlistItem(bigId),
        throwsA(isA<NotFoundLedgerException>()),
      );
      snapshot = await repo.loadSnapshot();
      expect(
        snapshot.wishlistItems.any((WishlistItem i) => i.id == bigId),
        isFalse,
      );
    });

    test('projection calculates after, days left, and per-day', () {
      final WishlistProjection projection = wishlistProjection(
        availableBeforeMinor: rp(1480000),
        priceMinor: rp(650000),
        today: DateTime(2026, 12, 29, 12, 0),
      );
      expect(projection.availableBeforeMinor, rp(1480000));
      expect(projection.availableAfterMinor, rp(830000));
      expect(projection.daysLeft, 2);
      expect(projection.perDayAfterMinor, rp(415000));

      final WishlistProjection lastDay = wishlistProjection(
        availableBeforeMinor: rp(100000),
        priceMinor: rp(150000),
        today: DateTime(2026, 12, 31, 8, 0),
      );
      expect(lastDay.daysLeft, 1);
      expect(lastDay.availableAfterMinor, rp(-50000));
      expect(lastDay.perDayAfterMinor, rp(-50000));
    });
  });

  group('focus sessions', () {
    test('add validates and delete removes a session', () async {
      await repo.seedLocal();
      final DateTime started = DateTime(2026, 12, 29, 9, 0);
      await expectLater(
        repo.addFocusSession(
          title: '  ',
          plannedMinutes: 25,
          focusedSeconds: 1500,
          status: focusStatusCompleted,
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 25)),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addFocusSession(
          title: 'Write',
          plannedMinutes: 0,
          focusedSeconds: 0,
          status: focusStatusCompleted,
          startedAt: started,
          endedAt: started,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addFocusSession(
          title: 'Write',
          plannedMinutes: 25,
          focusedSeconds: -1,
          status: focusStatusCompleted,
          startedAt: started,
          endedAt: started,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addFocusSession(
          title: 'Write',
          plannedMinutes: 25,
          focusedSeconds: 600,
          status: 'paused',
          startedAt: started,
          endedAt: started.add(const Duration(minutes: 10)),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addFocusSession(
          title: 'Write',
          plannedMinutes: 25,
          focusedSeconds: 600,
          status: focusStatusCompleted,
          startedAt: started,
          endedAt: started.subtract(const Duration(minutes: 1)),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );

      final String id = await repo.addFocusSession(
        title: '  Write spec  ',
        plannedMinutes: 25,
        focusedSeconds: 1100,
        status: focusStatusEndedEarly,
        startedAt: started,
        endedAt: started.add(const Duration(seconds: 1100)),
        iconKey: 'edit',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      final FocusSession session = snapshot.focusSessions.single;
      expect(session.id, id);
      expect(session.title, 'Write spec');
      expect(session.plannedMinutes, 25);
      expect(session.focusedSeconds, 1100);
      expect(session.status, focusStatusEndedEarly);
      expect(session.iconKey, 'edit');

      await repo.deleteFocusSession(id);
      expect((await repo.loadSnapshot()).focusSessions, isEmpty);
      await expectLater(
        repo.deleteFocusSession(id),
        throwsA(isA<NotFoundLedgerException>()),
      );
    });

    test('math totals, grouping, and validation', () {
      FocusSession session({
        required String id,
        required DateTime endedAt,
        required int seconds,
        int planned = 25,
        String status = focusStatusCompleted,
      }) {
        return FocusSession(
          id: id,
          title: id,
          plannedMinutes: planned,
          focusedSeconds: seconds,
          status: status,
          iconKey: 'timer',
          startedAt: endedAt.subtract(Duration(seconds: seconds)),
          endedAt: endedAt,
          createdAt: endedAt,
        );
      }

      final List<FocusSession> sessions = <FocusSession>[
        session(
          id: 'today',
          endedAt: DateTime(2026, 12, 29, 10, 0),
          seconds: 1500,
        ),
        session(
          id: 'yesterday',
          endedAt: DateTime(2026, 12, 28, 20, 0),
          seconds: 3000,
          planned: 50,
        ),
        session(
          id: 'older',
          endedAt: DateTime(2026, 12, 20, 8, 0),
          seconds: 900,
          planned: 15,
          status: focusStatusEndedEarly,
        ),
        session(
          id: 'zero',
          endedAt: DateTime(2026, 12, 29, 11, 0),
          seconds: 0,
          status: focusStatusEndedEarly,
        ),
      ];
      expect(focusTotalSeconds(sessions), 5400);
      expect(focusTotalMinutes(sessions), 90);
      expect(focusAverageMinutes(sessions), 30);
      expect(focusAverageMinutes(const <FocusSession>[]), 0);
      expect(focusSecondsByDay(sessions), <String, int>{
        '2026-12-29': 1500,
        '2026-12-28': 3000,
        '2026-12-20': 900,
      });
      expect(focusMinutesOnDay(sessions, '2026-12-29'), 25);
      expect(focusSessionsNewestFirst(sessions).first.id, 'zero');
      final groups = groupFocusSessions(sessions, now);
      expect(groups.today.length, 2);
      expect(groups.yesterday.length, 1);
      expect(groups.older.length, 1);

      validateFocusSession(
        title: 'Read',
        plannedMinutes: 25,
        focusedSeconds: 0,
      );
      expect(
        () => validateFocusSession(
          title: 'Read',
          plannedMinutes: 601,
          focusedSeconds: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => validateFocusSession(
          title: 'Read',
          plannedMinutes: 25,
          focusedSeconds: 25 * 60 * 4 + 1,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
    });
  });
}
