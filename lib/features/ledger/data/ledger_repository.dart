import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/ids.dart';
import '../domain/ledger_exceptions.dart';
import '../domain/ledger_math.dart';
import '../domain/ledger_snapshot.dart';
import 'orrery_database.dart';

/// The single authoritative writer for one Orrery database file.
///
/// All mutations are atomic Drift transactions followed by a fresh snapshot
/// published on [watch]. Widgets never write to the database directly.
class LedgerRepository {
  LedgerRepository._({required OrreryDatabase database, required this.clock})
    : _db = database,
      _changes = StreamController<LedgerSnapshot>.broadcast();

  factory LedgerRepository.memory({DateTime Function()? clock}) =>
      LedgerRepository._(
        database: OrreryDatabase(NativeDatabase.memory()),
        clock: clock ?? DateTime.now,
      );

  factory LedgerRepository.open({
    required String name,
    required Future<Directory> Function() directory,
    DateTime Function()? clock,
  }) {
    final OrreryDatabase database = OrreryDatabase(
      LazyDatabase(() async {
        final Directory dir = await directory();
        await dir.create(recursive: true);
        final File file = File(p.join(dir.path, '$name.sqlite'));
        return NativeDatabase.createInBackground(file);
      }),
    );
    return LedgerRepository._(database: database, clock: clock ?? DateTime.now);
  }

  final OrreryDatabase _db;
  final DateTime Function() clock;
  final StreamController<LedgerSnapshot> _changes;

  static int _idr(int whole) => whole * Money.minorPerMajor;

  /// Emits the current snapshot and then a fresh snapshot after every write.
  Stream<LedgerSnapshot> watch() async* {
    yield await loadSnapshot();
    yield* _changes.stream;
  }

  Future<LedgerSnapshot> loadSnapshot() {
    return _db.transaction(() async {
      final Profile? profile = await (_db.select(
        _db.profiles,
      )..limit(1)).getSingleOrNull();
      final List<Wallet> wallets =
          await (_db.select(_db.wallets)
                ..where((Wallets t) => t.archived.equals(false))
                ..orderBy(<OrderClauseGenerator<$WalletsTable>>[
                  (t) => OrderingTerm.asc(t.sortOrder),
                  (t) => OrderingTerm.asc(t.createdAt),
                ]))
              .get();
      final List<Agenda> agendas =
          await (_db.select(_db.agendas)
                ..orderBy(<OrderClauseGenerator<$AgendasTable>>[
                  (t) => OrderingTerm.asc(t.startsAt),
                  (t) => OrderingTerm.asc(t.sortOrder),
                ]))
              .get();
      final List<Entry> entries =
          await (_db.select(_db.entries)
                ..orderBy(<OrderClauseGenerator<$EntriesTable>>[
                  (t) => OrderingTerm.desc(t.occurredAt),
                  (t) => OrderingTerm.desc(t.createdAt),
                ]))
              .get();
      final List<Settlement> settlements = await _db
          .select(_db.settlements)
          .get();
      return LedgerSnapshot(
        profile: profile,
        wallets: wallets,
        agendas: agendas,
        entries: entries,
        settlements: settlements,
      );
    });
  }

  Future<void> _publish() async {
    if (_changes.isClosed) return;
    final LedgerSnapshot snapshot = await loadSnapshot();
    if (!_changes.isClosed) _changes.add(snapshot);
  }

  Future<void> _clearAll() async {
    await _db.delete(_db.settlements).go();
    await _db.delete(_db.entries).go();
    await _db.delete(_db.agendas).go();
    await _db.delete(_db.wallets).go();
    await _db.delete(_db.profiles).go();
  }

