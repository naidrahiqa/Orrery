import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/core/formatting/dates.dart';
import 'package:orrery_v4/core/formatting/money.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_exceptions.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';
import 'package:orrery_v4/features/planning/domain/planning_math.dart';

int rp(int whole) => whole * 100;

void main() {
  final DateTime now = DateTime(2026, 12, 29, 12, 0);
  late LedgerRepository repo;

  setUp(() {
    repo = LedgerRepository.memory(clock: () => now);
  });

  tearDown(() async {
    await repo.close();
  });

  test(
    'seedDemo includes planning sample data without touching ledger',
    () async {
      await repo.seedDemo();
      final LedgerSnapshot snapshot = await repo.loadSnapshot();

      expect(snapshot.savingsGoals.length, 2);
      expect(totalSavingsSaved(snapshot.savingsGoals), rp(4750000));
      expect(totalSavingsTarget(snapshot.savingsGoals), rp(15000000));

      expect(snapshot.debts.length, 2);
      expect(
        debtRemainingByDirection(snapshot.debts, debtOwedByMe),
        rp(4500000),
      );
      expect(
        debtRemainingByDirection(snapshot.debts, debtOwedToMe),
        rp(300000),
      );

      expect(snapshot.habits.length, 2);
      expect(snapshot.habitLogs.length, 7);
      expect(snapshot.isHabitDone('habit_water', dayKey(now)), isTrue);
      expect(snapshot.isHabitDone('habit_exercise', dayKey(now)), isFalse);
      expect(habitStreakForDays(snapshot.habitDaysFor('habit_water'), now), 4);

      expect(snapshot.investments.length, 3);
      expect(totalInvestedMinor(snapshot.investments), rp(7500000));
      expect(totalPortfolioValueMinor(snapshot.investments), rp(8030000));

      expect(snapshot.trades.length, 2);
      final Trade bbca = snapshot.trades.firstWhere(
        (Trade t) => t.id == 'trade_bbca',
      );
      final Trade tlkm = snapshot.trades.firstWhere(
        (Trade t) => t.id == 'trade_tlkm',
      );
      expect(tradePnlOf(bbca), rp(335000));
      expect(tradePnlOf(tlkm), isNull);
      expect(realizedTradePnlMinor(snapshot.trades), rp(335000));
      expect(tradeStats(snapshot.trades).open, 1);

      // Ledger seed totals stay untouched.
      expect(snapshot.totalBalanceMinor, rp(12480000));
      expect(monthTotalsMinor(snapshot.entries, now).expenseMinor, rp(3520000));
    },
  );

  test('seedLocal leaves all planning lists empty', () async {
    await repo.seedLocal();
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.savingsGoals, isEmpty);
    expect(snapshot.debts, isEmpty);
    expect(snapshot.habits, isEmpty);
    expect(snapshot.habitLogs, isEmpty);
    expect(snapshot.investments, isEmpty);
    expect(snapshot.trades, isEmpty);
  });

  group('savings goals', () {
    test('add, deposit, overfund, and delete', () async {
      await repo.seedLocal();
      final String id = await repo.addSavingsGoal(
        name: '  Camera  ',
        targetMinor: rp(8000000),
        savedMinor: rp(1000000),
        colorKey: 'ocean',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      SavingsGoal goal = snapshot.savingsGoals.single;
      expect(goal.id, id);
      expect(goal.name, 'Camera');
      expect(goal.savedMinor, rp(1000000));
      expect(goal.colorKey, 'ocean');

      await repo.depositToSavings(id, rp(2500000));
      snapshot = await repo.loadSnapshot();
      goal = snapshot.savingsGoals.single;
      expect(goal.savedMinor, rp(3500000));

      // Deposits may overfund a goal; the UI clamps the bar to 100%.
      await repo.depositToSavings(id, rp(6000000));
      snapshot = await repo.loadSnapshot();
      goal = snapshot.savingsGoals.single;
      expect(goal.savedMinor, rp(9500000));
      expect(
        savingsRatio(
          savedMinor: goal.savedMinor,
          targetMinor: goal.targetMinor,
        ),
        1,
      );
      expect(
        savingsPercent(
          savedMinor: goal.savedMinor,
          targetMinor: goal.targetMinor,
        ),
        118,
      );

      await repo.deleteSavingsGoal(id);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.savingsGoals, isEmpty);
    });

    test('validates inputs and missing records atomically', () async {
      await repo.seedLocal();
      await expectLater(
        repo.addSavingsGoal(
          name: '   ',
          targetMinor: rp(1000),
          colorKey: 'ocean',
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addSavingsGoal(name: 'A', targetMinor: 0, colorKey: 'ocean'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addSavingsGoal(
          name: 'A',
          targetMinor: rp(1000),
          savedMinor: -1,
          colorKey: 'ocean',
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addSavingsGoal(
          name: 'A',
          targetMinor: rp(1000),
          savedMinor: rp(1001),
          colorKey: 'ocean',
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addSavingsGoal(name: 'A', targetMinor: rp(1000), colorKey: 'neon'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.depositToSavings('missing', rp(1000)),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await expectLater(
        repo.deleteSavingsGoal('missing'),
        throwsA(isA<NotFoundLedgerException>()),
      );
      expect((await repo.loadSnapshot()).savingsGoals, isEmpty);

      final String id = await repo.addSavingsGoal(
        name: 'Big',
        targetMinor: Money.maxMinorUnits,
        colorKey: 'forest',
      );
      await repo.depositToSavings(id, Money.maxMinorUnits);
      final SavingsGoal goal = (await repo.loadSnapshot()).savingsGoals.single;
      expect(goal.savedMinor, Money.maxMinorUnits);
      await expectLater(
        repo.depositToSavings(id, 100),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        (await repo.loadSnapshot()).savingsGoals.single.savedMinor,
        Money.maxMinorUnits,
      );
    });
  });

  group('debts', () {
    test('add and delete with validation', () async {
      await repo.seedLocal();
      final String id = await repo.addDebt(
        name: '  Car loan ',
        direction: debtOwedByMe,
        totalMinor: rp(12000000),
        note: '  Monthly  ',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      final Debt debt = snapshot.debts.single;
      expect(debt.id, id);
      expect(debt.name, 'Car loan');
      expect(debt.note, 'Monthly');
      expect(debt.paidMinor, 0);
      expect(debtRemainingMinor(debt), rp(12000000));

      await expectLater(
        repo.addDebt(name: ' ', direction: debtOwedByMe, totalMinor: rp(10)),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addDebt(name: 'X', direction: 'sideways', totalMinor: rp(10)),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addDebt(name: 'X', direction: debtOwedByMe, totalMinor: 0),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect((await repo.loadSnapshot()).debts.length, 1);

      await repo.deleteDebt(id);
      await expectLater(
        repo.deleteDebt(id),
        throwsA(isA<NotFoundLedgerException>()),
      );
      expect((await repo.loadSnapshot()).debts, isEmpty);
    });

    test('payment without wallet only updates the debt', () async {
      await repo.seedDemo();
      final LedgerSnapshot before = await repo.loadSnapshot();
      await repo.recordDebtPayment(
        debtId: 'debt_laptop',
        amountMinor: rp(500000),
      );
      final LedgerSnapshot after = await repo.loadSnapshot();
      final Debt debt = after.debts.firstWhere(
        (Debt d) => d.id == 'debt_laptop',
      );
      expect(debt.paidMinor, rp(2000000));
      expect(debtRemainingMinor(debt), rp(4000000));
      expect(after.entries.length, before.entries.length);
      expect(after.totalBalanceMinor, before.totalBalanceMinor);
    });

    test(
      'paying owed debt from a wallet writes an expense atomically',
      () async {
        await repo.seedDemo();
        final LedgerSnapshot before = await repo.loadSnapshot();
        await repo.recordDebtPayment(
          debtId: 'debt_laptop',
          amountMinor: rp(1000000),
          walletId: 'w_dana',
        );
        final LedgerSnapshot after = await repo.loadSnapshot();
        expect(after.entries.length, before.entries.length + 1);
        final Entry created = after.entries.firstWhere(
          (Entry e) => e.source == 'debt:debt_laptop',
        );
        expect(created.kind, kindExpense);
        expect(created.category, 'cat_other');
        expect(created.amountMinor, rp(1000000));
        expect(created.walletId, 'w_dana');
        expect(created.source, 'debt:debt_laptop');
        expect(created.title, '@seed:debt_laptop');
        expect(
          after.balanceOfWallet('w_dana'),
          before.balanceOfWallet('w_dana') - rp(1000000),
        );
        expect(after.spentOn(now), before.spentOn(now) + rp(1000000));
        expect(
          after.debts.firstWhere((Debt d) => d.id == 'debt_laptop').paidMinor,
          rp(2500000),
        );
      },
    );

    test(
      'receiving repayment into a wallet writes income and settles',
      () async {
        await repo.seedDemo();
        final LedgerSnapshot before = await repo.loadSnapshot();
        await repo.recordDebtPayment(
          debtId: 'debt_friend',
          amountMinor: rp(300000),
          walletId: 'w_bca',
        );
        final LedgerSnapshot after = await repo.loadSnapshot();
        expect(after.entries.length, before.entries.length + 1);
        final Entry created = after.entries.firstWhere(
          (Entry e) => e.source == 'debt:debt_friend',
        );
        expect(created.kind, kindIncome);
        expect(created.category, 'cat_other');
        expect(created.source, 'debt:debt_friend');
        expect(created.amountMinor, rp(300000));
        expect(
          after.balanceOfWallet('w_bca'),
          before.balanceOfWallet('w_bca') + rp(300000),
        );
        final Debt debt = after.debts.firstWhere(
          (Debt d) => d.id == 'debt_friend',
        );
        expect(debt.paidMinor, rp(500000));
        expect(debtRemainingMinor(debt), 0);
      },
    );

    test('payment over remaining or over balance rolls back safely', () async {
      await repo.seedDemo();
      final LedgerSnapshot before = await repo.loadSnapshot();
      await expectLater(
        repo.recordDebtPayment(debtId: 'debt_friend', amountMinor: rp(300001)),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      // w_cash has Rp462,000; paying Rp1,000,000 from it must fail cleanly.
      await expectLater(
        repo.recordDebtPayment(
          debtId: 'debt_laptop',
          amountMinor: rp(1000000),
          walletId: 'w_cash',
        ),
        throwsA(isA<InsufficientFundsException>()),
      );
      await expectLater(
        repo.recordDebtPayment(debtId: 'missing', amountMinor: rp(1000)),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await expectLater(
        repo.recordDebtPayment(
          debtId: 'debt_laptop',
          amountMinor: rp(1000),
          walletId: 'missing',
        ),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await expectLater(
        repo.recordDebtPayment(debtId: 'debt_laptop', amountMinor: 0),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      final LedgerSnapshot after = await repo.loadSnapshot();
      expect(after.entries.length, before.entries.length);
      expect(after.totalBalanceMinor, before.totalBalanceMinor);
      expect(
        after.debts.firstWhere((Debt d) => d.id == 'debt_laptop').paidMinor,
        rp(1500000),
      );
      expect(
        after.debts.firstWhere((Debt d) => d.id == 'debt_friend').paidMinor,
        rp(200000),
      );
    });
  });

  group('habits', () {
    test('add, toggle on/off, and delete cleans logs', () async {
      await repo.seedLocal();
      final String habitId = await repo.addHabit(
        name: '  Read  ',
        colorKey: 'sunset',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      Habit habit = snapshot.habits.single;
      expect(habit.id, habitId);
      expect(habit.name, 'Read');
      expect(habit.colorKey, 'sunset');

      const String day = '2026-12-29';
      await repo.toggleHabitLog(habitId, day);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.isHabitDone(habitId, day), isTrue);
      expect(snapshot.habitDaysFor(habitId), <String>{day});

      await repo.toggleHabitLog(habitId, day);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.isHabitDone(habitId, day), isFalse);
      expect(snapshot.habitLogs, isEmpty);

      await repo.toggleHabitLog(habitId, '2026-12-28');
      await repo.toggleHabitLog(habitId, day);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.habitLogs.length, 2);
      await repo.deleteHabit(habitId);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.habits, isEmpty);
      expect(snapshot.habitLogs, isEmpty);
    });

    test('validates inputs and missing records', () async {
      await repo.seedDemo();
      await expectLater(
        repo.addHabit(name: '  ', colorKey: 'ocean'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addHabit(name: 'X', colorKey: 'neon'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.toggleHabitLog('habit_water', '2026/12/29'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.toggleHabitLog('habit_water', '29-12-2026'),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.toggleHabitLog('missing', '2026-12-29'),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await expectLater(
        repo.deleteHabit('missing'),
        throwsA(isA<NotFoundLedgerException>()),
      );
      final LedgerSnapshot snapshot = await repo.loadSnapshot();
      expect(snapshot.habits.length, 2);
      expect(snapshot.habitLogs.length, 7);
    });
  });

  group('investments', () {
    test('add, update value, and delete', () async {
      await repo.seedLocal();
      final String id = await repo.addInvestment(
        name: '  Apple  ',
        type: investmentTypeStock,
        costMinor: rp(3000000),
        valueMinor: rp(3100000),
        note: '  Long term ',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      Investment item = snapshot.investments.single;
      expect(item.id, id);
      expect(item.name, 'Apple');
      expect(item.note, 'Long term');
      expect(item.valueMinor, rp(3100000));

      await repo.updateInvestmentValue(id, rp(3500000));
      snapshot = await repo.loadSnapshot();
      item = snapshot.investments.single;
      expect(item.valueMinor, rp(3500000));
      expect(investmentGainMinor(item.costMinor, item.valueMinor), rp(500000));

      // A zero value is allowed (total loss).
      await repo.updateInvestmentValue(id, 0);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.investments.single.valueMinor, 0);

      await repo.deleteInvestment(id);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.investments, isEmpty);
      await expectLater(
        repo.deleteInvestment(id),
        throwsA(isA<NotFoundLedgerException>()),
      );
    });

    test('validates inputs and missing records', () async {
      await repo.seedDemo();
      await expectLater(
        repo.addInvestment(
          name: ' ',
          type: investmentTypeStock,
          costMinor: rp(1000),
          valueMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addInvestment(
          name: 'X',
          type: 'collectible',
          costMinor: rp(1000),
          valueMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addInvestment(
          name: 'X',
          type: investmentTypeStock,
          costMinor: 0,
          valueMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addInvestment(
          name: 'X',
          type: investmentTypeStock,
          costMinor: rp(1000),
          valueMinor: -1,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.updateInvestmentValue('missing', rp(1000)),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await expectLater(
        repo.updateInvestmentValue('inv_bbca', -1),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.deleteInvestment('missing'),
        throwsA(isA<NotFoundLedgerException>()),
      );
      expect((await repo.loadSnapshot()).investments.length, 3);
    });
  });

  group('trading journal', () {
    test('add open trade, close with fee, and delete', () async {
      await repo.seedDemo();
      final String id = await repo.addTrade(
        symbol: '  bbca ',
        direction: tradeDirectionLong,
        quantity: 100,
        entryPriceMinor: rp(90000),
        feeMinor: rp(10000),
        note: ' Breakout ',
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      Trade trade = snapshot.trades.firstWhere((Trade t) => t.id == id);
      expect(trade.symbol, 'BBCA');
      expect(trade.note, 'Breakout');
      expect(trade.exitPriceMinor, isNull);
      expect(trade.closedAt, isNull);
      expect(tradePnlOf(trade), isNull);

      await repo.closeTrade(
        tradeId: id,
        exitPriceMinor: rp(92000),
        feeMinor: rp(15000),
      );
      snapshot = await repo.loadSnapshot();
      trade = snapshot.trades.firstWhere((Trade t) => t.id == id);
      expect(trade.exitPriceMinor, rp(92000));
      expect(trade.feeMinor, rp(15000));
      expect(trade.closedAt, isNotNull);
      // (92,000 - 90,000) * 100 - 15,000 = Rp185,000.
      expect(tradePnlOf(trade), rp(185000));

      await expectLater(
        repo.closeTrade(tradeId: id, exitPriceMinor: rp(93000)),
        throwsA(isA<InvalidLedgerInputException>()),
      );

      await repo.deleteTrade(id);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.trades.any((Trade t) => t.id == id), isFalse);
      await expectLater(
        repo.deleteTrade(id),
        throwsA(isA<NotFoundLedgerException>()),
      );
    });

    test('closed trade on creation and short trade profit', () async {
      await repo.seedLocal();
      final String shortId = await repo.addTrade(
        symbol: 'tsla',
        direction: tradeDirectionShort,
        quantity: 10,
        entryPriceMinor: rp(100000),
        exitPriceMinor: rp(90000),
        feeMinor: rp(5000),
      );
      final LedgerSnapshot snapshot = await repo.loadSnapshot();
      final Trade trade = snapshot.trades.single;
      expect(trade.id, shortId);
      expect(trade.symbol, 'TSLA');
      expect(trade.closedAt, isNotNull);
      expect(tradePnlOf(trade), rp(95000));
    });

    test('validates trade inputs and overflow atomically', () async {
      await repo.seedLocal();
      await expectLater(
        repo.addTrade(
          symbol: ' ',
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: 'sideways',
          quantity: 1,
          entryPriceMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 0,
          entryPriceMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 1000000001,
          entryPriceMinor: rp(1000),
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: rp(1000),
          feeMinor: -1,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: rp(1000),
          exitPriceMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.addTrade(
          symbol: 'X',
          direction: tradeDirectionLong,
          quantity: 1000000000,
          entryPriceMinor: 100,
          exitPriceMinor: Money.maxMinorUnits,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect((await repo.loadSnapshot()).trades, isEmpty);

      await expectLater(
        repo.closeTrade(tradeId: 'missing', exitPriceMinor: rp(1000)),
        throwsA(isA<NotFoundLedgerException>()),
      );
      await repo.seedDemo();
      final int before = (await repo.loadSnapshot()).trades.length;
      await expectLater(
        repo.closeTrade(tradeId: 'trade_tlkm', exitPriceMinor: 0),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      await expectLater(
        repo.closeTrade(
          tradeId: 'trade_tlkm',
          exitPriceMinor: rp(4000),
          feeMinor: -1,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      final LedgerSnapshot after = await repo.loadSnapshot();
      expect(after.trades.length, before);
      expect(
        after.trades
            .firstWhere((Trade t) => t.id == 'trade_tlkm')
            .exitPriceMinor,
        isNull,
      );
    });
  });
}
