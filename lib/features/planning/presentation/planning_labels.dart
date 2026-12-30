import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../../ledger/domain/ledger_math.dart';
import '../domain/planning_math.dart';

String investmentTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case investmentTypeStock:
      return l10n.investmentTypeStock;
    case investmentTypeFund:
      return l10n.investmentTypeFund;
    case investmentTypeBond:
      return l10n.investmentTypeBond;
    case investmentTypeGold:
      return l10n.investmentTypeGold;
    case investmentTypeCrypto:
      return l10n.investmentTypeCrypto;
    case investmentTypeOther:
    default:
      return l10n.investmentTypeOther;
  }
}

IconData investmentTypeIcon(String type) {
  switch (type) {
    case investmentTypeStock:
      return OrrerySymbols.show_chart_rounded;
    case investmentTypeFund:
      return OrrerySymbols.pie_chart_rounded;
    case investmentTypeBond:
      return OrrerySymbols.account_balance_rounded;
    case investmentTypeGold:
      return OrrerySymbols.workspace_premium_rounded;
    case investmentTypeCrypto:
      return OrrerySymbols.currency_bitcoin_rounded;
    case investmentTypeOther:
    default:
      return OrrerySymbols.savings_rounded;
  }
}

String debtDirectionLabel(AppLocalizations l10n, String direction) =>
    direction == debtOwedToMe ? l10n.debtsOwedToMe : l10n.debtsOwedByMe;

String tradeDirectionLabel(AppLocalizations l10n, String direction) =>
    direction == tradeDirectionShort
    ? l10n.tradingDirectionShort
    : l10n.tradingDirectionLong;

String walletColorLabel(AppLocalizations l10n, String key) {
  switch (key) {
    case 'ocean':
      return l10n.walletColorOcean;
    case 'forest':
      return l10n.walletColorForest;
    case 'sunset':
      return l10n.walletColorSunset;
    case 'violet':
    default:
      return l10n.walletColorViolet;
  }
}

extension PlanningColorKeys on String {
  bool get isValidWalletColor => walletColorKeys.contains(this);
}
