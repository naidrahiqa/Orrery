import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/core_providers.dart';
import '../data/external_info_service.dart';
import '../domain/external_info.dart';

const String externalInfoStorageKey = 'external_info_v4';

final Provider<ExternalInfoService> externalInfoServiceProvider =
    Provider<ExternalInfoService>((Ref ref) => ExternalInfoService());

final NotifierProvider<ExternalInfoController, ExternalInfoState>
externalInfoProvider =
    NotifierProvider<ExternalInfoController, ExternalInfoState>(
      ExternalInfoController.new,
    );

class ExternalInfoController extends Notifier<ExternalInfoState> {
  late SharedPreferences _prefs;

  @override
  ExternalInfoState build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    final String? raw = _prefs.getString(externalInfoStorageKey);
    if (raw == null || raw.isEmpty) return const ExternalInfoState();
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return const ExternalInfoState();
      final ExchangeRates? rates = ExchangeRates.fromJson(decoded['rates']);
      final List<PublicHoliday> holidays = <PublicHoliday>[];
      final Object? holidayRaw = decoded['holidays'];
      if (holidayRaw is List) {
        for (final Object? item in holidayRaw) {
          final PublicHoliday? holiday = PublicHoliday.fromJson(item);
          if (holiday != null) holidays.add(holiday);
        }
        holidays.sort(
          (PublicHoliday a, PublicHoliday b) => a.date.compareTo(b.date),
        );
      }
      return ExternalInfoState(rates: rates, holidays: holidays);
    } on Object {
      return const ExternalInfoState();
    }
  }

  Future<void> refresh() async {
    if (state.loading) return;
    state = state.copyWith(loading: true, error: false);
    final ExternalInfoService service = ref.read(externalInfoServiceProvider);
    ExchangeRates? rates;
    List<PublicHoliday>? holidays;
    bool failed = false;
    try {
      rates = await service.fetchRates();
    } on Object {
      failed = true;
    }
    try {
      final int year = ref.read(clockProvider)().year;
      holidays = await service.fetchHolidays(year);
    } on Object {
      failed = true;
    }
    final ExternalInfoState next = ExternalInfoState(
      rates: rates ?? state.rates,
      holidays: holidays ?? state.holidays,
      loading: false,
      error: failed,
    );
    state = next;
    if (rates != null || holidays != null) {
      unawaited(
        _prefs.setString(
          externalInfoStorageKey,
          jsonEncode(<String, Object?>{
            'rates': next.rates?.toJson(),
            'holidays': next.holidays
                .map((PublicHoliday h) => h.toJson())
                .toList(),
          }),
        ),
      );
    }
  }
}
