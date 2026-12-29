import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/data/orrery_database.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_exceptions.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';

int rp(int whole) => whole * 100;

void main() {
  final DateTime now = DateTime(2026, 12, 29, 12, 0);
  late LedgerRepository repo;

  setUp(() async {
    repo = LedgerRepository.memory(clock: () => now);
    await repo.seedDemo();
  });

  tearDown(() async {
    await repo.close();
  });

  test('recordTransfer moves balance between wallets as paired legs', () async {
    final LedgerSnapshot before = await repo.loadSnapshot();
    final ({int incomeMinor, int expenseMinor}) totalsBefore = monthTotalsMinor(
      before.entries,
      now,
    );
    final Map<String, int> categoriesBefore = categoryTotalsMinor(
      before.entries,
      now,
    );
    final int spentBefore = before.spentOn(now);

    final String outId = await repo.recordTransfer(
      fromWalletId: 'w_dana',
      toWalletId: 'w_bca',
      amountMinor: rp(100000),
      occurredAt: now,
      note: 'Top up BCA',
    );

    final LedgerSnapshot after = await repo.loadSnapshot();
    expect(after.entries.length, before.entries.length + 2);
    expect(
      after.balanceOfWallet('w_dana'),
      before.balanceOfWallet('w_dana') - rp(100000),
    );
    expect(
      after.balanceOfWallet('w_bca'),
      before.balanceOfWallet('w_bca') + rp(100000),
    );
    expect(after.totalBalanceMinor, before.totalBalanceMinor);
    expect(after.spentOn(now), spentBefore);

    final Entry out = after.entryById(outId)!;
    expect(out.kind, kindTransferOut);
    expect(out.category, transferCategory);
    expect(out.title, '@transfer:out');
    expect(out.note, 'Top up BCA');
    expect(out.voidedAt, isNull);
    final Entry pair = after.entries.firstWhere(
      (Entry entry) => entry.id != outId && entry.source == out.source,
    );
    expect(isTransferSource(out.source), isTrue);
    expect(pair.kind, kindTransferIn);
    expect(pair.title, '@transfer:in');
    expect(pair.walletId, 'w_bca');
    expect(pair.amountMinor, rp(100000));
    expect(pair.occurredAt, now);

    // Transfers never count as income, expense, spending or category totals.
    final ({int incomeMinor, int expenseMinor}) totalsAfter = monthTotalsMinor(
      after.entries,
      now,
    );
    expect(totalsAfter.incomeMinor, totalsBefore.incomeMinor);
    expect(totalsAfter.expenseMinor, totalsBefore.expenseMinor);
    expect(categoryTotalsMinor(after.entries, now), categoriesBefore);
    expect(
      categoryTotalsMinor(after.entries, now).containsKey(transferCategory),
      isFalse,
    );
    expect(
      cashFlowBuckets(after.entries, now)[3].expenseMinor,
      cashFlowBuckets(before.entries, now)[3].expenseMinor,
    );
    expect(
      dailyExpenseTotalsMinor(after.entries, now),
      dailyExpenseTotalsMinor(before.entries, now),
    );
    final List<int> daily = dailyExpenseTotalsMinor(before.entries, now);
    expect(daily.length, 31);
    expect(daily[28], before.spentOn(now));
    expect(
      daily.fold<int>(0, (int a, int b) => a + b),
      totalsBefore.expenseMinor,
    );
  });

  test(
    'voiding one transfer leg voids both and restore brings both back',
    () async {
      final LedgerSnapshot before = await repo.loadSnapshot();
      final String outId = await repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_bca',
        amountMinor: rp(100000),
        occurredAt: now,
      );
      final LedgerSnapshot transferred = await repo.loadSnapshot();
      final String inId = transferred.entries
          .firstWhere(
            (Entry entry) => entry.id != outId && entry.kind == kindTransferIn,
          )
          .id;

      await repo.voidEntry(outId);
      LedgerSnapshot after = await repo.loadSnapshot();
      expect(after.entryById(outId)!.voidedAt, isNotNull);
      expect(after.entryById(inId)!.voidedAt, isNotNull);
      expect(after.balanceOfWallet('w_dana'), before.balanceOfWallet('w_dana'));
      expect(after.balanceOfWallet('w_bca'), before.balanceOfWallet('w_bca'));
      expect(after.totalBalanceMinor, before.totalBalanceMinor);

      await repo.restoreEntry(inId);
      after = await repo.loadSnapshot();
      expect(after.entryById(outId)!.voidedAt, isNull);
      expect(after.entryById(inId)!.voidedAt, isNull);
      expect(
        after.balanceOfWallet('w_dana'),
        before.balanceOfWallet('w_dana') - rp(100000),
      );
      expect(
        after.balanceOfWallet('w_bca'),
        before.balanceOfWallet('w_bca') + rp(100000),
      );
    },
  );

  test(
    'voiding transfer fails atomically when destination already spent it',
    () async {
      final String outId = await repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_cash',
        amountMinor: rp(500000),
        occurredAt: now,
      );
      // Cash now holds 962,000; spend 500,000 so the credit can't be reversed.
      await repo.recordEntry(
        kind: kindExpense,
        title: 'Big purchase',
        category: 'cat_shopping',
        amountMinor: rp(500000),
        walletId: 'w_cash',
        occurredAt: now,
      );
      await expectLater(
        repo.voidEntry(outId),
        throwsA(isA<InsufficientFundsException>()),
      );
      final LedgerSnapshot after = await repo.loadSnapshot();
      for (final Entry entry in after.entries) {
        if (isTransferSource(entry.source)) {
          expect(entry.voidedAt, isNull);
        }
      }
    },
  );

  test('recordTransfer validates wallets and amount', () async {
    final int entriesBefore = (await repo.loadSnapshot()).entries.length;
    await expectLater(
      repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_dana',
        amountMinor: rp(10000),
        occurredAt: now,
      ),
      throwsA(isA<InvalidLedgerInputException>()),
    );
    await expectLater(
      repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_bca',
        amountMinor: 0,
        occurredAt: now,
      ),
      throwsA(isA<InvalidLedgerInputException>()),
    );
    await expectLater(
      repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_missing',
        amountMinor: rp(10000),
        occurredAt: now,
      ),
      throwsA(isA<NotFoundLedgerException>()),
    );
    await expectLater(
      repo.recordTransfer(
        fromWalletId: 'w_dana',
        toWalletId: 'w_bca',
        amountMinor: rp(99999999),
        occurredAt: now,
      ),
      throwsA(isA<InsufficientFundsException>()),
    );
    final LedgerSnapshot after = await repo.loadSnapshot();
    expect(after.entries.length, entriesBefore);
  });
}
