import 'package:material_ui/material_ui.dart';

import '../../../core/formatting/dates.dart';

const List<String> externalRateCurrencies = <String>[
  'USD',
  'SGD',
  'MYR',
  'EUR',
  'JPY',
];

@immutable
class ExchangeRates {
  const ExchangeRates({
    required this.base,
    required this.fetchedAt,
    required this.rates,
  });

  final String base;
  final DateTime fetchedAt;

  /// Currency code to amount of [base] per one unit of that currency.
  final Map<String, double> rates;

  Map<String, Object?> toJson() => <String, Object?>{
    'base': base,
    'fetchedAt': fetchedAt.toIso8601String(),
    'rates': rates,
  };

  static ExchangeRates? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final String? base = raw['base'] is String ? raw['base'] as String : null;
    final DateTime? fetchedAt = raw['fetchedAt'] is String
        ? DateTime.tryParse(raw['fetchedAt'] as String)
        : null;
    final Object? ratesRaw = raw['rates'];
    if (base == null || fetchedAt == null || ratesRaw is! Map) return null;
    final Map<String, double> rates = <String, double>{};
    for (final String code in externalRateCurrencies) {
      final Object? value = ratesRaw[code];
      if (value is num && value > 0) rates[code] = value.toDouble();
    }
    if (rates.isEmpty) return null;
    return ExchangeRates(base: base, fetchedAt: fetchedAt, rates: rates);
  }
}

@immutable
class PublicHoliday {
  const PublicHoliday({
    required this.date,
    required this.localName,
    required this.name,
  });

  final DateTime date;
  final String localName;
  final String name;

  String displayName(String languageCode) {
    final String local = localName.trim();
    final String english = name.trim();
    if (languageCode == 'en' && english.isNotEmpty) return english;
    if (local.isNotEmpty) return local;
    return english;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'date': dayKey(date),
    'localName': localName,
    'name': name,
  };

  static PublicHoliday? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? dateRaw = raw['date'];
    final DateTime? date = dateRaw is String
        ? DateTime.tryParse(dateRaw)
        : null;
    if (date == null) return null;
    return PublicHoliday(
      date: dateOnly(date),
      localName: raw['localName'] is String ? raw['localName'] as String : '',
      name: raw['name'] is String ? raw['name'] as String : '',
    );
  }
}

@immutable
class ExternalInfoState {
  const ExternalInfoState({
    this.rates,
    this.holidays = const <PublicHoliday>[],
    this.loading = false,
    this.error = false,
  });

  final ExchangeRates? rates;
  final List<PublicHoliday> holidays;
  final bool loading;
  final bool error;

  bool get hasData => rates != null || holidays.isNotEmpty;

  PublicHoliday? nextHoliday(DateTime now) {
    if (holidays.isEmpty) return null;
    final DateTime today = dateOnly(now);
    for (final PublicHoliday holiday in holidays) {
      if (!holiday.date.isBefore(today)) return holiday;
    }
    return null;
  }

  ExternalInfoState copyWith({
    ExchangeRates? rates,
    List<PublicHoliday>? holidays,
    bool? loading,
    bool? error,
  }) {
    return ExternalInfoState(
      rates: rates ?? this.rates,
      holidays: holidays ?? this.holidays,
      loading: loading ?? this.loading,
      error: error ?? this.error,
    );
  }
}
