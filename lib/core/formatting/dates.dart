import 'package:intl/intl.dart';

String localeCodeFor(String languageCode) =>
    languageCode == 'id' ? 'id_ID' : 'en_US';

/// Stable storage key for a calendar day (`YYYY-MM-DD`).
String dayKey(DateTime value) {
  final String y = value.year.toString().padLeft(4, '0');
  final String m = value.month.toString().padLeft(2, '0');
  final String d = value.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Storage key for a calendar month (`YYYY-MM`).
String monthKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime startOfMonth(DateTime value) => DateTime(value.year, value.month);

DateTime addMonths(DateTime month, int delta) =>
    DateTime(month.year, month.month + delta);

String formatFullDate(DateTime value, String languageCode) =>
    DateFormat('EEEE, d MMMM y', localeCodeFor(languageCode)).format(value);

String formatHeaderDate(DateTime value, String languageCode) =>
    DateFormat('EEEE, d MMMM', localeCodeFor(languageCode)).format(value);

String formatMonthName(DateTime value, String languageCode) =>
    DateFormat('MMMM', localeCodeFor(languageCode)).format(value);

String formatMonthYear(DateTime value, String languageCode) =>
    DateFormat('MMMM y', localeCodeFor(languageCode)).format(value);

String formatTime(DateTime value, String languageCode) =>
    DateFormat('HH:mm', localeCodeFor(languageCode)).format(value);

String formatShortDate(DateTime value, String languageCode) =>
    DateFormat('d MMM', localeCodeFor(languageCode)).format(value);

String formatHolidayDate(DateTime value, String languageCode) =>
    DateFormat('EEE, d MMM y', localeCodeFor(languageCode)).format(value);

String formatEntryTimestamp(DateTime value, String languageCode) =>
    DateFormat('d MMM • HH:mm', localeCodeFor(languageCode)).format(value);
