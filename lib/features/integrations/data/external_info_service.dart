import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/external_info.dart';

class ExternalInfoException implements Exception {
  const ExternalInfoException(this.message);
  final String message;
  @override
  String toString() => 'ExternalInfoException: $message';
}

/// Free, keyless public data clients:
/// - open.er-api.com for IDR exchange rates
/// - date.nager.at for Indonesian public holidays
class ExternalInfoService {
  ExternalInfoService({http.Client? client, DateTime Function()? clock})
    : _client = client ?? http.Client(),
      _clock = clock ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _clock;

  static const String _ratesUrl = 'https://open.er-api.com/v6/latest/IDR';
  static const String _holidaysBase =
      'https://date.nager.at/api/v3/PublicHolidays';

  Future<ExchangeRates> fetchRates() async {
    final http.Response response = await _client
        .get(Uri.parse(_ratesUrl))
        .timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw ExternalInfoException('rates status ${response.statusCode}');
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map || decoded['result'] != 'success') {
      throw const ExternalInfoException('rates payload');
    }
    final Object? ratesRaw = decoded['rates'];
    if (ratesRaw is! Map) throw const ExternalInfoException('rates missing');
    final Map<String, double> idrPerUnit = <String, double>{};
    for (final String code in externalRateCurrencies) {
      final Object? value = ratesRaw[code];
      if (value is num && value > 0) {
        idrPerUnit[code] = 1 / value.toDouble();
      }
    }
    if (idrPerUnit.isEmpty) {
      throw const ExternalInfoException('rates empty');
    }
    return ExchangeRates(base: 'IDR', fetchedAt: _clock(), rates: idrPerUnit);
  }

  Future<List<PublicHoliday>> fetchHolidays(int year) async {
    final List<PublicHoliday> combined = <PublicHoliday>[];
    final Set<String> seen = <String>{};
    for (final int targetYear in <int>[year, year + 1]) {
      final http.Response response = await _client
          .get(Uri.parse('$_holidaysBase/$targetYear/ID'))
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw ExternalInfoException('holidays status ${response.statusCode}');
      }
      final Object? decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ExternalInfoException('holidays payload');
      }
      for (final Object? item in decoded) {
        final PublicHoliday? holiday = PublicHoliday.fromJson(item);
        if (holiday == null) continue;
        final String key =
            '${holiday.date.toIso8601String()}|${holiday.localName}';
        if (seen.add(key)) combined.add(holiday);
      }
    }
    combined.sort(
      (PublicHoliday a, PublicHoliday b) => a.date.compareTo(b.date),
    );
    return combined;
  }
}
