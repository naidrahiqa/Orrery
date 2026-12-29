import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/core/formatting/dates.dart';
import 'package:orrery_v4/core/formatting/money.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_exceptions.dart';
import 'package:orrery_v4/features/planning/domain/planning_math.dart';

void main() {
  final DateTime stamp = DateTime(2026, 12, 29, 12);

  group('savings math', () {
    test('ratio clamps to 1 while percent can show overfunding', () {
      expect(savingsRatio(savedMinor: 2500000, targetMinor: 10000000), 0.25);
      expect(savingsRatio(savedMinor: 15000000, targetMinor: 10000000), 1);
      expect(savingsRatio(savedMinor: 100, targetMinor: 0), 0);
      expect(savingsRatio(savedMinor: -1, targetMinor: 100), 0);
      expect(savingsPercent(savedMinor: 2500000, targetMinor: 10000000), 25);
      expect(savingsPercent(savedMinor: 11250000, targetMinor: 10000000), 112);
      expect(savingsPercent(savedMinor: 100, targetMinor: 0), 0);
    });

    test('totals sum saved and target without floats', () {
      final List<SavingsGoal> goals = <SavingsGoal>[
        SavingsGoal(
          id: 'a',
          name: 'A',
          targetMinor: 1000000,
          savedMinor: 250000,
          colorKey: 'ocean',
          createdAt: stamp,
        ),
        SavingsGoal(
          id: 'b',
          name: 'B',
          targetMinor: 2000000,
          savedMinor: 500000,
          colorKey: 'violet',
          createdAt: stamp,
        ),
      ];
      expect(totalSavingsSaved(goals), 750000);
      expect(totalSavingsTarget(goals), 3000000);
      expect(totalSavingsSaved(const <SavingsGoal>[]), 0);
    });
  });

  group('debt math', () {
    Debt debt({
      required String id,
      required String direction,
      required int total,
      required int paid,
    }) => Debt(
      id: id,
      name: id,
      direction: direction,
      totalMinor: total,
      paidMinor: paid,
      note: '',
      createdAt: stamp,
    );

    test('remaining and direction totals', () {
      final List<Debt> debts = <Debt>[
        debt(
          id: 'mine',
          direction: debtOwedByMe,
          total: 6000000,
          paid: 1500000,
        ),
        debt(
          id: 'theirs',
          direction: debtOwedToMe,
          total: 500000,
          paid: 200000,
        ),
        debt(
          id: 'settled',
          direction: debtOwedByMe,
          total: 100000,
          paid: 100000,
        ),
      ];
      expect(debtRemainingMinor(debts[0]), 4500000);
      expect(debtRemainingMinor(debts[2]), 0);
      expect(debtRemainingByDirection(debts, debtOwedByMe), 4500000);
      expect(debtRemainingByDirection(debts, debtOwedToMe), 300000);
      expect(debtRatio(paidMinor: 1500000, totalMinor: 6000000), 0.25);
      expect(debtRatio(paidMinor: 6000000, totalMinor: 6000000), 1);
      expect(debtRatio(paidMinor: 100, totalMinor: 0), 0);
    });
  });

  group('habit math', () {
    test('streak continues through today or yesterday', () {
      final DateTime today = DateTime(2026, 12, 29, 15, 30);
      final Set<String> days = <String>{
        dayKey(today),
        dayKey(DateTime(2026, 12, 28)),
        dayKey(DateTime(2026, 12, 27)),
      };
      expect(habitStreakForDays(days, today), 3);

      // Today is not done yet, but yesterday keeps the streak alive.
      final Set<String> withoutToday = <String>{
        dayKey(DateTime(2026, 12, 28)),
        dayKey(DateTime(2026, 12, 27)),
      };
      expect(habitStreakForDays(withoutToday, today), 2);

      // Missing both today and yesterday resets the streak.
      expect(
        habitStreakForDays(<String>{dayKey(DateTime(2026, 12, 27))}, today),
        0,
      );
      expect(habitStreakForDays(<String>{}, today), 0);

      // A gap breaks the streak after today.
      final Set<String> withGap = <String>{
        dayKey(today),
        dayKey(DateTime(2026, 12, 27)),
      };
      expect(habitStreakForDays(withGap, today), 1);
    });

    test('week days cover seven calendar days oldest first', () {
      final DateTime today = DateTime(2026, 12, 29, 15, 30);
      final List<DateTime> week = habitWeekDays(today);
      expect(week.length, 7);
      expect(dayKey(week.first), '2026-12-23');
      expect(dayKey(week.last), '2026-12-29');
      // Crosses a month boundary correctly.
      final List<DateTime> monthEdge = habitWeekDays(DateTime(2026, 1, 2));
      expect(dayKey(monthEdge.first), '2025-12-27');
      expect(dayKey(monthEdge.last), '2026-01-02');
    });
  });

  group('investment math', () {
    Investment item({
      required String id,
      required String type,
      required int cost,
      required int value,
    }) => Investment(
      id: id,
      name: id,
      type: type,
      costMinor: cost,
      valueMinor: value,
      note: '',
      createdAt: stamp,
    );

    test('gain, totals, return ratio, and allocation', () {
      final List<Investment> items = <Investment>[
        item(
          id: 'stock',
          type: investmentTypeStock,
          cost: 4000000,
          value: 4350000,
        ),
        item(
          id: 'fund',
          type: investmentTypeFund,
          cost: 2000000,
          value: 2060000,
        ),
        item(
          id: 'gold',
          type: investmentTypeGold,
          cost: 1500000,
          value: 1620000,
        ),
      ];
      expect(investmentGainMinor(4000000, 4350000), 350000);
      expect(investmentGainMinor(4000000, 3900000), -100000);
      expect(totalInvestedMinor(items), 7500000);
      expect(totalPortfolioValueMinor(items), 8030000);
      expect(
        investmentReturnRatio(costMinor: 4000000, valueMinor: 4350000),
        closeTo(0.0875, 1e-9),
      );
      expect(investmentReturnRatio(costMinor: 0, valueMinor: 100), 0);
      final Map<String, int> byType = investmentValuesByType(items);
      expect(byType[investmentTypeStock], 4350000);
      expect(byType[investmentTypeFund], 2060000);
      expect(byType[investmentTypeGold], 1620000);
    });
  });

  group('trade math', () {
    Trade trade({
      required String id,
      required String direction,
      required int quantity,
      required int entry,
      int? exit,
      int fee = 0,
    }) => Trade(
      id: id,
      symbol: id,
      direction: direction,
      quantity: quantity,
      entryPriceMinor: entry,
      exitPriceMinor: exit,
      feeMinor: fee,
      note: '',
      openedAt: stamp,
      closedAt: exit == null ? null : stamp,
      createdAt: stamp,
    );

    test('long and short profit/loss subtract fees', () {
      expect(
        tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 100,
          entryPriceMinor: 9500000,
          exitPriceMinor: 9850000,
          feeMinor: 1500000,
        ),
        33500000,
      );
      expect(
        tradePnlMinor(
          direction: tradeDirectionShort,
          quantity: 10,
          entryPriceMinor: 10000000,
          exitPriceMinor: 9000000,
          feeMinor: 500000,
        ),
        9500000,
      );
      expect(
        tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: 2000000,
          exitPriceMinor: 1000000,
          feeMinor: 0,
        ),
        -1000000,
      );
    });

    test('rejects invalid direction, quantity, price, and overflow', () {
      expect(
        () => tradePnlMinor(
          direction: 'sideways',
          quantity: 1,
          entryPriceMinor: 100,
          exitPriceMinor: 200,
          feeMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 0,
          entryPriceMinor: 100,
          exitPriceMinor: 200,
          feeMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: 0,
          exitPriceMinor: 200,
          feeMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: 100,
          exitPriceMinor: 200,
          feeMinor: -1,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 1000000000,
          entryPriceMinor: 100,
          exitPriceMinor: Money.maxMinorUnits,
          feeMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
      expect(
        () => tradePnlMinor(
          direction: tradeDirectionLong,
          quantity: 1,
          entryPriceMinor: 100,
          exitPriceMinor: Money.maxMinorUnits + 1,
          feeMinor: 0,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
    });

    test('realized pnl and stats only count closed trades', () {
      final List<Trade> trades = <Trade>[
        trade(
          id: 'win',
          direction: tradeDirectionLong,
          quantity: 100,
          entry: 9500000,
          exit: 9850000,
          fee: 1500000,
        ),
        trade(
          id: 'loss',
          direction: tradeDirectionLong,
          quantity: 10,
          entry: 5000000,
          exit: 4500000,
          fee: 0,
        ),
        trade(
          id: 'flat',
          direction: tradeDirectionShort,
          quantity: 1,
          entry: 1000000,
          exit: 1000000,
          fee: 0,
        ),
        trade(
          id: 'open',
          direction: tradeDirectionLong,
          quantity: 200,
          entry: 380000,
        ),
      ];
      expect(tradePnlOf(trades[0]), 33500000);
      expect(tradePnlOf(trades[3]), isNull);
      expect(realizedTradePnlMinor(trades), 33500000 - 5000000);
      final ({int wins, int losses, int closed, int open}) stats = tradeStats(
        trades,
      );
      expect(stats.wins, 1);
      expect(stats.losses, 1);
      expect(stats.closed, 3);
      expect(stats.open, 1);
    });
  });
}
