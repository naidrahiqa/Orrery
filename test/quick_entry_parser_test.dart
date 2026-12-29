import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/features/composer/domain/quick_entry_parser.dart';
import 'package:orrery_v4/features/ledger/domain/ledger_math.dart';

void main() {
  test('parses Indonesian shorthand expense into food category', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('kopi 25rb');
    expect(draft, isNotNull);
    expect(draft!.amountMinor, 2500000);
    expect(draft.kind, kindExpense);
    expect(draft.title, 'Kopi');
    expect(draft.category, 'cat_food');
  });

  test('parses shortened thousands with k suffix and strips verb', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('bayar listrik 250k');
    expect(draft, isNotNull);
    expect(draft!.amountMinor, 25000000);
    expect(draft.kind, kindExpense);
    expect(draft.category, 'cat_bills');
    expect(draft.title, 'Listrik');
  });

  test('parses grouped plain amount without multiplier', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('nasi goreng 15.000');
    expect(draft, isNotNull);
    expect(draft!.amountMinor, 1500000);
    expect(draft.kind, kindExpense);
    expect(draft.category, 'cat_food');
    expect(draft.title, 'Nasi goreng');
  });

  test('parses decimal millions for shopping expense', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('beli baju 2,5jt');
    expect(draft, isNotNull);
    expect(draft!.amountMinor, 250000000);
    expect(draft.kind, kindExpense);
    expect(draft.category, 'cat_shopping');
    expect(draft.title, 'Baju');
  });

  test('parses income keywords in Indonesian and English', () {
    final QuickEntryDraft? salary = QuickEntryParser.parse('gaji 5jt');
    expect(salary, isNotNull);
    expect(salary!.amountMinor, 500000000);
    expect(salary.kind, kindIncome);
    expect(salary.category, 'cat_salary');
    expect(salary.title, 'Gaji');

    final QuickEntryDraft? bonus = QuickEntryParser.parse('bonus 1.5m');
    expect(bonus, isNotNull);
    expect(bonus!.amountMinor, 150000000);
    expect(bonus.kind, kindIncome);
    expect(bonus.category, 'cat_bonus');
    expect(bonus.title, 'Bonus');
  });

  test('keeps verb-only title readable and falls back to other', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('jajan 10k');
    expect(draft, isNotNull);
    expect(draft!.amountMinor, 1000000);
    expect(draft.kind, kindExpense);
    expect(draft.category, 'cat_food');
    expect(draft.title, 'Jajan');

    final QuickEntryDraft? plain = QuickEntryParser.parse('sesuatu 12000');
    expect(plain, isNotNull);
    expect(plain!.category, 'cat_other');
    expect(plain.title, 'Sesuatu');
  });

  test('returns null when no positive amount is present', () {
    expect(QuickEntryParser.parse(''), isNull);
    expect(QuickEntryParser.parse('kopi saja'), isNull);
    expect(QuickEntryParser.parse('kopi 0'), isNull);
    expect(QuickEntryParser.parse('12:30 meeting'), isNull);
  });

  test('respects expense verb precedence over income keywords', () {
    final QuickEntryDraft? draft = QuickEntryParser.parse('beli hadiah 50rb');
    expect(draft, isNotNull);
    expect(draft!.kind, kindExpense);
    expect(draft.category, 'cat_shopping');
  });
}
