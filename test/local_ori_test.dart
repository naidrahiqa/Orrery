import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orrery_v4/features/ledger/data/ledger_repository.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_snapshot.dart';
import 'package:orrery_v4/features/ori/domain/local_ori.dart';
import 'package:orrery_v4/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('en');
    await initializeDateFormatting('id');
  });

  final DateTime now = DateTime(2026, 12, 29, 12, 0);
  late LedgerRepository repo;
  late LedgerSnapshot snapshot;

  setUp(() async {
    repo = LedgerRepository.memory(clock: () => now);
    await repo.seedDemo();
    snapshot = await repo.loadSnapshot();
  });

  tearDown(() async {
    await repo.close();
  });

  test('classifies English and Indonesian intents deterministically', () {
    expect(
      LocalOriResponder.classify('How much budget is left?'),
      OriIntent.budget,
    );
    expect(
      LocalOriResponder.classify('Berapa sisa anggaran?'),
      OriIntent.budget,
    );
    expect(
      LocalOriResponder.classify('Where did my money go?'),
      OriIntent.spending,
    );
    expect(
      LocalOriResponder.classify('Ke mana uangku bulan ini?'),
      OriIntent.spending,
    );
    expect(
      LocalOriResponder.classify('What is my next agenda?'),
      OriIntent.agenda,
    );
    expect(LocalOriResponder.classify('Jadwal berikutnya?'), OriIntent.agenda);
    expect(LocalOriResponder.classify('Hello there'), OriIntent.general);
    expect(LocalOriResponder.classify('   '), OriIntent.general);
  });

  String reply(
    OriIntent intent, {
    required String language,
    bool privacy = false,
  }) {
    final AppLocalizations l10n = lookupAppLocalizations(Locale(language));
    return LocalOriResponder.reply(
      intent: intent,
      snapshot: snapshot,
      now: now,
      languageCode: language,
      l10n: l10n,
      privacy: privacy,
    );
  }

  test('budget reply uses exact localized numbers', () {
    expect(
      reply(OriIntent.budget, language: 'en'),
      'Today’s remaining budget is IDR 92,000 (IDR 58,000 spent, IDR 0 reserved).',
    );
    expect(
      reply(OriIntent.budget, language: 'id'),
      'Sisa anggaran hari ini Rp92.000 (Rp58.000 terpakai, Rp0 dicadangkan).',
    );
  });

  test('spending reply reports monthly total and top category', () {
    expect(
      reply(OriIntent.spending, language: 'en'),
      'This month you have spent IDR 3,520,000. The largest category is Food (IDR 1,400,000).',
    );
    expect(
      reply(OriIntent.spending, language: 'id'),
      'Bulan ini kamu sudah mengeluarkan Rp3.520.000. Kategori terbesar adalah Makan (Rp1.400.000).',
    );
  });

  test('agenda reply picks the next upcoming agenda', () {
    expect(
      reply(OriIntent.agenda, language: 'en'),
      'Your next agenda is Concept presentation at 10:00.',
    );
    expect(
      reply(OriIntent.agenda, language: 'id'),
      'Agenda berikutnya Presentasi konsep pukul 10:00.',
    );
  });

  test('general fallback summarizes available budget and agenda count', () {
    expect(
      reply(OriIntent.general, language: 'en'),
      'I can’t answer open questions without cloud AI yet. Today’s summary: IDR 92,000 available, 3 of 5 agendas done.',
    );
  });

  test('privacy mode masks every amount in all replies', () {
    for (final OriIntent intent in OriIntent.values) {
      final String text = reply(intent, language: 'en', privacy: true);
      expect(text, isNot(contains('92,000')));
      expect(text, isNot(contains('3,520,000')));
      expect(text, isNot(contains('540,000')));
      if (intent != OriIntent.agenda) {
        expect(text, contains('Rp••••••'));
      }
    }
  });

  test('unset budget and empty agendas have honest replies', () async {
    final LedgerRepository empty = LedgerRepository.memory(clock: () => now);
    addTearDown(empty.close);
    await empty.seedLocal();
    final LedgerSnapshot blank = await empty.loadSnapshot();
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      LocalOriResponder.reply(
        intent: OriIntent.budget,
        snapshot: blank,
        now: now,
        languageCode: 'en',
        l10n: l10n,
        privacy: false,
      ),
      'You haven’t set a daily budget yet. Set one on Home to see what is available today.',
    );
    expect(
      LocalOriResponder.reply(
        intent: OriIntent.agenda,
        snapshot: blank,
        now: now,
        languageCode: 'en',
        l10n: l10n,
        privacy: false,
      ),
      'There are no agendas left today.',
    );
    expect(
      LocalOriResponder.reply(
        intent: OriIntent.spending,
        snapshot: blank,
        now: now,
        languageCode: 'en',
        l10n: l10n,
        privacy: false,
      ),
      'There is no spending recorded this month yet.',
    );
  });
}
