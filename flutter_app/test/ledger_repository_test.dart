import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/core/formatting/dates.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_exceptions.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';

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

  test('seedDemo reproduces the native acceptance numbers', () async {
    await repo.seedDemo();
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    final String today = dayKey(now);
    final List<Agenda> agendas = snapshot.agendasOn(today);

    expect(snapshot.dailyLimitMinor, rp(150000));
    expect(snapshot.spentOn(now), rp(58000));
    expect(snapshot.reservedMinor, 0);
    expect(snapshot.availableForDay(now), rp(92000));
    expect(snapshot.totalBalanceMinor, rp(12480000));
    expect(snapshot.balanceOfWallet('w_dana'), rp(2480000));
    expect(snapshot.balanceOfWallet('w_bca'), rp(9538000));
    expect(snapshot.balanceOfWallet('w_cash'), rp(462000));

    final ({int incomeMinor, int expenseMinor}) totals = monthTotalsMinor(
      snapshot.entries,
      now,
    );
    expect(totals.incomeMinor, rp(8000000));
    expect(totals.expenseMinor, rp(3520000));

    expect(agendas.length, 5);
    expect(doneAgendaCount(snapshot.agendas, today), 3);
    expect(remainingAgendaCount(snapshot.agendas, today), 2);
    final Agenda dinner = agendas.firstWhere((Agenda a) => a.id == 'a_dinner');
    expect(dinner.estimateMinor, rp(50000));
    expect(dinner.walletId, 'w_dana');
    expect(dinner.stage, stagePlanned);
  });

  test(
    'seedLocal creates an empty local profile without sample data',
    () async {
      await repo.seedLocal();
      final LedgerSnapshot snapshot = await repo.loadSnapshot();
      expect(snapshot.profile, isNotNull);
      expect(snapshot.profile!.name, '');
      expect(snapshot.profile!.dataMode, 'local');
      expect(snapshot.wallets, isEmpty);
      expect(snapshot.agendas, isEmpty);
      expect(snapshot.entries, isEmpty);
      expect(snapshot.dailyLimitMinor, 0);
    },
  );

  test(
    'start agenda reserves estimate without changing wallet balance',
    () async {
      await repo.seedDemo();
      await repo.startAgenda('a_dinner');
      final LedgerSnapshot snapshot = await repo.loadSnapshot();
      expect(snapshot.reservedMinor, rp(50000));
      expect(snapshot.availableForDay(now), rp(42000));
      expect(snapshot.spentOn(now), rp(58000));
      expect(snapshot.totalBalanceMinor, rp(12480000));
      expect(snapshot.balanceOfWallet('w_dana'), rp(2480000));
      final Agenda dinner = snapshot.agendas.firstWhere(
        (Agenda a) => a.id == 'a_dinner',
      );
      expect(dinner.stage, stageRunning);
    },
  );

  test(
    'pausing and restarting agenda releases and restores reservation',
    () async {
      await repo.seedDemo();
      await repo.startAgenda('a_dinner');
      await repo.pauseAgenda('a_dinner');
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      expect(snapshot.reservedMinor, 0);
      expect(snapshot.availableForDay(now), rp(92000));
      await repo.startAgenda('a_dinner');
      snapshot = await repo.loadSnapshot();
      expect(snapshot.reservedMinor, rp(50000));
      expect(snapshot.availableForDay(now), rp(42000));
    },
  );

  test('completing with a new payment is atomic and idempotent', () async {
    await repo.seedDemo();
    await repo.startAgenda('a_dinner');
    final String? entryId = await repo.completeAgenda(
      agendaId: 'a_dinner',
      mode: AgendaPaymentMode.newPayment,
      actualAmountMinor: rp(30000),
      category: 'cat_food',
    );
    expect(entryId, isNotNull);
    LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.spentOn(now), rp(88000));
    expect(snapshot.reservedMinor, 0);
    expect(snapshot.availableForDay(now), rp(62000));
    expect(snapshot.totalBalanceMinor, rp(12450000));
    expect(snapshot.balanceOfWallet('w_dana'), rp(2450000));
    final Agenda dinner = snapshot.agendas.firstWhere(
      (Agenda a) => a.id == 'a_dinner',
    );
    expect(dinner.stage, stageDone);
    expect(snapshot.settlementForAgenda('a_dinner')?.entryId, entryId);
    final Entry created = snapshot.entryById(entryId!)!;
    expect(created.source, 'agenda');
    expect(created.amountMinor, rp(30000));
    expect(created.walletId, 'w_dana');
    final int entryCount = snapshot.entries.length;

    // Replaying the same completion is a no-op that returns the same entry.
    final String? replayEntryId = await repo.completeAgenda(
      agendaId: 'a_dinner',
      mode: AgendaPaymentMode.newPayment,
      actualAmountMinor: rp(30000),
      category: 'cat_food',
    );
    expect(replayEntryId, entryId);
    snapshot = await repo.loadSnapshot();
    expect(snapshot.entries.length, entryCount);
    expect(snapshot.spentOn(now), rp(88000));
    expect(snapshot.totalBalanceMinor, rp(12450000));
  });

  test(
    'linking an existing expense releases reserve without double counting',
    () async {
      await repo.seedDemo();
      await repo.startAgenda('a_dinner');
      final String expenseId = await repo.recordEntry(
        kind: kindExpense,
        title: 'Makan malam',
        category: 'cat_food',
        amountMinor: rp(30000),
        walletId: 'w_dana',
        occurredAt: DateTime(2026, 12, 29, 19, 10),
      );
      LedgerSnapshot snapshot = await repo.loadSnapshot();
      expect(snapshot.spentOn(now), rp(88000));
      expect(snapshot.reservedMinor, rp(50000));
      expect(snapshot.availableForDay(now), rp(12000));

      final String? linkedId = await repo.completeAgenda(
        agendaId: 'a_dinner',
        mode: AgendaPaymentMode.existing,
        existingEntryId: expenseId,
      );
      expect(linkedId, expenseId);
      snapshot = await repo.loadSnapshot();
      expect(snapshot.spentOn(now), rp(88000));
      expect(snapshot.reservedMinor, 0);
      expect(snapshot.availableForDay(now), rp(62000));
      expect(snapshot.totalBalanceMinor, rp(12450000));
      expect(snapshot.balanceOfWallet('w_dana'), rp(2450000));
      final Agenda dinner = snapshot.agendas.firstWhere(
        (Agenda a) => a.id == 'a_dinner',
      );
      expect(dinner.stage, stageDone);

      // A linked transaction cannot be voided or linked again.
      await expectLater(
        repo.voidEntry(expenseId),
        throwsA(isA<LinkedEntryException>()),
      );
      await repo.startAgenda('a_kickoff');
      await expectLater(
        repo.completeAgenda(
          agendaId: 'a_kickoff',
          mode: AgendaPaymentMode.existing,
          existingEntryId: expenseId,
        ),
        throwsA(isA<InvalidLedgerInputException>()),
      );
    },
  );

  test('failed completion rolls back and can be retried safely', () async {
    await repo.seedDemo();
    await repo.startAgenda('a_dinner');
    final String wrongWalletExpense = await repo.recordEntry(
      kind: kindExpense,
      title: 'Wrong wallet',
      category: 'cat_food',
      amountMinor: rp(10000),
      walletId: 'w_bca',
      occurredAt: DateTime(2026, 12, 29, 12, 30),
    );
    final int entriesBefore = (await repo.loadSnapshot()).entries.length;

    await expectLater(
      repo.completeAgenda(
        agendaId: 'a_dinner',
        mode: AgendaPaymentMode.existing,
        existingEntryId: wrongWalletExpense,
      ),
      throwsA(isA<InvalidLedgerInputException>()),
    );
    LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.entries.length, entriesBefore);
    expect(snapshot.reservedMinor, rp(50000));
    expect(snapshot.availableForDay(now), rp(32000));
    expect(snapshot.settlementForAgenda('a_dinner'), isNull);
    final Agenda dinner = snapshot.agendas.firstWhere(
      (Agenda a) => a.id == 'a_dinner',
    );
    expect(dinner.stage, stageRunning);

    // Retry with a valid wallet/day expense links without double counting.
    final String validExpense = await repo.recordEntry(
      kind: kindExpense,
      title: 'Makan malam',
      category: 'cat_food',
      amountMinor: rp(30000),
      walletId: 'w_dana',
      occurredAt: DateTime(2026, 12, 29, 19, 15),
    );
    await repo.completeAgenda(
      agendaId: 'a_dinner',
      mode: AgendaPaymentMode.existing,
      existingEntryId: validExpense,
    );
    snapshot = await repo.loadSnapshot();
    expect(snapshot.reservedMinor, 0);
    expect(snapshot.spentOn(now), rp(98000));
    expect(snapshot.availableForDay(now), rp(52000));
    expect(snapshot.balanceOfWallet('w_bca'), rp(9528000));
    expect(snapshot.balanceOfWallet('w_dana'), rp(2450000));
    expect(snapshot.totalBalanceMinor, rp(12440000));
  });

  test('agenda can be completed with no payment', () async {
    await repo.seedDemo();
    await repo.startAgenda('a_dinner');
    final String? result = await repo.completeAgenda(
      agendaId: 'a_dinner',
      mode: AgendaPaymentMode.none,
    );
    expect(result, isNull);
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.reservedMinor, 0);
    expect(snapshot.spentOn(now), rp(58000));
    expect(snapshot.availableForDay(now), rp(92000));
    expect(snapshot.totalBalanceMinor, rp(12480000));
    expect(snapshot.settlementForAgenda('a_dinner')?.entryId, isNull);
  });

  test('agenda state errors do not leave partial writes', () async {
    await repo.seedDemo();
    await expectLater(
      repo.pauseAgenda('a_dinner'),
      throwsA(isA<AgendaStateException>()),
    );
    await expectLater(
      repo.completeAgenda(agendaId: 'a_dinner', mode: AgendaPaymentMode.none),
      throwsA(isA<AgendaStateException>()),
    );
    await expectLater(
      repo.startAgenda('missing'),
      throwsA(isA<NotFoundLedgerException>()),
    );
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.reservedMinor, 0);
    expect(snapshot.settlementForAgenda('a_dinner'), isNull);
  });

  test(
    'expense over balance fails atomically and void/restore round-trips',
    () async {
      await repo.seedDemo();
      final LedgerSnapshot before = await repo.loadSnapshot();
      await expectLater(
        repo.recordEntry(
          kind: kindExpense,
          title: 'Too big',
          category: 'cat_shopping',
          amountMinor: rp(99999999),
          walletId: 'w_dana',
          occurredAt: now,
        ),
        throwsA(isA<InsufficientFundsException>()),
      );
      LedgerSnapshot after = await repo.loadSnapshot();
      expect(after.entries.length, before.entries.length);
      expect(after.totalBalanceMinor, before.totalBalanceMinor);
      expect(after.spentOn(now), before.spentOn(now));

      final String id = await repo.recordEntry(
        kind: kindExpense,
        title: 'Snack',
        category: 'cat_food',
        amountMinor: rp(10000),
        walletId: 'w_dana',
        occurredAt: now,
      );
      after = await repo.loadSnapshot();
      expect(after.spentOn(now), rp(68000));
      expect(after.availableForDay(now), rp(82000));
      expect(after.balanceOfWallet('w_dana'), rp(2470000));

      await repo.voidEntry(id);
      after = await repo.loadSnapshot();
      expect(after.spentOn(now), rp(58000));
      expect(after.availableForDay(now), rp(92000));
      expect(after.balanceOfWallet('w_dana'), rp(2480000));
      expect(after.entryById(id)!.voidedAt, isNotNull);
      // Voiding an already voided entry is a safe no-op.
      await repo.voidEntry(id);
      after = await repo.loadSnapshot();
      expect(after.spentOn(now), rp(58000));
      expect(after.balanceOfWallet('w_dana'), rp(2480000));

      await repo.restoreEntry(id);
      after = await repo.loadSnapshot();
      expect(after.spentOn(now), rp(68000));
      expect(after.entryById(id)!.voidedAt, isNull);
    },
  );

  test('income increases wallet and can only be voided while balance stays non-negative', () async {
    await repo.seedDemo();
    final String incomeId = await repo.recordEntry(
      kind: kindIncome,
      title: 'Bonus',
      category: 'cat_bonus',
      amountMinor: rp(500000),
      walletId: 'w_bca',
      occurredAt: now,
    );
    LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.balanceOfWallet('w_bca'), rp(10038000));
    expect(snapshot.totalBalanceMinor, rp(12980000));
    await repo.voidEntry(incomeId);
    snapshot = await repo.loadSnapshot();
    expect(snapshot.balanceOfWallet('w_bca'), rp(9538000));
  });

  test('addWallet and setDailyLimit validate and apply immediately', () async {
    await repo.seedLocal();
    await expectLater(
      repo.addWallet(
        name: '  ',
        openingMinor: 0,
        type: 'bank',
        colorKey: 'ocean',
      ),
      throwsA(isA<InvalidLedgerInputException>()),
    );
    final String walletId = await repo.addWallet(
      name: 'Bank Baru',
      openingMinor: rp(125000),
      type: 'bank',
      colorKey: 'ocean',
    );
    await repo.setDailyLimit(rp(75000));
    LedgerSnapshot snapshot = await repo.loadSnapshot();
    expect(snapshot.walletById(walletId)?.name, 'Bank Baru');
    expect(snapshot.balanceOfWallet(walletId), rp(125000));
    expect(snapshot.totalBalanceMinor, rp(125000));
    expect(snapshot.dailyLimitMinor, rp(75000));
    expect(snapshot.availableForDay(now), rp(75000));
    await expectLater(
      repo.setDailyLimit(0),
      throwsA(isA<InvalidLedgerInputException>()),
    );
  });

  test('addAgenda requires wallet for estimate and records today', () async {
    await repo.seedDemo();
    await expectLater(
      repo.addAgenda(
        title: 'Kopi',
        startsAt: DateTime(2026, 12, 29, 15, 0),
        estimateMinor: rp(20000),
        walletId: null,
      ),
      throwsA(isA<InvalidLedgerInputException>()),
    );
    final String agendaId = await repo.addAgenda(
      title: 'Kopi sore',
      startsAt: DateTime(2026, 12, 29, 15, 0),
      estimateMinor: rp(20000),
      walletId: 'w_dana',
    );
    final LedgerSnapshot snapshot = await repo.loadSnapshot();
    final Agenda added = snapshot.agendas.firstWhere(
      (Agenda a) => a.id == agendaId,
    );
    expect(added.title, 'Kopi sore');
    expect(added.day, '2026-12-29');
    expect(added.stage, stagePlanned);
    expect(added.estimateMinor, rp(20000));
  });

  test(
    'watch emits an initial snapshot and a fresh snapshot after each write',
    () async {
      await repo.seedDemo();
      final List<LedgerSnapshot> events = <LedgerSnapshot>[];
      final sub = repo.watch().listen(events.add);
      await pumpEventQueue();
      expect(events.length, 1);
      expect(events.last.spentOn(now), rp(58000));

      await repo.startAgenda('a_dinner');
      await pumpEventQueue();
      expect(events.length, 2);
      expect(events.last.reservedMinor, rp(50000));

      await repo.completeAgenda(
        agendaId: 'a_dinner',
        mode: AgendaPaymentMode.newPayment,
        actualAmountMinor: rp(30000),
        category: 'cat_food',
      );
      await pumpEventQueue();
      expect(events.length, 3);
      expect(events.last.availableForDay(now), rp(62000));
      await sub.cancel();
    },
  );
}