  /// Replaces the database with the V4 sample dataset. Values match the
  /// native business-logic examples: daily limit 150,000; today’s spending
  /// 58,000; available 92,000; DANA 2,480,000; total 12,480,000; monthly
  /// spending 3,520,000; 3 of 5 agendas done with a 50,000 dinner reservation
  /// available to start.
  Future<void> seedDemo() async {
    final DateTime now = clock();
    final DateTime today = dateOnly(now);
    final int todayDay = today.day;

    DateTime earlier(int preferredDay, int hour, int minute) {
      int day = preferredDay;
      if (todayDay > 1) {
        if (day >= todayDay) day = todayDay - 1;
        if (day < 1) day = 1;
      } else {
        day = 1;
      }
      return DateTime(today.year, today.month, day, hour, minute);
    }

    DateTime atToday(int hour, int minute) =>
        DateTime(today.year, today.month, today.day, hour, minute);

    await _db.transaction(() async {
      await _clearAll();
      await _db
          .into(_db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: 'owner',
              name: 'Faqih',
              dataMode: 'demo',
              createdAt: now,
              dailyLimitMinor: Value<int>(_idr(150000)),
            ),
          );

      await _db
          .into(_db.wallets)
          .insert(
            WalletsCompanion.insert(
              id: 'w_dana',
              name: 'DANA',
              openingMinor: _idr(2738000),
              type: 'ewallet',
              colorKey: 'ocean',
              sortOrder: const Value<int>(0),
              createdAt: now,
            ),
          );
      await _db
          .into(_db.wallets)
          .insert(
            WalletsCompanion.insert(
              id: 'w_bca',
              name: 'BCA',
              openingMinor: _idr(4800000),
              type: 'bank',
              colorKey: 'violet',
              sortOrder: const Value<int>(1),
              createdAt: now,
            ),
          );
      await _db
          .into(_db.wallets)
          .insert(
            WalletsCompanion.insert(
              id: 'w_cash',
              name: '@seed:wallet_cash',
              openingMinor: _idr(462000),
              type: 'cash',
              colorKey: 'forest',
              sortOrder: const Value<int>(2),
              createdAt: now,
            ),
          );

      Future<void> addDoneAgenda(
        String id,
        String titleKey,
        int hour,
        int minute,
      ) async {
        final DateTime at = atToday(hour, minute);
        await _db
            .into(_db.agendas)
            .insert(
              AgendasCompanion.insert(
                id: id,
                title: titleKey,
                day: dayKey(today),
                startsAt: at,
                walletId: const Value<String?>(null),
                stage: const Value<String>(stageDone),
                sortOrder: const Value<int>(0),
                createdAt: now,
              ),
            );
        await _db
            .into(_db.settlements)
            .insert(
              SettlementsCompanion.insert(
                agendaId: id,
                entryId: const Value<String?>(null),
                completedAt: at.add(const Duration(minutes: 20)),
              ),
            );
      }

      await addDoneAgenda('a_standup', '@seed:agenda_standup', 7, 0);
      await addDoneAgenda('a_review', '@seed:agenda_review', 8, 0);
      await addDoneAgenda('a_report', '@seed:agenda_report', 9, 0);

      await _db
          .into(_db.agendas)
          .insert(
            AgendasCompanion.insert(
              id: 'a_kickoff',
              title: '@seed:agenda_kickoff',
              day: dayKey(today),
              startsAt: atToday(10, 0),
              walletId: const Value<String?>('w_bca'),
              stage: const Value<String>(stagePlanned),
              sortOrder: const Value<int>(1),
              createdAt: now,
            ),
          );
      await _db
          .into(_db.agendas)
          .insert(
            AgendasCompanion.insert(
              id: 'a_dinner',
              title: '@seed:agenda_dinner',
              day: dayKey(today),
              startsAt: atToday(19, 0),
              estimateMinor: Value<int>(_idr(50000)),
              walletId: const Value<String?>('w_dana'),
              stage: const Value<String>(stagePlanned),
              sortOrder: const Value<int>(2),
              createdAt: now,
            ),
          );

      Future<void> addEntry({
        required String id,
        required String walletId,
        required String title,
        required String category,
        required int amountWhole,
        required String kind,
        required DateTime occurredAt,
      }) async {
        await _db
            .into(_db.entries)
            .insert(
              EntriesCompanion.insert(
                id: id,
                walletId: walletId,
                title: title,
                category: category,
                amountMinor: _idr(amountWhole),
                kind: kind,
                day: dayKey(occurredAt),
                occurredAt: occurredAt,
                source: const Value<String>('demo'),
                createdAt: now,
              ),
            );
      }

      // Monthly income and earlier expenses (sum 3,462,000; with today’s
      // 58,000 the month total is 3,520,000).
      await addEntry(
        id: 'e_salary',
        walletId: 'w_bca',
        title: '@seed:tx_salary',
        category: 'cat_salary',
        amountWhole: 8000000,
        kind: kindIncome,
        occurredAt: earlier(1, 6, 0),
      );
      await addEntry(
        id: 'e_rent',
        walletId: 'w_bca',
        title: '@seed:tx_rent',
        category: 'cat_home',
        amountWhole: 1000000,
        kind: kindExpense,
        occurredAt: earlier(3, 8, 0),
      );
      await addEntry(
        id: 'e_groceries',
        walletId: 'w_bca',
        title: '@seed:tx_monthly_groceries',
        category: 'cat_food',
        amountWhole: 1160000,
        kind: kindExpense,
        occurredAt: earlier(4, 17, 0),
      );
      await addEntry(
        id: 'e_fuel',
        walletId: 'w_bca',
        title: '@seed:tx_fuel',
        category: 'cat_transport',
        amountWhole: 300000,
        kind: kindExpense,
        occurredAt: earlier(5, 7, 30),
      );
      await addEntry(
        id: 'e_electricity',
        walletId: 'w_bca',
        title: '@seed:tx_electricity',
        category: 'cat_other',
        amountWhole: 120000,
        kind: kindExpense,
        occurredAt: earlier(6, 10, 0),
      );
      await addEntry(
        id: 'e_lunch',
        walletId: 'w_bca',
        title: '@seed:tx_office_lunch',
        category: 'cat_food',
        amountWhole: 200000,
        kind: kindExpense,
        occurredAt: earlier(7, 12, 15),
      );
      await addEntry(
        id: 'e_transport',
        walletId: 'w_bca',
        title: '@seed:tx_public_transport',
        category: 'cat_transport',
        amountWhole: 482000,
        kind: kindExpense,
        occurredAt: earlier(8, 9, 0),
      );
      await addEntry(
        id: 'e_snack',
        walletId: 'w_dana',
        title: '@seed:tx_snack',
        category: 'cat_other',
        amountWhole: 200000,
        kind: kindExpense,
        occurredAt: earlier(20, 15, 30),
      );

      // Today: 16,000 + 18,000 + 24,000 = 58,000 from DANA.
      await addEntry(
        id: 'e_breakfast',
        walletId: 'w_dana',
        title: '@seed:tx_breakfast',
        category: 'cat_food',
        amountWhole: 16000,
        kind: kindExpense,
        occurredAt: atToday(7, 30),
      );
      await addEntry(
        id: 'e_gojek',
        walletId: 'w_dana',
        title: 'Gojek',
        category: 'cat_transport',
        amountWhole: 18000,
        kind: kindExpense,
        occurredAt: atToday(8, 45),
      );
      await addEntry(
        id: 'e_coffee',
        walletId: 'w_dana',
        title: 'Kopi Tuku',
        category: 'cat_food',
        amountWhole: 24000,
        kind: kindExpense,
        occurredAt: atToday(9, 15),
      );
    });
    await _publish();
  }

  /// Empty local profile. No wallets, entries, or sample data are created.
  Future<void> seedLocal() async {
    final DateTime now = clock();
    await _db.transaction(() async {
      await _clearAll();
      await _db
          .into(_db.profiles)
          .insert(
            ProfilesCompanion.insert(
              id: 'owner',
              name: '',
              dataMode: 'local',
              createdAt: now,
            ),
          );
    });
    await _publish();
  }

  Future<String> addWallet({
    required String name,
    required int openingMinor,
    required String type,
    required String colorKey,
  }) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const InvalidLedgerInputException('wallet name required');
    }
    if (openingMinor < 0 || !Money.isValidMinor(openingMinor)) {
      throw const InvalidLedgerInputException('invalid opening balance');
    }
    if (!walletTypes.contains(type)) {
      throw const InvalidLedgerInputException('invalid wallet type');
    }
    if (!walletColorKeys.contains(colorKey)) {
      throw const InvalidLedgerInputException('invalid wallet color');
    }
    final DateTime now = clock();
    final String id = newId('wallet');
    await _db.transaction(() async {
      final List<Wallet> existing = await _db.select(_db.wallets).get();
      await _db
          .into(_db.wallets)
          .insert(
            WalletsCompanion.insert(
              id: id,
              name: cleanName,
              openingMinor: openingMinor,
              type: type,
              colorKey: colorKey,
              sortOrder: Value<int>(existing.length),
              createdAt: now,
            ),
          );
    });
    await _publish();
    return id;
  }

  Future<void> setDailyLimit(int limitMinor) async {
    if (limitMinor <= 0 || !Money.isValidMinor(limitMinor)) {
      throw const InvalidLedgerInputException('invalid daily limit');
    }
    await _db.transaction(() async {
      final Profile? profile = await (_db.select(
        _db.profiles,
      )..limit(1)).getSingleOrNull();
      if (profile == null) {
        throw const NotFoundLedgerException('profile missing');
      }
      await (_db.update(_db.profiles)
            ..where((Profiles t) => t.id.equals(profile.id)))
          .write(ProfilesCompanion(dailyLimitMinor: Value<int>(limitMinor)));
    });
    await _publish();
  }

  Future<String> recordEntry({
    required String kind,
    required String title,
    required String category,
    required int amountMinor,
    required String walletId,
    required DateTime occurredAt,
    String note = '',
  }) async {
    final String cleanTitle = title.trim();
    final String cleanCategory = category.trim();
    final String cleanNote = note.trim();
    if (kind != kindExpense && kind != kindIncome) {
      throw const InvalidLedgerInputException('invalid entry kind');
    }
    if (amountMinor <= 0 || !Money.isValidMinor(amountMinor)) {
      throw const InvalidLedgerInputException('invalid amount');
    }
    if (cleanTitle.isEmpty || cleanCategory.isEmpty) {
      throw const InvalidLedgerInputException('incomplete entry');
    }
    final DateTime now = clock();
    final String id = newId('entry');
    await _db.transaction(() async {
      final Wallet? wallet =
          await (_db.select(_db.wallets)..where(
                (Wallets t) => t.id.equals(walletId) & t.archived.equals(false),
              ))
              .getSingleOrNull();
      if (wallet == null) {
        throw const NotFoundLedgerException('wallet missing');
      }
      if (kind == kindExpense) {
        final List<Entry> entries = await _db.select(_db.entries).get();
        final int balance = walletBalanceMinor(wallet, entries);
        if (subtractMinor(balance, amountMinor) < 0) {
          throw const InsufficientFundsException();
        }
      }
      await _db
          .into(_db.entries)
          .insert(
            EntriesCompanion.insert(
              id: id,
              walletId: walletId,
              title: cleanTitle,
              category: cleanCategory,
              amountMinor: amountMinor,
              kind: kind,
              day: dayKey(occurredAt),
              occurredAt: occurredAt,
              note: Value<String>(cleanNote),
              source: const Value<String>('manual'),
              createdAt: now,
            ),
          );
    });
    await _publish();
    return id;
  }

  Future<String> recordTransfer({
    required String fromWalletId,
    required String toWalletId,
    required int amountMinor,
    required DateTime occurredAt,
    String note = '',
  }) async {
    final String cleanNote = note.trim();
    if (fromWalletId == toWalletId) {
      throw const InvalidLedgerInputException('transfer requires two wallets');
    }
    if (amountMinor <= 0 || !Money.isValidMinor(amountMinor)) {
      throw const InvalidLedgerInputException('invalid amount');
    }
    final DateTime now = clock();
    final String groupId = newId('transfer');
    final String outId = newId('entry');
    final String inId = newId('entry');
    final String source = '$transferSourcePrefix$groupId';
    await _db.transaction(() async {
      final Wallet? from =
          await (_db.select(_db.wallets)..where(
                (Wallets t) =>
                    t.id.equals(fromWalletId) & t.archived.equals(false),
              ))
              .getSingleOrNull();
      final Wallet? to =
          await (_db.select(_db.wallets)..where(
                (Wallets t) =>
                    t.id.equals(toWalletId) & t.archived.equals(false),
              ))
              .getSingleOrNull();
      if (from == null || to == null) {
        throw const NotFoundLedgerException('wallet missing');
      }
      final List<Entry> entries = await _db.select(_db.entries).get();
      final int balance = walletBalanceMinor(from, entries);
      if (subtractMinor(balance, amountMinor) < 0) {
        throw const InsufficientFundsException();
      }
      Future<void> insertLeg({
        required String id,
        required String walletId,
        required String title,
        required String kind,
      }) async {
        await _db
            .into(_db.entries)
            .insert(
              EntriesCompanion.insert(
                id: id,
                walletId: walletId,
                title: title,
                category: transferCategory,
                amountMinor: amountMinor,
                kind: kind,
                day: dayKey(occurredAt),
                occurredAt: occurredAt,
                note: Value<String>(cleanNote),
                source: Value<String>(source),
                createdAt: now,
              ),
            );
      }

      await insertLeg(
        id: outId,
        walletId: fromWalletId,
        title: '@transfer:out',
        kind: kindTransferOut,
      );
      await insertLeg(
        id: inId,
        walletId: toWalletId,
        title: '@transfer:in',
        kind: kindTransferIn,
      );
    });
    await _publish();
    return outId;
  }

  Future<void> voidEntry(String entryId) async {
    final DateTime now = clock();
    bool changed = false;
    await _db.transaction(() async {
      final Entry? entry = await (_db.select(
        _db.entries,
      )..where((Entries t) => t.id.equals(entryId))).getSingleOrNull();
      if (entry == null) {
        throw const NotFoundLedgerException('entry missing');
      }
      if (entry.voidedAt != null) return;
      final List<Settlement> linked = await (_db.select(
        _db.settlements,
      )..where((Settlements t) => t.entryId.equals(entryId))).get();
      if (linked.isNotEmpty) {
        throw const LinkedEntryException('entry linked to agenda');
      }
      if (isTransferSource(entry.source)) {
        final List<Entry> pair = await (_db.select(
          _db.entries,
        )..where((Entries t) => t.source.equals(entry.source))).get();
        final List<Entry> active = pair
            .where((Entry e) => e.voidedAt == null)
            .toList();
        if (active.isEmpty) return;
        // Reverse the incoming leg first: the destination wallet must still be
        // able to give the credited amount back.
        for (final Entry leg in active) {
          if (leg.kind != kindTransferIn) continue;
          final Wallet? wallet = await (_db.select(
            _db.wallets,
          )..where((Wallets t) => t.id.equals(leg.walletId))).getSingleOrNull();
          if (wallet == null) {
            throw const NotFoundLedgerException('wallet missing');
          }
          final List<Entry> entries = await _db.select(_db.entries).get();
          final int balance = walletBalanceMinor(wallet, entries);
          if (subtractMinor(balance, leg.amountMinor) < 0) {
            throw const InsufficientFundsException();
          }
        }
        await (_db.update(_db.entries)
              ..where((Entries t) => t.source.equals(entry.source)))
            .write(EntriesCompanion(voidedAt: Value<DateTime?>(now)));
        changed = true;
        return;
      }
      if (entry.kind == kindIncome) {
        final Wallet? wallet = await (_db.select(
          _db.wallets,
        )..where((Wallets t) => t.id.equals(entry.walletId))).getSingleOrNull();
        if (wallet != null) {
          final List<Entry> entries = await _db.select(_db.entries).get();
          final int balance = walletBalanceMinor(wallet, entries);
          if (subtractMinor(balance, entry.amountMinor) < 0) {
            throw const InsufficientFundsException();
          }
        }
      }
      await (_db.update(_db.entries)
            ..where((Entries t) => t.id.equals(entryId)))
          .write(EntriesCompanion(voidedAt: Value<DateTime?>(now)));
      changed = true;
    });
    if (changed) await _publish();
  }

  Future<void> restoreEntry(String entryId) async {
    bool changed = false;
    await _db.transaction(() async {
      final Entry? entry = await (_db.select(
        _db.entries,
      )..where((Entries t) => t.id.equals(entryId))).getSingleOrNull();
      if (entry == null) {
        throw const NotFoundLedgerException('entry missing');
      }
      if (entry.voidedAt == null) return;
      if (isTransferSource(entry.source)) {
        final List<Entry> pair = await (_db.select(
          _db.entries,
        )..where((Entries t) => t.source.equals(entry.source))).get();
        final List<Entry> voided = pair
            .where((Entry e) => e.voidedAt != null)
            .toList();
        if (voided.isEmpty) return;
        for (final Entry leg in voided) {
          if (leg.kind != kindTransferOut) continue;
          final Wallet? wallet = await (_db.select(
            _db.wallets,
          )..where((Wallets t) => t.id.equals(leg.walletId))).getSingleOrNull();
          if (wallet == null) {
            throw const NotFoundLedgerException('wallet missing');
          }
          final List<Entry> entries = await _db.select(_db.entries).get();
          final int balance = walletBalanceMinor(wallet, entries);
          if (subtractMinor(balance, leg.amountMinor) < 0) {
            throw const InsufficientFundsException();
          }
        }
        await (_db.update(_db.entries)
              ..where((Entries t) => t.source.equals(entry.source)))
            .write(EntriesCompanion(voidedAt: const Value<DateTime?>(null)));
        changed = true;
        return;
      }
      if (entry.kind == kindExpense) {
        final Wallet? wallet = await (_db.select(
          _db.wallets,
        )..where((Wallets t) => t.id.equals(entry.walletId))).getSingleOrNull();
        if (wallet == null) {
          throw const NotFoundLedgerException('wallet missing');
        }
        final List<Entry> entries = await _db.select(_db.entries).get();
        final int balance = walletBalanceMinor(wallet, entries);
        if (subtractMinor(balance, entry.amountMinor) < 0) {
          throw const InsufficientFundsException();
        }
      }
      await (_db.update(_db.entries)
            ..where((Entries t) => t.id.equals(entryId)))
          .write(EntriesCompanion(voidedAt: const Value<DateTime?>(null)));
      changed = true;
    });
    if (changed) await _publish();
  }

  Future<String> addAgenda({
    required String title,
    required DateTime startsAt,
    required int estimateMinor,
    String? walletId,
  }) async {
    final String cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw const InvalidLedgerInputException('agenda title required');
    }
    if (estimateMinor < 0 || !Money.isValidMinor(estimateMinor)) {
      throw const InvalidLedgerInputException('invalid estimate');
    }
    if (estimateMinor > 0 && walletId == null) {
      throw const InvalidLedgerInputException('wallet required for estimate');
    }
    final DateTime now = clock();
    final String id = newId('agenda');
    await _db.transaction(() async {
      if (walletId != null) {
        final Wallet? wallet =
            await (_db.select(_db.wallets)..where(
                  (Wallets t) =>
                      t.id.equals(walletId) & t.archived.equals(false),
                ))
                .getSingleOrNull();
        if (wallet == null) {
          throw const NotFoundLedgerException('wallet missing');
        }
      }
      final List<Agenda> existing = await _db.select(_db.agendas).get();
      await _db
          .into(_db.agendas)
          .insert(
            AgendasCompanion.insert(
              id: id,
              title: cleanTitle,
              day: dayKey(startsAt),
              startsAt: startsAt,
              estimateMinor: Value<int>(estimateMinor),
              walletId: Value<String?>(walletId),
              stage: const Value<String>(stagePlanned),
              sortOrder: Value<int>(existing.length),
              createdAt: now,
            ),
          );
    });
    await _publish();
    return id;
  }

  Future<void> startAgenda(String agendaId) async {
    await _db.transaction(() async {
      final Agenda? agenda = await (_db.select(
        _db.agendas,
      )..where((Agendas t) => t.id.equals(agendaId))).getSingleOrNull();
      if (agenda == null) {
        throw const NotFoundLedgerException('agenda missing');
      }
      if (agenda.stage != stagePlanned) {
        throw const AgendaStateException('agenda is not planned');
      }
      if (agenda.estimateMinor > 0 && agenda.walletId == null) {
        throw const InvalidLedgerInputException('wallet missing for estimate');
      }
      if (agenda.walletId != null) {
        final Wallet? wallet =
            await (_db.select(_db.wallets)..where(
                  (Wallets t) =>
                      t.id.equals(agenda.walletId!) & t.archived.equals(false),
                ))
                .getSingleOrNull();
        if (wallet == null) {
          throw const NotFoundLedgerException('wallet missing');
        }
      }
      await (_db.update(_db.agendas)
            ..where((Agendas t) => t.id.equals(agendaId)))
          .write(const AgendasCompanion(stage: Value<String>(stageRunning)));
    });
    await _publish();
  }

  Future<void> pauseAgenda(String agendaId) async {
    await _db.transaction(() async {
      final Agenda? agenda = await (_db.select(
        _db.agendas,
      )..where((Agendas t) => t.id.equals(agendaId))).getSingleOrNull();
      if (agenda == null) {
        throw const NotFoundLedgerException('agenda missing');
      }
      if (agenda.stage != stageRunning) {
        throw const AgendaStateException('agenda is not running');
      }
      await (_db.update(_db.agendas)
            ..where((Agendas t) => t.id.equals(agendaId)))
          .write(const AgendasCompanion(stage: Value<String>(stagePlanned)));
    });
    await _publish();
  }

  /// Completes a running agenda atomically. Returns the linked/created entry
  /// id, or null when completed without spending. Idempotent when a settlement
  /// already exists for the agenda.
  Future<String?> completeAgenda({
    required String agendaId,
    required AgendaPaymentMode mode,
    int actualAmountMinor = 0,
    String category = '',
    String? existingEntryId,
  }) async {
    final DateTime now = clock();
    String? resultEntryId;
    bool changed = false;
    await _db.transaction(() async {
      final Agenda? agenda = await (_db.select(
        _db.agendas,
      )..where((Agendas t) => t.id.equals(agendaId))).getSingleOrNull();
      if (agenda == null) {
        throw const NotFoundLedgerException('agenda missing');
      }
      final Settlement? prior =
          await (_db.select(_db.settlements)
                ..where((Settlements t) => t.agendaId.equals(agendaId)))
              .getSingleOrNull();
      if (prior != null) {
        resultEntryId = prior.entryId;
        return;
      }
      if (agenda.stage != stageRunning) {
        throw const AgendaStateException('agenda is not running');
      }

      String? linkedEntryId;
      switch (mode) {
        case AgendaPaymentMode.newPayment:
          if (actualAmountMinor < 0 || !Money.isValidMinor(actualAmountMinor)) {
            throw const InvalidLedgerInputException('invalid actual amount');
          }
          if (actualAmountMinor > 0) {
            final String cleanCategory = category.trim();
            if (cleanCategory.isEmpty || agenda.walletId == null) {
              throw const InvalidLedgerInputException('payment incomplete');
            }
            final Wallet? wallet =
                await (_db.select(_db.wallets)..where(
                      (Wallets t) =>
                          t.id.equals(agenda.walletId!) &
                          t.archived.equals(false),
                    ))
                    .getSingleOrNull();
            if (wallet == null) {
              throw const NotFoundLedgerException('wallet missing');
            }
            final List<Entry> entries = await _db.select(_db.entries).get();
            final int balance = walletBalanceMinor(wallet, entries);
            if (subtractMinor(balance, actualAmountMinor) < 0) {
              throw const InsufficientFundsException();
            }
            linkedEntryId = newId('entry');
            await _db
                .into(_db.entries)
                .insert(
                  EntriesCompanion.insert(
                    id: linkedEntryId,
                    walletId: agenda.walletId!,
                    title: agenda.title,
                    category: cleanCategory,
                    amountMinor: actualAmountMinor,
                    kind: kindExpense,
                    day: agenda.day,
                    occurredAt: now,
                    source: const Value<String>('agenda'),
                    createdAt: now,
                  ),
                );
          }
        case AgendaPaymentMode.existing:
          final String? candidateId = existingEntryId;
          if (candidateId == null) {
            throw const InvalidLedgerInputException('existing entry required');
          }
          final Entry? entry = await (_db.select(
            _db.entries,
          )..where((Entries t) => t.id.equals(candidateId))).getSingleOrNull();
          if (entry == null ||
              entry.voidedAt != null ||
              entry.kind != kindExpense ||
              agenda.walletId == null ||
              entry.walletId != agenda.walletId ||
              entry.day != agenda.day) {
            throw const InvalidLedgerInputException('existing entry invalid');
          }
          final List<Settlement> alreadyLinked = await (_db.select(
            _db.settlements,
          )..where((Settlements t) => t.entryId.equals(entry.id))).get();
          if (alreadyLinked.isNotEmpty) {
            throw const LinkedEntryException('entry already linked');
          }
          linkedEntryId = entry.id;
        case AgendaPaymentMode.none:
          linkedEntryId = null;
      }

      await (_db.update(_db.agendas)
            ..where((Agendas t) => t.id.equals(agendaId)))
          .write(const AgendasCompanion(stage: Value<String>(stageDone)));
      await _db
          .into(_db.settlements)
          .insert(
            SettlementsCompanion.insert(
              agendaId: agendaId,
              entryId: Value<String?>(linkedEntryId),
              completedAt: now,
            ),
          );
      resultEntryId = linkedEntryId;
      changed = true;
    });
    if (changed) await _publish();
    return resultEntryId;
  }

  Future<void> close() async {
    await _changes.close();
    await _db.close();
  }
}
