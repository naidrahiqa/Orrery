import 'package:flutter_test/flutter_test.dart';
import 'package:orrery_v4/core/formatting/money.dart';

void main() {
  group('Money digit parsing', () {
    test('converts whole rupiah digits to minor units without floats', () {
      expect(Money.wholeDigitsToMinor('150000'), 15000000);
      expect(Money.wholeDigitsToMinor('00042'), 4200);
      expect(Money.wholeDigitsToMinor(''), 0);
      expect(Money.wholeDigits('Rp 1.500'), 1500);
    });

    test('accepts up to twelve whole digits and rejects more', () {
      expect(Money.wholeDigitsToMinor('999999999999'), 99999999999900);
      expect(Money.wholeDigitsToMinor('1000000000000'), isNull);
      expect(Money.wholeDigits('123456789012'), 123456789012);
      expect(Money.wholeDigits('1234567890123'), isNull);
      expect(Money.isValidMinor(Money.maxMinorUnits), isTrue);
      expect(Money.isValidMinor(Money.maxMinorUnits + 1), isFalse);
    });

    test('formats editable whole values with exact fraction', () {
      expect(Money.minorToEditableWhole(15000000), '150000');
      expect(Money.minorToEditableWhole(4200050), '42000.50');
    });
  });

  group('Money locale formatting', () {
    test('Indonesian uses Rp and dot grouping', () {
      expect(Money.format(4200000, 'id'), 'Rp42.000');
      expect(Money.format(0, 'id'), 'Rp0');
      expect(Money.format(1234567890000, 'id'), 'Rp12.345.678.900');
      expect(Money.format(-4200000, 'id'), '−Rp42.000');
      expect(Money.format(4200000, 'id', showPlus: true), '+Rp42.000');
    });

    test('English uses IDR and comma grouping', () {
      expect(Money.format(4200000, 'en'), 'IDR 42,000');
      expect(Money.format(0, 'en'), 'IDR 0');
      expect(Money.format(1234567890000, 'en'), 'IDR 12,345,678,900');
      expect(Money.format(-4200000, 'en'), '−IDR 42,000');
      expect(Money.format(4200000, 'en', showPlus: true), '+IDR 42,000');
    });

    test('never truncates non-zero fractional minor units', () {
      expect(Money.format(4200050, 'id'), 'Rp42.000,50');
      expect(Money.format(4200050, 'en'), 'IDR 42,000.50');
      expect(Money.format(5, 'id'), 'Rp0,05');
      expect(Money.format(-5, 'en'), '−IDR 0.05');
    });
  });
}
