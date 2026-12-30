import 'dart:io';

import 'package:flutter/services.dart';

import '../../../core/formatting/money.dart';
import '../../../l10n/app_localizations.dart';

/// Pushes the latest privacy-safe Home summary to the native Android app
/// widget. Calls are ignored off Android (including widget tests) and
/// deduplicated so repeated rebuilds do not spam the platform channel.
abstract final class OrreryHomeWidgetSync {
  static const MethodChannel _channel = MethodChannel(
    'id.orrery.v4/home_widget',
  );
  static String? _lastSignature;

  static Future<void> sync({
    required AppLocalizations l10n,
    required String languageCode,
    required int totalBalanceMinor,
    required int availableMinor,
    required int doneAgendas,
    required int totalAgendas,
    required bool privacy,
  }) async {
    if (!Platform.isAndroid) return;
    final Map<String, String> data = <String, String>{
      'title': l10n.appName,
      'totalLabel': l10n.homeWalletBalance,
      'totalValue': privacy
          ? l10n.amountMasked
          : Money.format(totalBalanceMinor, languageCode),
      'availableLabel': l10n.homeAvailableToday,
      'availableValue': privacy
          ? l10n.amountMasked
          : Money.format(availableMinor, languageCode),
      'agendaLabel': l10n.homeAgendaProgress,
      'agendaValue': l10n.agendaProgressCount(doneAgendas, totalAgendas),
    };
    final String signature = data.values.join('|');
    if (signature == _lastSignature) return;
    _lastSignature = signature;
    try {
      await _channel.invokeMethod<void>('update', data);
    } on Object {
      // A missing host implementation must never break the app UI.
    }
  }
}
