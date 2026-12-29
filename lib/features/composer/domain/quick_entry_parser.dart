import '../../../core/formatting/money.dart';
import '../../ledger/domain/ledger_math.dart';

/// Result of parsing a short natural-language entry such as
/// “kopi 25rb” or “salary 5m”. Pure Dart, deterministic and offline.
class QuickEntryDraft {
  const QuickEntryDraft({
    required this.amountMinor,
    required this.kind,
    required this.title,
    required this.category,
  });

  final int amountMinor;
  final String kind;
  final String title;
  final String category;
}

/// Small local parser behind Quick Add → Type. It never calls the network;
/// when it cannot find an amount it returns null and the UI explains why.
abstract final class QuickEntryParser {
  static final RegExp _multiplier = RegExp(
    r'(?:rp\.?\s*)?(\d{1,12}(?:[.,]\d+)?)\s*(rb|ribu|k|jt|juta|mio|m)(?![a-z])',
  );

  static final RegExp _plain = RegExp(
    r'(?:rp\.?\s*)?(\d{1,3}(?:[.,]\d{3})+|\d{1,12})(?:[.,]-)?',
  );

  static final RegExp _expenseVerb = RegExp(
    r'(^|[^a-z])(beli|bayar|buat|spent|spend|paid|pay|buy|bought|expense|pengeluaran|keluar|habis|jajan)([^a-z]|$)',
  );

  static final RegExp _incomeWord = RegExp(
    r'(^|[^a-z])(gaji|salary|upah|wage|payroll|bonus|thr|tunjangan|komisi|commission|lembur|overtime|pemasukan|income|masuk|terima|diterima|received|freelance|dividen|dividend|bunga|cashback|refund|hadiah|gift|menang|won)([^a-z]|$)',
  );

  static const Map<String, int> _multipliers = <String, int>{
    'rb': 1000,
    'ribu': 1000,
    'k': 1000,
    'jt': 1000000,
    'juta': 1000000,
    'mio': 1000000,
    'm': 1000000,
  };

  static const List<String> _expenseCategories = <String>[
    'cat_bills',
    'cat_transport',
    'cat_food',
    'cat_health',
    'cat_home',
    'cat_fun',
    'cat_shopping',
  ];

  static const Map<String, List<String>> _expenseKeywords =
      <String, List<String>>{
        'cat_bills': <String>[
          'tagihan',
          'listrik',
          'token',
          'air',
          'pdam',
          'internet',
          'wifi',
          'pulsa',
          'paket data',
          'langganan',
          'subscription',
          'netflix',
          'spotify',
          'youtube premium',
          'bill',
          'bills',
          'electricity',
          'water',
          'bpjs',
          'asuransi',
          'insurance',
          'cicilan',
          'installment',
          'pajak',
          'tax',
        ],
        'cat_transport': <String>[
          'transport',
          'transportasi',
          'gojek',
          'goride',
          'gocar',
          'grab',
          'ojek',
          'ojol',
          'bensin',
          'fuel',
          'pertalite',
          'pertamax',
          'bus',
          'kereta',
          'train',
          'mrt',
          'krl',
          'transjakarta',
          'tiket',
          'parkir',
          'parking',
          'tol',
          'toll',
          'taxi',
          'taksi',
          'travel',
          'servis motor',
          'servis mobil',
        ],
        'cat_food': <String>[
          'makan',
          'makanan',
          'sarapan',
          'breakfast',
          'lunch',
          'dinner',
          'kopi',
          'coffee',
          'cafe',
          'kafe',
          'resto',
          'restoran',
          'restaurant',
          'nasi',
          'bakso',
          'mie',
          'ayam',
          'snack',
          'jajan',
          'camilan',
          'gofood',
          'grabfood',
          'shopeefood',
          'minuman',
          'drink',
          'boba',
          'martabak',
          'sate',
          'sushi',
          'pizza',
          'burger',
          'roti',
          'bakery',
          'warung',
          'kantin',
          'food',
          'es krim',
        ],
        'cat_health': <String>[
          'obat',
          'dokter',
          'rumah sakit',
          'klinik',
          'apotek',
          'health',
          'medicine',
          'doctor',
          'hospital',
          'gym',
          'olahraga',
          'vitamin',
          'dental',
          'gigi',
        ],
        'cat_home': <String>[
          'sewa',
          'rent',
          'kost',
          'kontrakan',
          'rumah',
          'house',
          'perabot',
          'furniture',
          'renovasi',
          'laundry',
          'kebersihan',
          'cleaning',
        ],
        'cat_fun': <String>[
          'nonton',
          'bioskop',
          'film',
          'movie',
          'cinema',
          'game',
          'hiburan',
          'entertainment',
          'konser',
          'karaoke',
          'rekreasi',
          'liburan',
          'holiday',
          'vacation',
          'hobi',
          'hobby',
        ],
        'cat_shopping': <String>[
          'belanja',
          'beli',
          'shop',
          'shopping',
          'baju',
          'sepatu',
          'celana',
          'tas',
          'elektronik',
          'hp',
          'laptop',
          'tokopedia',
          'shopee',
          'lazada',
          'blibli',
          'mall',
          'pakaian',
          'kosmetik',
          'skincare',
          'hadiah',
          'gift',
        ],
      };

