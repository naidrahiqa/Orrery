/// Authoritative money helpers.
///
/// Every amount in Orrery V4 is stored as an integer number of minor units
/// (1/100 of the currency unit). No binary floating-point value is ever used
/// to store, validate, or compute money. The formatter below uses integer
/// division and string grouping only.
abstract final class Money {
  static const int minorPerMajor = 100;
  static const int maxMinorUnits = 9000000000000000;
  static const int maxWholeDigits = 12;

  static bool isValidMinor(int value) => value.abs() <= maxMinorUnits;

  /// Converts a whole-currency digit string (for example keypad or dialog
  /// input) to minor units. Returns `null` when the input is too large or not
  /// a valid number.
  static int? wholeDigitsToMinor(String raw) {
    final String clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.isEmpty) return 0;
    final String trimmed = clean.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (trimmed.length > maxWholeDigits) return null;
    final int? whole = int.tryParse(trimmed);
    if (whole == null) return null;
    if (whole > maxMinorUnits ~/ minorPerMajor) return null;
    final int minor = whole * minorPerMajor;
    return minor > maxMinorUnits ? null : minor;
  }

  /// Parses a whole-currency digit string without accepting overflow.
  static int? wholeDigits(String raw) {
    final int? minor = wholeDigitsToMinor(raw);
    return minor == null ? null : minor ~/ minorPerMajor;
  }

  /// Formats an editable field value without grouping (for pre-filling form
  /// fields). Stored values created by the UI are whole currency units.
  static String minorToEditableWhole(int minorUnits) {
    final int abs = minorUnits.abs();
    final int whole = abs ~/ minorPerMajor;
    final int frac = abs % minorPerMajor;
    final String sign = minorUnits < 0 ? '-' : '';
    if (frac == 0) return '$sign$whole';
    return '$sign$whole.${frac.toString().padLeft(2, '0')}';
  }

  /// Groups a non-negative integer digit string using `.` (id) or `,` (en).
  static String groupDigits(String digits, {required bool comma}) {
    final String clean = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (clean.isEmpty) return '0';
    final String separator = comma ? ',' : '.';
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < clean.length; i++) {
      final int fromEnd = clean.length - i;
      if (i > 0 && fromEnd % 3 == 0) out.write(separator);
      out.write(clean[i]);
    }
    return out.toString();
  }

  /// Locale-aware currency formatting. Indonesian uses `Rp42.000`; English
  /// uses `IDR 42,000`. Negative values use the typographic minus sign.
  /// Non-zero fractional minor units are never truncated.
  static String format(
    int minorUnits,
    String languageCode, {
    bool showPlus = false,
    String currency = 'IDR',
  }) {
    final bool english = languageCode == 'en';
    final bool negative = minorUnits < 0;
    final int abs = minorUnits.abs();
    final int whole = abs ~/ minorPerMajor;
    final int fraction = abs % minorPerMajor;
    final String grouped = groupDigits(whole.toString(), comma: english);
    final String symbol;
    if (currency == 'IDR') {
      symbol = english ? 'IDR ' : 'Rp';
    } else {
      symbol = english ? '$currency ' : '$currency ';
    }
    final String fractional;
    if (fraction == 0) {
      fractional = '';
    } else if (english) {
      fractional = '.${fraction.toString().padLeft(2, '0')}';
    } else {
      fractional = ',${fraction.toString().padLeft(2, '0')}';
    }
    final String sign;
    if (negative) {
      sign = '−';
    } else if (showPlus && minorUnits > 0) {
      sign = '+';
    } else {
      sign = '';
    }
    return '$sign$symbol$grouped$fractional';
  }
}
