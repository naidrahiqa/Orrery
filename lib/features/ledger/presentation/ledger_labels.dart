import 'package:material_ui/material_ui.dart';

import '../../../design_system/icons/orrery_symbols.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/ledger_exceptions.dart';
import '../domain/ledger_math.dart';

/// Localizes built-in category keys. User-created or unknown keys are shown
/// untouched so custom names never disappear.
String localizedCategory(AppLocalizations l10n, String key) {
  switch (key) {
    case 'cat_food':
      return l10n.cat_food;
    case 'cat_transport':
      return l10n.cat_transport;
    case 'cat_shopping':
      return l10n.cat_shopping;
    case 'cat_bills':
      return l10n.cat_bills;
    case 'cat_home':
      return l10n.cat_home;
    case 'cat_health':
      return l10n.cat_health;
    case 'cat_fun':
      return l10n.cat_fun;
    case 'cat_other':
      return l10n.cat_other;
    case 'cat_salary':
      return l10n.cat_salary;
    case 'cat_bonus':
      return l10n.cat_bonus;
    case 'cat_gift':
      return l10n.cat_gift;
    case 'cat_investment':
      return l10n.cat_investment;
    case transferCategory:
      return l10n.cat_transfer;
    default:
      return key;
  }
}

/// Localizes sample-data titles stored with an `@seed:` prefix. Merchant
/// names such as "Kopi Tuku" or "Gojek" are stored literally and shown as-is.
String localizedSeedText(AppLocalizations l10n, String raw) {
  switch (raw) {
    case '@seed:agenda_standup':
      return l10n.seed_agenda_standup;
    case '@seed:agenda_review':
      return l10n.seed_agenda_review;
    case '@seed:agenda_report':
      return l10n.seed_agenda_report;
    case '@seed:agenda_kickoff':
      return l10n.seed_agenda_kickoff;
    case '@seed:agenda_dinner':
      return l10n.seed_agenda_dinner;
    case '@seed:wallet_cash':
      return l10n.seed_wallet_cash;
    case '@seed:tx_breakfast':
      return l10n.seed_tx_breakfast;
    case '@seed:tx_monthly_groceries':
      return l10n.seed_tx_monthly_groceries;
    case '@seed:tx_office_lunch':
      return l10n.seed_tx_office_lunch;
    case '@seed:tx_rent':
      return l10n.seed_tx_rent;
    case '@seed:tx_fuel':
      return l10n.seed_tx_fuel;
    case '@seed:tx_public_transport':
      return l10n.seed_tx_public_transport;
    case '@seed:tx_electricity':
      return l10n.seed_tx_electricity;
    case '@seed:tx_snack':
      return l10n.seed_tx_snack;
    case '@seed:tx_salary':
      return l10n.seed_tx_salary;
    case '@transfer:out':
      return l10n.transferOutTitle;
    case '@transfer:in':
      return l10n.transferInTitle;
    case '@seed:savings_emergency':
      return l10n.seed_savings_emergency;
    case '@seed:savings_holiday':
      return l10n.seed_savings_holiday;
    case '@seed:debt_laptop':
      return l10n.seed_debt_laptop;
    case '@seed:debt_laptop_note':
      return l10n.seed_debt_laptop_note;
    case '@seed:debt_friend':
      return l10n.seed_debt_friend;
    case '@seed:habit_water':
      return l10n.seed_habit_water;
    case '@seed:habit_exercise':
      return l10n.seed_habit_exercise;
    case '@seed:investment_bbca':
      return l10n.seed_investment_bbca;
    case '@seed:investment_fund':
      return l10n.seed_investment_fund;
    case '@seed:investment_gold':
      return l10n.seed_investment_gold;
    case '@seed:bill_rent':
      return l10n.seed_bill_rent;
    case '@seed:bill_internet':
      return l10n.seed_bill_internet;
    case '@seed:bill_electricity':
      return l10n.seed_bill_electricity;
    case '@seed:wishlist_shoes':
      return l10n.seed_wishlist_shoes;
    case '@seed:wishlist_headphones':
      return l10n.seed_wishlist_headphones;
    case '@seed:focus_presentation':
      return l10n.seed_focus_presentation;
    case '@seed:focus_mikrotik':
      return l10n.seed_focus_mikrotik;
    case '@seed:focus_design':
      return l10n.seed_focus_design;
    case '@seed:focus_writing':
      return l10n.seed_focus_writing;
    case '@seed:focus_reading':
      return l10n.seed_focus_reading;
    case '@seed:focus_research':
      return l10n.seed_focus_research;
    default:
      return raw;
  }
}

IconData categoryIcon(String key) {
  switch (key) {
    case 'cat_food':
      return OrrerySymbols.restaurant_rounded;
    case 'cat_transport':
      return OrrerySymbols.directions_bus_filled_rounded;
    case 'cat_shopping':
      return OrrerySymbols.shopping_bag_rounded;
    case 'cat_bills':
      return OrrerySymbols.receipt_long_rounded;
    case 'cat_home':
      return OrrerySymbols.home_rounded;
    case 'cat_health':
      return OrrerySymbols.favorite_rounded;
    case 'cat_fun':
      return OrrerySymbols.movie_rounded;
    case 'cat_salary':
      return OrrerySymbols.work_rounded;
    case 'cat_bonus':
      return OrrerySymbols.workspace_premium_rounded;
    case 'cat_gift':
      return OrrerySymbols.card_giftcard_rounded;
    case 'cat_investment':
      return OrrerySymbols.trending_up_rounded;
    case transferCategory:
      return OrrerySymbols.swap_horiz_rounded;
    default:
      return OrrerySymbols.category_rounded;
  }
}

String walletTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case 'bank':
      return l10n.financeWalletTypeBank;
    case 'ewallet':
      return l10n.financeWalletTypeEwallet;
    case 'cash':
      return l10n.financeWalletTypeCash;
    default:
      return type;
  }
}

String agendaStageLabel(AppLocalizations l10n, String stage) {
  switch (stage) {
    case stageRunning:
      return l10n.agendaStageRunning;
    case stageDone:
      return l10n.agendaStageDone;
    case stageCancelled:
      return l10n.agendaStageCancelled;
    case stagePlanned:
    default:
      return l10n.agendaStagePlanned;
  }
}

String ledgerErrorText(AppLocalizations l10n, Object error) {
  if (error is InsufficientFundsException) return l10n.composerInsufficient;
  if (error is LinkedEntryException) return l10n.errorAgendaLinkedEntry;
  if (error is AgendaStateException) return l10n.errorAgendaState;
  if (error is NotFoundLedgerException) return l10n.errorWalletNotFound;
  if (error is InvalidLedgerInputException) return l10n.errorInvalidEntry;
  return l10n.errorGeneric;
}