  static const Map<String, List<String>> _incomeKeywords =
      <String, List<String>>{
        'cat_salary': <String>['gaji', 'salary', 'upah', 'wage', 'payroll'],
        'cat_bonus': <String>[
          'bonus',
          'thr',
          'tunjangan',
          'komisi',
          'commission',
          'lembur',
          'overtime',
        ],
        'cat_gift': <String>[
          'hadiah',
          'gift',
          'cashback',
          'refund',
          'kembalian',
          'menang',
          'won',
        ],
        'cat_investment': <String>[
          'dividen',
          'dividend',
          'investasi',
          'investment',
          'bunga',
          'return',
          'imbal hasil',
          'kupon',
          'saham',
        ],
      };

  static final Map<String, RegExp> _wordPatterns = <String, RegExp>{};

  static RegExp _patternFor(String word) {
    return _wordPatterns.putIfAbsent(
      word,
      () => RegExp(
        '(^|[^a-z])${RegExp.escape(word)}([^a-z]|\$)',
        caseSensitive: false,
      ),
    );
  }

  static bool _hasKeyword(String text, List<String> words) {
    for (final String word in words) {
      if (_patternFor(word).hasMatch(text)) return true;
    }
    return false;
  }

  static int? _wholeFromMatch(String input, RegExpMatch match) {
    final String number = match.group(1) ?? '';
    final String? suffix = match.groupCount >= 2 ? match.group(2) : null;
    if (suffix != null) {
      final int? multiplier = _multipliers[suffix.toLowerCase()];
      if (multiplier == null) return null;
      final String normalized = number.replaceAll(',', '.');
      final List<String> parts = normalized.split('.');
      final int? wholePart = int.tryParse(parts.first);
      if (wholePart == null) return null;
      int value = wholePart * multiplier;
      if (parts.length == 2 && parts[1].isNotEmpty) {
        final String fraction = parts[1];
        final int? fractionPart = int.tryParse(fraction);
        if (fractionPart == null) return null;
        int scale = 1;
        for (int i = 0; i < fraction.length; i++) {
          scale *= 10;
        }
        value += (fractionPart * multiplier) ~/ scale;
      }
      if (value > Money.maxMinorUnits ~/ Money.minorPerMajor) return null;
      return value;
    }
    final String digits = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    final int? value = int.tryParse(digits);
    if (value == null) return null;
    if (value > Money.maxMinorUnits ~/ Money.minorPerMajor) return null;
    return value;
  }

  static ({int whole, int start, int end})? _extractAmount(String input) {
    final RegExpMatch? multiplied = _multiplier.firstMatch(input);
    if (multiplied != null) {
      final int? whole = _wholeFromMatch(input, multiplied);
      if (whole != null && whole > 0) {
        return (whole: whole, start: multiplied.start, end: multiplied.end);
      }
    }
    int? bestWhole;
    int bestStart = -1;
    int bestEnd = -1;
    for (final RegExpMatch match in _plain.allMatches(input)) {
      final String before = input.substring(0, match.start);
      final String after = input.substring(match.end);
      if (after.startsWith(':') || before.endsWith(':')) continue;
      if (RegExp(r'^[a-zA-Z]').hasMatch(after)) continue;
      final int? whole = _wholeFromMatch(input, match);
      if (whole == null || whole <= 0) continue;
      if (bestWhole == null || whole > bestWhole) {
        bestWhole = whole;
        bestStart = match.start;
        bestEnd = match.end;
      }
    }
    if (bestWhole == null) return null;
    return (whole: bestWhole, start: bestStart, end: bestEnd);
  }

  static String _cleanTitle(String remainder, String lowerOriginal) {
    final String raw = remainder
        .replaceAll(RegExp(r'^[\s,.:;\-–—•/]+|[\s,.:;\-–—•/]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    String title = raw.replaceFirst(
      RegExp(
        r'^(beli|bayar|buat|untuk|spent|spend|paid|pay|buy|bought|jajan|habis|keluar|masuk|terima|received|got|dapat)\s+',
        caseSensitive: false,
      ),
      '',
    );
    title = title.trim();
    if (title.isEmpty) title = raw;
    if (title.isEmpty) {
      title = lowerOriginal
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll(RegExp(r'^[\s,.:;\-–—•/]+|[\s,.:;\-–—•/]+$'), '')
          .trim();
    }
    if (title.isNotEmpty) {
      title = title[0].toUpperCase() + title.substring(1);
    }
    return title;
  }

  /// Parses [raw] into a draft, or returns null when no positive amount can
  /// be found. The kind is always either `expense` or `income`.
  static QuickEntryDraft? parse(String raw) {
    final String input = raw.trim();
    if (input.isEmpty) return null;
    final String lower = input.toLowerCase();
    final ({int whole, int start, int end})? extracted = _extractAmount(lower);
    if (extracted == null) return null;
    final int? amountMinor = Money.wholeDigitsToMinor(
      extracted.whole.toString(),
    );
    if (amountMinor == null || amountMinor <= 0) return null;

    final String beforeAmount = input.substring(0, extracted.start);
    final String afterAmount = input.substring(extracted.end);
    final String remainder = '$beforeAmount $afterAmount'.trim();
    final String title = _cleanTitle(remainder, input);
    final String haystack = '$title $lower'.toLowerCase();

    final bool expenseVerb = _expenseVerb.hasMatch(haystack);
    final bool income = !expenseVerb && _incomeWord.hasMatch(haystack);

    if (income) {
      for (final String key in _incomeKeywords.keys) {
        if (_hasKeyword(haystack, _incomeKeywords[key]!)) {
          return QuickEntryDraft(
            amountMinor: amountMinor,
            kind: kindIncome,
            title: title,
            category: key,
          );
        }
      }
      return QuickEntryDraft(
        amountMinor: amountMinor,
        kind: kindIncome,
        title: title,
        category: 'cat_other',
      );
    }

    for (final String key in _expenseCategories) {
      if (_hasKeyword(haystack, _expenseKeywords[key]!)) {
        return QuickEntryDraft(
          amountMinor: amountMinor,
          kind: kindExpense,
          title: title,
          category: key,
        );
      }
    }
    return QuickEntryDraft(
      amountMinor: amountMinor,
      kind: kindExpense,
      title: title,
      category: 'cat_other',
    );
  }
}
