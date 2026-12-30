import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Orrery'**
  String get appName;

  /// No description provided for @homeAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up.'**
  String get homeAllCaughtUp;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get navFinance;

  /// No description provided for @navQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get navQuickAdd;

  /// No description provided for @navAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navOri.
  ///
  /// In en, this message translates to:
  /// **'Ori'**
  String get navOri;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get actionOpenSettings;

  /// No description provided for @actionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get actionDismiss;

  /// No description provided for @amountHidden.
  ///
  /// In en, this message translates to:
  /// **'Amount hidden'**
  String get amountHidden;

  /// No description provided for @privacyShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get privacyShow;

  /// No description provided for @privacyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get privacyHide;

  /// No description provided for @privacyOn.
  ///
  /// In en, this message translates to:
  /// **'Privacy on'**
  String get privacyOn;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @ledgerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your data.'**
  String get ledgerLoadError;

  /// No description provided for @comingSoonBadge.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get comingSoonBadge;

  /// No description provided for @featureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'{feature} isn’t available in this phase yet.'**
  String featureUnavailable(String feature);

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Orrery V4 · version {version}'**
  String versionLabel(String version);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}!'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}!'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}!'**
  String greetingEvening(String name);

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night, {name}!'**
  String greetingNight(String name);

  /// No description provided for @greetingMorningAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get greetingMorningAnonymous;

  /// No description provided for @greetingAfternoonAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon!'**
  String get greetingAfternoonAnonymous;

  /// No description provided for @greetingEveningAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Good evening!'**
  String get greetingEveningAnonymous;

  /// No description provided for @greetingNightAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Good night!'**
  String get greetingNightAnonymous;

  /// No description provided for @onboardingHeadline.
  ///
  /// In en, this message translates to:
  /// **'One place for your money and time.'**
  String get onboardingHeadline;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your daily budget, shape your schedule, and understand your habits with Ori.'**
  String get onboardingBody;

  /// No description provided for @onboardingSample.
  ///
  /// In en, this message translates to:
  /// **'Try sample data'**
  String get onboardingSample;

  /// No description provided for @onboardingLocal.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get onboardingLocal;

  /// No description provided for @onboardingLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Local data stays on this device. Sample data uses a separate database.'**
  String get onboardingLocalHint;

  /// No description provided for @onboardingOffline.
  ///
  /// In en, this message translates to:
  /// **'No account · on-device data'**
  String get onboardingOffline;

  /// No description provided for @onboardingAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get onboardingAppearance;

  /// No description provided for @homeAvailableToday.
  ///
  /// In en, this message translates to:
  /// **'Available today'**
  String get homeAvailableToday;

  /// No description provided for @homeOfBudget.
  ///
  /// In en, this message translates to:
  /// **'From a budget of {amount}'**
  String homeOfBudget(String amount);

  /// No description provided for @homeBudgetUsage.
  ///
  /// In en, this message translates to:
  /// **'{month} • {amount} used'**
  String homeBudgetUsage(String month, String amount);

  /// No description provided for @homeBudgetPrompt.
  ///
  /// In en, this message translates to:
  /// **'Set a daily budget'**
  String get homeBudgetPrompt;

  /// No description provided for @homeBudgetSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set daily budget'**
  String get homeBudgetSetTitle;

  /// No description provided for @homeBudgetSetBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a daily spending limit. Ori subtracts today’s spending and active agenda reservations from it.'**
  String get homeBudgetSetBody;

  /// No description provided for @homeBudgetField.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get homeBudgetField;

  /// No description provided for @homeBudgetInvalid.
  ///
  /// In en, this message translates to:
  /// **'The budget must be greater than zero.'**
  String get homeBudgetInvalid;

  /// No description provided for @homeAgendaProgress.
  ///
  /// In en, this message translates to:
  /// **'Agenda progress'**
  String get homeAgendaProgress;

  /// No description provided for @homeAgendaDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String homeAgendaDone(int done, int total);

  /// No description provided for @homeWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get homeWalletBalance;

  /// No description provided for @homeWalletEmpty.
  ///
  /// In en, this message translates to:
  /// **'No wallets yet'**
  String get homeWalletEmpty;

  /// No description provided for @homeWalletAddPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add a wallet'**
  String get homeWalletAddPrompt;

  /// No description provided for @homeOriInsightRemaining.
  ///
  /// In en, this message translates to:
  /// **'Ori: {count} agendas left today.'**
  String homeOriInsightRemaining(int count);

  /// No description provided for @homeOriInsightAllDone.
  ///
  /// In en, this message translates to:
  /// **'Ori: All agendas today are done.'**
  String get homeOriInsightAllDone;

  /// No description provided for @homeOriInsightNoAgenda.
  ///
  /// In en, this message translates to:
  /// **'Ori: No agendas today yet.'**
  String get homeOriInsightNoAgenda;

  /// No description provided for @homeTodayAgenda.
  ///
  /// In en, this message translates to:
  /// **'Today’s agenda'**
  String get homeTodayAgenda;

  /// No description provided for @homeRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get homeRecentTransactions;

  /// No description provided for @homeReorder.
  ///
  /// In en, this message translates to:
  /// **'Arrange home'**
  String get homeReorder;

  /// No description provided for @homeReorderHint.
  ///
  /// In en, this message translates to:
  /// **'Hold and drag to change the order.'**
  String get homeReorderHint;

  /// No description provided for @homeReorderReset.
  ///
  /// In en, this message translates to:
  /// **'Restore default order'**
  String get homeReorderReset;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with your wallet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add an opening balance so Orrery can calculate the money you have available.'**
  String get homeEmptyBody;

  /// No description provided for @homeTransactionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Tap + to record your first one.'**
  String get homeTransactionsEmpty;

  /// No description provided for @homeAgendaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No agendas today yet.'**
  String get homeAgendaEmpty;

  /// No description provided for @sectionBudget.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get sectionBudget;

  /// No description provided for @sectionAgendaProgress.
  ///
  /// In en, this message translates to:
  /// **'Agenda progress'**
  String get sectionAgendaProgress;

  /// No description provided for @sectionWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get sectionWallet;

  /// No description provided for @sectionOri.
  ///
  /// In en, this message translates to:
  /// **'Ori insight'**
  String get sectionOri;

  /// No description provided for @sectionTodayAgenda.
  ///
  /// In en, this message translates to:
  /// **'Today’s agenda'**
  String get sectionTodayAgenda;

  /// No description provided for @sectionRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get sectionRecent;

  /// No description provided for @cat_food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get cat_food;

  /// No description provided for @cat_transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get cat_transport;

  /// No description provided for @cat_shopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get cat_shopping;

  /// No description provided for @cat_bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get cat_bills;

  /// No description provided for @cat_home.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get cat_home;

  /// No description provided for @cat_health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get cat_health;

  /// No description provided for @cat_fun.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get cat_fun;

  /// No description provided for @cat_other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get cat_other;

  /// No description provided for @cat_salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get cat_salary;

  /// No description provided for @cat_bonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get cat_bonus;

  /// No description provided for @cat_gift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get cat_gift;

  /// No description provided for @cat_investment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get cat_investment;

  /// No description provided for @seed_wallet_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get seed_wallet_cash;

  /// No description provided for @seed_agenda_standup.
  ///
  /// In en, this message translates to:
  /// **'Morning standup'**
  String get seed_agenda_standup;

  /// No description provided for @seed_agenda_review.
  ///
  /// In en, this message translates to:
  /// **'Design review'**
  String get seed_agenda_review;

  /// No description provided for @seed_agenda_report.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get seed_agenda_report;

  /// No description provided for @seed_agenda_kickoff.
  ///
  /// In en, this message translates to:
  /// **'Concept presentation'**
  String get seed_agenda_kickoff;

  /// No description provided for @seed_agenda_dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get seed_agenda_dinner;

  /// No description provided for @seed_tx_breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get seed_tx_breakfast;

  /// No description provided for @seed_tx_monthly_groceries.
  ///
  /// In en, this message translates to:
  /// **'Monthly groceries'**
  String get seed_tx_monthly_groceries;

  /// No description provided for @seed_tx_office_lunch.
  ///
  /// In en, this message translates to:
  /// **'Office lunch'**
  String get seed_tx_office_lunch;

  /// No description provided for @seed_tx_rent.
  ///
  /// In en, this message translates to:
  /// **'House rent'**
  String get seed_tx_rent;

  /// No description provided for @seed_tx_fuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get seed_tx_fuel;

  /// No description provided for @seed_tx_public_transport.
  ///
  /// In en, this message translates to:
  /// **'Public transport'**
  String get seed_tx_public_transport;

  /// No description provided for @seed_tx_electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity bill'**
  String get seed_tx_electricity;

  /// No description provided for @seed_tx_snack.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get seed_tx_snack;

  /// No description provided for @seed_tx_salary.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get seed_tx_salary;

  /// No description provided for @agendaTitle.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get agendaTitle;

  /// No description provided for @agendaSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s summary'**
  String get agendaSummaryTitle;

  /// No description provided for @agendaAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done for today'**
  String get agendaAllDone;

  /// No description provided for @agendaRemainingMany.
  ///
  /// In en, this message translates to:
  /// **'{count} activities left'**
  String agendaRemainingMany(int count);

  /// No description provided for @agendaRemainingOne.
  ///
  /// In en, this message translates to:
  /// **'One activity left'**
  String get agendaRemainingOne;

  /// No description provided for @agendaProgressCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String agendaProgressCount(int done, int total);

  /// No description provided for @agendaStart.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get agendaStart;

  /// No description provided for @agendaPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get agendaPause;

  /// No description provided for @agendaComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get agendaComplete;

  /// No description provided for @agendaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No agendas today yet.'**
  String get agendaEmpty;

  /// No description provided for @agendaEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add your first agenda for today.'**
  String get agendaEmptyHint;

  /// No description provided for @agendaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add agenda'**
  String get agendaAdd;

  /// No description provided for @agendaTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Agenda name'**
  String get agendaTitleLabel;

  /// No description provided for @agendaTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time (HH:mm)'**
  String get agendaTimeLabel;

  /// No description provided for @agendaTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use the 24-hour format, for example 19:00.'**
  String get agendaTimeInvalid;

  /// No description provided for @agendaEstimateShort.
  ///
  /// In en, this message translates to:
  /// **'Estimate {amount}'**
  String agendaEstimateShort(String amount);

  /// No description provided for @agendaEstimateField.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get agendaEstimateField;

  /// No description provided for @agendaWalletRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet for an agenda with an estimate.'**
  String get agendaWalletRequired;

  /// No description provided for @agendaWalletNone.
  ///
  /// In en, this message translates to:
  /// **'No wallet'**
  String get agendaWalletNone;

  /// No description provided for @agendaReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved {amount}'**
  String agendaReserved(String amount);

  /// No description provided for @agendaStagePlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get agendaStagePlanned;

  /// No description provided for @agendaStageRunning.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get agendaStageRunning;

  /// No description provided for @agendaStageDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get agendaStageDone;

  /// No description provided for @agendaStageCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get agendaStageCancelled;

  /// No description provided for @agendaCategoryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get agendaCategoryPersonal;

  /// No description provided for @agendaCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get agendaCategoryWork;

  /// No description provided for @agendaModeNew.
  ///
  /// In en, this message translates to:
  /// **'Record actual spending'**
  String get agendaModeNew;

  /// No description provided for @agendaPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete agenda'**
  String get agendaPaymentTitle;

  /// No description provided for @agendaPaymentBody.
  ///
  /// In en, this message translates to:
  /// **'Record the actual spending for “{title}”.'**
  String agendaPaymentBody(String title);

  /// No description provided for @agendaActualLabel.
  ///
  /// In en, this message translates to:
  /// **'Actual amount'**
  String get agendaActualLabel;

  /// No description provided for @agendaUseExisting.
  ///
  /// In en, this message translates to:
  /// **'Link an expense you already recorded'**
  String get agendaUseExisting;

  /// No description provided for @agendaMarkDoneNoPay.
  ///
  /// In en, this message translates to:
  /// **'Complete without recording spending'**
  String get agendaMarkDoneNoPay;

  /// No description provided for @agendaReserveNote.
  ///
  /// In en, this message translates to:
  /// **'Today’s budget reserves the estimated cost.'**
  String get agendaReserveNote;

  /// No description provided for @agendaRunningHint.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get agendaRunningHint;

  /// No description provided for @agendaTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Agenda name is required.'**
  String get agendaTitleRequired;

  /// No description provided for @agendaWalletMissing.
  ///
  /// In en, this message translates to:
  /// **'The wallet for this agenda was not found.'**
  String get agendaWalletMissing;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddTitle;

  /// No description provided for @quickAddAiHint.
  ///
  /// In en, this message translates to:
  /// **'Try “coffee 25k” or “salary 5m”'**
  String get quickAddAiHint;

  /// No description provided for @quickAddTabType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get quickAddTabType;

  /// No description provided for @quickAddTabVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get quickAddTabVoice;

  /// No description provided for @quickAddTabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get quickAddTabScan;

  /// No description provided for @quickAddTabManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get quickAddTabManual;

  /// No description provided for @quickAddManualHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the kind of record below.'**
  String get quickAddManualHint;

  /// No description provided for @quickAddVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn’t available yet. Use Type or Manual.'**
  String get quickAddVoiceUnavailable;

  /// No description provided for @quickAddScanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Receipt scanning isn’t available yet. Use Type or Manual.'**
  String get quickAddScanUnavailable;

  /// No description provided for @quickAddAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'I couldn’t find an amount in that text. Add one, like “coffee 25k”.'**
  String get quickAddAiUnavailable;

  /// No description provided for @quickAddExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickAddExpense;

  /// No description provided for @quickAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get quickAddIncome;

  /// No description provided for @quickAddTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get quickAddTransfer;

  /// No description provided for @quickAddAgenda.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get quickAddAgenda;

  /// No description provided for @quickAddInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get quickAddInvestment;

  /// No description provided for @quickAddTradingJournal.
  ///
  /// In en, this message translates to:
  /// **'Trading journal'**
  String get quickAddTradingJournal;

  /// No description provided for @quickAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get quickAddHabit;

  /// No description provided for @quickAddDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get quickAddDebt;

  /// No description provided for @quickAddSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get quickAddSavings;

  /// No description provided for @quickAddAskOri.
  ///
  /// In en, this message translates to:
  /// **'Ask Ori'**
  String get quickAddAskOri;

  /// No description provided for @quickAddUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'{feature} is coming soon'**
  String quickAddUnavailableTitle(String feature);

  /// No description provided for @quickAddUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This feature isn’t active in the current migration phase yet.'**
  String get quickAddUnavailableBody;

  /// No description provided for @composerExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get composerExpenseTitle;

  /// No description provided for @composerIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Record income'**
  String get composerIncomeTitle;

  /// No description provided for @composerAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get composerAmountLabel;

  /// No description provided for @composerTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get composerTitleLabel;

  /// No description provided for @composerTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Transaction name'**
  String get composerTitleHint;

  /// No description provided for @composerTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Transaction name is required.'**
  String get composerTitleRequired;

  /// No description provided for @composerAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get composerAmountRequired;

  /// No description provided for @composerAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large.'**
  String get composerAmountTooLarge;

  /// No description provided for @composerCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get composerCategoryLabel;

  /// No description provided for @composerWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get composerWalletLabel;

  /// No description provided for @composerDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get composerDateLabel;

  /// No description provided for @composerMoreDetails.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get composerMoreDetails;

  /// No description provided for @composerNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get composerNoteLabel;

  /// No description provided for @composerNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get composerNoteHint;

  /// No description provided for @composerSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save expense'**
  String get composerSaveExpense;

  /// No description provided for @composerSaveIncome.
  ///
  /// In en, this message translates to:
  /// **'Save income'**
  String get composerSaveIncome;

  /// No description provided for @composerKeyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete digit'**
  String get composerKeyDelete;

  /// No description provided for @composerSelectWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get composerSelectWallet;

  /// No description provided for @composerNoWalletTitle.
  ///
  /// In en, this message translates to:
  /// **'No wallets yet'**
  String get composerNoWalletTitle;

  /// No description provided for @composerNoWalletBody.
  ///
  /// In en, this message translates to:
  /// **'Add a wallet in Finance first.'**
  String get composerNoWalletBody;

  /// No description provided for @composerGoToFinance.
  ///
  /// In en, this message translates to:
  /// **'Open Finance'**
  String get composerGoToFinance;

  /// No description provided for @composerSavedExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get composerSavedExpense;

  /// No description provided for @composerSavedIncome.
  ///
  /// In en, this message translates to:
  /// **'Income saved'**
  String get composerSavedIncome;

  /// No description provided for @composerDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'This looks like a duplicate'**
  String get composerDuplicateTitle;

  /// No description provided for @composerDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” for {amount} already exists today. Save it anyway?'**
  String composerDuplicateBody(String title, String amount);

  /// No description provided for @composerSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get composerSaveAnyway;

  /// No description provided for @composerInsufficient.
  ///
  /// In en, this message translates to:
  /// **'This wallet doesn’t have enough balance for that expense.'**
  String get composerInsufficient;

  /// No description provided for @composerDatePick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get composerDatePick;

  /// No description provided for @financeTitle.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get financeTitle;

  /// No description provided for @financeTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get financeTotalBalance;

  /// No description provided for @financeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get financeIncome;

  /// No description provided for @financeExpense.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get financeExpense;

  /// No description provided for @financePeriodPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get financePeriodPrev;

  /// No description provided for @financePeriodNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get financePeriodNext;

  /// No description provided for @financeCashflow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get financeCashflow;

  /// No description provided for @financeShortcutTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get financeShortcutTransfer;

  /// No description provided for @financeShortcutBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get financeShortcutBudget;

  /// No description provided for @financeShortcutStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get financeShortcutStatistics;

  /// No description provided for @financeShortcutInvestments.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get financeShortcutInvestments;

  /// No description provided for @financeWallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get financeWallets;

  /// No description provided for @financeWalletCount.
  ///
  /// In en, this message translates to:
  /// **'Wallet {current} of {total}'**
  String financeWalletCount(String current, int total);

  /// No description provided for @financeAddWallet.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get financeAddWallet;

  /// No description provided for @financeWalletName.
  ///
  /// In en, this message translates to:
  /// **'Wallet name'**
  String get financeWalletName;

  /// No description provided for @financeWalletOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get financeWalletOpening;

  /// No description provided for @financeWalletType.
  ///
  /// In en, this message translates to:
  /// **'Wallet type'**
  String get financeWalletType;

  /// No description provided for @financeWalletTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get financeWalletTypeBank;

  /// No description provided for @financeWalletTypeEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-wallet'**
  String get financeWalletTypeEwallet;

  /// No description provided for @financeWalletTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get financeWalletTypeCash;

  /// No description provided for @financeWalletNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Wallet name is required.'**
  String get financeWalletNameRequired;

  /// No description provided for @financeWalletOpeningInvalid.
  ///
  /// In en, this message translates to:
  /// **'Opening balance can’t be negative.'**
  String get financeWalletOpeningInvalid;

  /// No description provided for @financeWalletOpeningTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Opening balance is too large.'**
  String get financeWalletOpeningTooLarge;

  /// No description provided for @financeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No wallets yet'**
  String get financeEmptyTitle;

  /// No description provided for @financeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first wallet to start recording.'**
  String get financeEmptyBody;

  /// No description provided for @financeNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions this month yet.'**
  String get financeNoTransactions;

  /// No description provided for @financeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search transactions…'**
  String get financeSearchHint;

  /// No description provided for @financeSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get financeSearchClear;

  /// No description provided for @financeSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching transactions.'**
  String get financeSearchEmpty;

  /// No description provided for @financeBucket1.
  ///
  /// In en, this message translates to:
  /// **'1-7'**
  String get financeBucket1;

  /// No description provided for @financeBucket2.
  ///
  /// In en, this message translates to:
  /// **'8-14'**
  String get financeBucket2;

  /// No description provided for @financeBucket3.
  ///
  /// In en, this message translates to:
  /// **'15-21'**
  String get financeBucket3;

  /// No description provided for @financeBucket4.
  ///
  /// In en, this message translates to:
  /// **'22-end'**
  String get financeBucket4;

  /// No description provided for @financeCashflowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{bucket}: income {income}, spending {expense}'**
  String financeCashflowSemantics(String bucket, String income, String expense);

  /// No description provided for @entryDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get entryDetailTitle;

  /// No description provided for @entryVoidAction.
  ///
  /// In en, this message translates to:
  /// **'Void transaction'**
  String get entryVoidAction;

  /// No description provided for @entryVoidedNote.
  ///
  /// In en, this message translates to:
  /// **'This transaction is voided and no longer counted in balances or budgets.'**
  String get entryVoidedNote;

  /// No description provided for @entryVoided.
  ///
  /// In en, this message translates to:
  /// **'Transaction voided'**
  String get entryVoided;

  /// No description provided for @entryRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore transaction'**
  String get entryRestoreAction;

  /// No description provided for @entryRestored.
  ///
  /// In en, this message translates to:
  /// **'Transaction restored'**
  String get entryRestored;

  /// No description provided for @entryVoidBlocked.
  ///
  /// In en, this message translates to:
  /// **'This transaction is linked to a completed agenda and can’t be voided here.'**
  String get entryVoidBlocked;

  /// No description provided for @entryVoidConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this transaction?'**
  String get entryVoidConfirmTitle;

  /// No description provided for @entryVoidConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It will no longer count toward your balances or budget.'**
  String get entryVoidConfirmBody;

  /// No description provided for @entryVoidConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, void it'**
  String get entryVoidConfirmYes;

  /// No description provided for @oriTitle.
  ///
  /// In en, this message translates to:
  /// **'Ori'**
  String get oriTitle;

  /// No description provided for @oriHowCanIHelp.
  ///
  /// In en, this message translates to:
  /// **'How can I help?'**
  String get oriHowCanIHelp;

  /// No description provided for @oriTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get oriTodayTitle;

  /// No description provided for @oriScheduleDinner.
  ///
  /// In en, this message translates to:
  /// **'Schedule dinner'**
  String get oriScheduleDinner;

  /// No description provided for @oriGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, I’m Ori.'**
  String get oriGreeting;

  /// No description provided for @oriBody.
  ///
  /// In en, this message translates to:
  /// **'I help you understand your money and time. Ask anything, or pick one of the ideas below.'**
  String get oriBody;

  /// No description provided for @oriLocalMode.
  ///
  /// In en, this message translates to:
  /// **'Local mode · cloud AI off'**
  String get oriLocalMode;

  /// No description provided for @oriPhaseNote.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI is optional — add a free provider key in Ori settings. Without a key, insights stay calculated on this device.'**
  String get oriPhaseNote;

  /// No description provided for @oriSuggestionBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget left'**
  String get oriSuggestionBudget;

  /// No description provided for @oriSuggestionSpending.
  ///
  /// In en, this message translates to:
  /// **'Monthly spending'**
  String get oriSuggestionSpending;

  /// No description provided for @oriSuggestionAgenda.
  ///
  /// In en, this message translates to:
  /// **'Next agenda'**
  String get oriSuggestionAgenda;

  /// No description provided for @oriPromptAgenda.
  ///
  /// In en, this message translates to:
  /// **'What’s my next agenda?'**
  String get oriPromptAgenda;

  /// No description provided for @oriPromptSpending.
  ///
  /// In en, this message translates to:
  /// **'Where did my money go this month?'**
  String get oriPromptSpending;

  /// No description provided for @oriPromptBudget.
  ///
  /// In en, this message translates to:
  /// **'What’s left in my budget?'**
  String get oriPromptBudget;

  /// No description provided for @oriAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask Ori…'**
  String get oriAskHint;

  /// No description provided for @oriSend.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get oriSend;

  /// No description provided for @oriSpentToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get oriSpentToday;

  /// No description provided for @oriReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get oriReserved;

  /// No description provided for @oriReplyBudget.
  ///
  /// In en, this message translates to:
  /// **'Today’s remaining budget is {amount} ({spent} spent, {reserved} reserved).'**
  String oriReplyBudget(String amount, String spent, String reserved);

  /// No description provided for @oriReplySpending.
  ///
  /// In en, this message translates to:
  /// **'This month you have spent {amount}. The largest category is {category} ({categoryAmount}).'**
  String oriReplySpending(
    String amount,
    String category,
    String categoryAmount,
  );

  /// No description provided for @oriReplySpendingEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is no spending recorded this month yet.'**
  String get oriReplySpendingEmpty;

  /// No description provided for @oriReplyAgenda.
  ///
  /// In en, this message translates to:
  /// **'Your next agenda is {title} at {time}.'**
  String oriReplyAgenda(String time, String title);

  /// No description provided for @oriReplyAgendaNone.
  ///
  /// In en, this message translates to:
  /// **'There are no agendas left today.'**
  String get oriReplyAgendaNone;

  /// No description provided for @oriReplyFallback.
  ///
  /// In en, this message translates to:
  /// **'I can’t answer open questions without cloud AI yet. Today’s summary: {amount} available, {done} of {total} agendas done.'**
  String oriReplyFallback(String amount, int done, int total);

  /// No description provided for @oriUserLabel.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get oriUserLabel;

  /// No description provided for @oriAssistantLabel.
  ///
  /// In en, this message translates to:
  /// **'Ori'**
  String get oriAssistantLabel;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @appearanceTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTheme;

  /// No description provided for @themeSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get themeSolar;

  /// No description provided for @themeLunar.
  ///
  /// In en, this message translates to:
  /// **'Lunar'**
  String get themeLunar;

  /// No description provided for @themeAmoled.
  ///
  /// In en, this message translates to:
  /// **'AMOLED'**
  String get themeAmoled;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get themeSystem;

  /// No description provided for @appearanceAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get appearanceAccent;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get accentOcean;

  /// No description provided for @accentForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get accentForest;

  /// No description provided for @accentOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get accentOrange;

  /// No description provided for @appearanceDynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color'**
  String get appearanceDynamicColor;

  /// No description provided for @appearanceDynamicUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not supported on this device'**
  String get appearanceDynamicUnsupported;

  /// No description provided for @appearanceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appearanceLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @appearanceMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get appearanceMotion;

  /// No description provided for @motionFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get motionFull;

  /// No description provided for @motionReduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced'**
  String get motionReduced;

  /// No description provided for @appearanceTextScale.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get appearanceTextScale;

  /// No description provided for @textScaleNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textScaleNormal;

  /// No description provided for @textScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large · 1.3×'**
  String get textScaleLarge;

  /// No description provided for @textScaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large · 1.6×'**
  String get textScaleExtraLarge;

  /// No description provided for @textScaleHuge.
  ///
  /// In en, this message translates to:
  /// **'Maximum · 2×'**
  String get textScaleHuge;

  /// No description provided for @appearanceHaptics.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get appearanceHaptics;

  /// No description provided for @hapticsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get hapticsOff;

  /// No description provided for @hapticsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get hapticsLight;

  /// No description provided for @hapticsFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get hapticsFull;

  /// No description provided for @appearancePreview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get appearancePreview;

  /// No description provided for @amountMasked.
  ///
  /// In en, this message translates to:
  /// **'Rp••••••'**
  String get amountMasked;

  /// No description provided for @budgetBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget breakdown'**
  String get budgetBreakdownTitle;

  /// No description provided for @budgetSpentToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today'**
  String get budgetSpentToday;

  /// No description provided for @budgetReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved for agendas'**
  String get budgetReserved;

  /// No description provided for @budgetAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get budgetAvailable;

  /// No description provided for @budgetEdit.
  ///
  /// In en, this message translates to:
  /// **'Change budget'**
  String get budgetEdit;

  /// No description provided for @entryVoidedBadge.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get entryVoidedBadge;

  /// No description provided for @composerUndone.
  ///
  /// In en, this message translates to:
  /// **'Transaction undone'**
  String get composerUndone;

  /// No description provided for @agendaEstimateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Estimate must be a valid amount.'**
  String get agendaEstimateInvalid;

  /// No description provided for @agendaNoExisting.
  ///
  /// In en, this message translates to:
  /// **'No matching expense from this wallet today.'**
  String get agendaNoExisting;

  /// No description provided for @agendaCompletedToast.
  ///
  /// In en, this message translates to:
  /// **'Agenda completed'**
  String get agendaCompletedToast;

  /// No description provided for @oriReplyBudgetUnset.
  ///
  /// In en, this message translates to:
  /// **'You haven’t set a daily budget yet. Set one on Home to see what is available today.'**
  String get oriReplyBudgetUnset;

  /// No description provided for @walletColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Card color'**
  String get walletColorLabel;

  /// No description provided for @walletColorOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get walletColorOcean;

  /// No description provided for @walletColorViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get walletColorViolet;

  /// No description provided for @walletColorForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get walletColorForest;

  /// No description provided for @walletColorSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get walletColorSunset;

  /// No description provided for @composerDetailsOpen.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get composerDetailsOpen;

  /// No description provided for @homeReorderSection.
  ///
  /// In en, this message translates to:
  /// **'Section order'**
  String get homeReorderSection;

  /// No description provided for @errorAgendaState.
  ///
  /// In en, this message translates to:
  /// **'The agenda changed. Reload and try again.'**
  String get errorAgendaState;

  /// No description provided for @errorWalletNotFound.
  ///
  /// In en, this message translates to:
  /// **'Wallet not found.'**
  String get errorWalletNotFound;

  /// No description provided for @errorEntryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transaction not found.'**
  String get errorEntryNotFound;

  /// No description provided for @errorInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'That amount is not valid.'**
  String get errorInvalidAmount;

  /// No description provided for @errorInvalidEntry.
  ///
  /// In en, this message translates to:
  /// **'The transaction details are incomplete.'**
  String get errorInvalidEntry;

  /// No description provided for @errorAgendaLinkedEntry.
  ///
  /// In en, this message translates to:
  /// **'This transaction is already linked to an agenda.'**
  String get errorAgendaLinkedEntry;

  /// No description provided for @errorAgendaNotRunning.
  ///
  /// In en, this message translates to:
  /// **'The agenda isn’t running or is already complete.'**
  String get errorAgendaNotRunning;

  /// No description provided for @errorExistingEntryInvalid.
  ///
  /// In en, this message translates to:
  /// **'A linked transaction must be an expense on the same day from the agenda’s wallet.'**
  String get errorExistingEntryInvalid;

  /// No description provided for @errorNoWalletForAgenda.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet for this agenda first.'**
  String get errorNoWalletForAgenda;

  /// No description provided for @cat_transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get cat_transfer;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transferTitle;

  /// No description provided for @transferOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer out'**
  String get transferOutTitle;

  /// No description provided for @transferInTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer in'**
  String get transferInTitle;

  /// No description provided for @transferFromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get transferFromLabel;

  /// No description provided for @transferToLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get transferToLabel;

  /// No description provided for @transferNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get transferNoteLabel;

  /// No description provided for @transferNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get transferNoteHint;

  /// No description provided for @transferSave.
  ///
  /// In en, this message translates to:
  /// **'Save transfer'**
  String get transferSave;

  /// No description provided for @transferSaved.
  ///
  /// In en, this message translates to:
  /// **'Transfer saved'**
  String get transferSaved;

  /// No description provided for @transferSameWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose two different wallets.'**
  String get transferSameWallet;

  /// No description provided for @transferInsufficient.
  ///
  /// In en, this message translates to:
  /// **'The source wallet doesn’t have enough balance.'**
  String get transferInsufficient;

  /// No description provided for @transferSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap wallets'**
  String get transferSwap;

  /// No description provided for @statisticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTitle;

  /// No description provided for @statisticsNet.
  ///
  /// In en, this message translates to:
  /// **'Net this month'**
  String get statisticsNet;

  /// No description provided for @statisticsByCategory.
  ///
  /// In en, this message translates to:
  /// **'Spending by category'**
  String get statisticsByCategory;

  /// No description provided for @statisticsByCategoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded this month yet.'**
  String get statisticsByCategoryEmpty;

  /// No description provided for @statisticsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily spending'**
  String get statisticsDaily;

  /// No description provided for @statisticsDailyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Spending bars will appear once you record a transaction.'**
  String get statisticsDailyEmpty;

  /// No description provided for @statisticsPeakDay.
  ///
  /// In en, this message translates to:
  /// **'Highest day: {day} · {amount}'**
  String statisticsPeakDay(String day, String amount);

  /// No description provided for @statisticsNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending recorded yet.'**
  String get statisticsNoSpending;

  /// No description provided for @statisticsAveragePerDay.
  ///
  /// In en, this message translates to:
  /// **'Average per active day: {amount}'**
  String statisticsAveragePerDay(String amount);

  /// No description provided for @statisticsTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String statisticsTransactionCount(int count);

  /// No description provided for @quickAddMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get quickAddMore;

  /// No description provided for @statisticsSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get statisticsSpending;

  /// No description provided for @seed_savings_emergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get seed_savings_emergency;

  /// No description provided for @seed_savings_holiday.
  ///
  /// In en, this message translates to:
  /// **'Holiday fund'**
  String get seed_savings_holiday;

  /// No description provided for @seed_debt_laptop.
  ///
  /// In en, this message translates to:
  /// **'Laptop installment'**
  String get seed_debt_laptop;

  /// No description provided for @seed_debt_laptop_note.
  ///
  /// In en, this message translates to:
  /// **'Paid monthly'**
  String get seed_debt_laptop_note;

  /// No description provided for @seed_debt_friend.
  ///
  /// In en, this message translates to:
  /// **'Loan to Adit'**
  String get seed_debt_friend;

  /// No description provided for @seed_habit_water.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get seed_habit_water;

  /// No description provided for @seed_habit_exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get seed_habit_exercise;

  /// No description provided for @seed_investment_bbca.
  ///
  /// In en, this message translates to:
  /// **'BBCA shares'**
  String get seed_investment_bbca;

  /// No description provided for @seed_investment_fund.
  ///
  /// In en, this message translates to:
  /// **'Money market fund'**
  String get seed_investment_fund;

  /// No description provided for @seed_investment_gold.
  ///
  /// In en, this message translates to:
  /// **'Digital gold'**
  String get seed_investment_gold;

  /// No description provided for @planDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String planDeleteConfirmTitle(String name);

  /// No description provided for @planDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This can’t be undone.'**
  String get planDeleteConfirmBody;

  /// No description provided for @planInvalidName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get planInvalidName;

  /// No description provided for @planInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get planInvalidAmount;

  /// No description provided for @planAmountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That amount is too large.'**
  String get planAmountTooLarge;

  /// No description provided for @planOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get planOptionalHint;

  /// No description provided for @planDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get planDeletedToast;

  /// No description provided for @savingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savingsTitle;

  /// No description provided for @savingsTotalSaved.
  ///
  /// In en, this message translates to:
  /// **'Total saved'**
  String get savingsTotalSaved;

  /// No description provided for @savingsTotalTarget.
  ///
  /// In en, this message translates to:
  /// **'of {amount} target'**
  String savingsTotalTarget(String amount);

  /// No description provided for @savingsGoalCount.
  ///
  /// In en, this message translates to:
  /// **'{count} goals'**
  String savingsGoalCount(int count);

  /// No description provided for @savingsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No savings goals yet'**
  String get savingsEmptyTitle;

  /// No description provided for @savingsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a goal and add funds as you go.'**
  String get savingsEmptyBody;

  /// No description provided for @savingsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New savings goal'**
  String get savingsAddTitle;

  /// No description provided for @savingsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get savingsNameLabel;

  /// No description provided for @savingsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get savingsNameHint;

  /// No description provided for @savingsTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get savingsTargetLabel;

  /// No description provided for @savingsInitialLabel.
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get savingsInitialLabel;

  /// No description provided for @savingsAddFunds.
  ///
  /// In en, this message translates to:
  /// **'Add funds'**
  String get savingsAddFunds;

  /// No description provided for @savingsDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}'**
  String savingsDepositTitle(String name);

  /// No description provided for @savingsDepositField.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get savingsDepositField;

  /// No description provided for @savingsDeposited.
  ///
  /// In en, this message translates to:
  /// **'Funds added'**
  String get savingsDeposited;

  /// No description provided for @savingsProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target}'**
  String savingsProgressLabel(String saved, String target);

  /// No description provided for @savingsPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String savingsPercent(int percent);

  /// No description provided for @savingsInitialTooHigh.
  ///
  /// In en, this message translates to:
  /// **'Saved amount can’t be more than the target.'**
  String get savingsInitialTooHigh;

  /// No description provided for @debtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get debtsTitle;

  /// No description provided for @debtsOwedByMe.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtsOwedByMe;

  /// No description provided for @debtsOwedToMe.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get debtsOwedToMe;

  /// No description provided for @debtsNetLabel.
  ///
  /// In en, this message translates to:
  /// **'Net position'**
  String get debtsNetLabel;

  /// No description provided for @debtsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No debts tracked'**
  String get debtsEmptyTitle;

  /// No description provided for @debtsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Track what you owe and what others owe you.'**
  String get debtsEmptyBody;

  /// No description provided for @debtsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New debt'**
  String get debtsAddTitle;

  /// No description provided for @debtsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get debtsNameLabel;

  /// No description provided for @debtsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Laptop installment'**
  String get debtsNameHint;

  /// No description provided for @debtsDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get debtsDirectionLabel;

  /// No description provided for @debtsTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get debtsTotalLabel;

  /// No description provided for @debtsNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get debtsNoteLabel;

  /// No description provided for @debtsPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} paid'**
  String debtsPaidLabel(String paid, String total);

  /// No description provided for @debtsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount}'**
  String debtsRemaining(String amount);

  /// No description provided for @debtsRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get debtsRecordPayment;

  /// No description provided for @debtsPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment for {name}'**
  String debtsPaymentTitle(String name);

  /// No description provided for @debtsPaymentField.
  ///
  /// In en, this message translates to:
  /// **'Payment amount'**
  String get debtsPaymentField;

  /// No description provided for @debtsPaymentWallet.
  ///
  /// In en, this message translates to:
  /// **'Link to wallet'**
  String get debtsPaymentWallet;

  /// No description provided for @debtsPaymentNoWallet.
  ///
  /// In en, this message translates to:
  /// **'Don’t link a wallet'**
  String get debtsPaymentNoWallet;

  /// No description provided for @debtsPaymentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Payment is larger than the remaining balance.'**
  String get debtsPaymentTooLarge;

  /// No description provided for @debtsPaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get debtsPaymentRecorded;

  /// No description provided for @debtsSettledBadge.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get debtsSettledBadge;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// No description provided for @habitsTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String habitsTodayProgress(int done, int total);

  /// No description provided for @habitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No habits yet'**
  String get habitsEmptyTitle;

  /// No description provided for @habitsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a habit and check in each day to build a streak.'**
  String get habitsEmptyBody;

  /// No description provided for @habitsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New habit'**
  String get habitsAddTitle;

  /// No description provided for @habitsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitsNameLabel;

  /// No description provided for @habitsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get habitsNameHint;

  /// No description provided for @habitsColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get habitsColorLabel;

  /// No description provided for @habitsStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String habitsStreak(int count);

  /// No description provided for @habitsStreakZero.
  ///
  /// In en, this message translates to:
  /// **'No streak yet'**
  String get habitsStreakZero;

  /// No description provided for @habitsDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get habitsDoneToday;

  /// No description provided for @habitsNotDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Not done yet today'**
  String get habitsNotDoneToday;

  /// No description provided for @habitsCheckDay.
  ///
  /// In en, this message translates to:
  /// **'Toggle {habit} for {day}'**
  String habitsCheckDay(String habit, String day);

  /// No description provided for @investmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get investmentsTitle;

  /// No description provided for @investmentsPortfolioValue.
  ///
  /// In en, this message translates to:
  /// **'Portfolio value'**
  String get investmentsPortfolioValue;

  /// No description provided for @investmentsInvested.
  ///
  /// In en, this message translates to:
  /// **'Invested'**
  String get investmentsInvested;

  /// No description provided for @investmentsReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get investmentsReturn;

  /// No description provided for @investmentsAllocation.
  ///
  /// In en, this message translates to:
  /// **'Allocation'**
  String get investmentsAllocation;

  /// No description provided for @investmentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No investments yet'**
  String get investmentsEmptyTitle;

  /// No description provided for @investmentsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add holdings to track cost, value, and return.'**
  String get investmentsEmptyBody;

  /// No description provided for @investmentsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New investment'**
  String get investmentsAddTitle;

  /// No description provided for @investmentsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get investmentsNameLabel;

  /// No description provided for @investmentsNameHint.
  ///
  /// In en, this message translates to:
  /// **'BBCA shares'**
  String get investmentsNameHint;

  /// No description provided for @investmentsTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Asset type'**
  String get investmentsTypeLabel;

  /// No description provided for @investmentsCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Invested amount'**
  String get investmentsCostLabel;

  /// No description provided for @investmentsValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get investmentsValueLabel;

  /// No description provided for @investmentsNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get investmentsNoteLabel;

  /// No description provided for @investmentsUpdateValue.
  ///
  /// In en, this message translates to:
  /// **'Update value'**
  String get investmentsUpdateValue;

  /// No description provided for @investmentsUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update {name}'**
  String investmentsUpdateTitle(String name);

  /// No description provided for @investmentsValueUpdated.
  ///
  /// In en, this message translates to:
  /// **'Value updated'**
  String get investmentsValueUpdated;

  /// No description provided for @investmentTypeStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get investmentTypeStock;

  /// No description provided for @investmentTypeFund.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get investmentTypeFund;

  /// No description provided for @investmentTypeBond.
  ///
  /// In en, this message translates to:
  /// **'Bond'**
  String get investmentTypeBond;

  /// No description provided for @investmentTypeGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get investmentTypeGold;

  /// No description provided for @investmentTypeCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get investmentTypeCrypto;

  /// No description provided for @investmentTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get investmentTypeOther;

  /// No description provided for @investmentsOfPortfolio.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of portfolio'**
  String investmentsOfPortfolio(int percent);

  /// No description provided for @tradingTitle.
  ///
  /// In en, this message translates to:
  /// **'Trading journal'**
  String get tradingTitle;

  /// No description provided for @tradingRealizedPnl.
  ///
  /// In en, this message translates to:
  /// **'Realized P&L'**
  String get tradingRealizedPnl;

  /// No description provided for @tradingWinRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get tradingWinRate;

  /// No description provided for @tradingOpenTrades.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tradingOpenTrades;

  /// No description provided for @tradingClosedTrades.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tradingClosedTrades;

  /// No description provided for @tradingWinRateValue.
  ///
  /// In en, this message translates to:
  /// **'{rate}%'**
  String tradingWinRateValue(int rate);

  /// No description provided for @tradingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No trades logged'**
  String get tradingEmptyTitle;

  /// No description provided for @tradingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Record entries and close them to see your P&L.'**
  String get tradingEmptyBody;

  /// No description provided for @tradingAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New trade'**
  String get tradingAddTitle;

  /// No description provided for @tradingSymbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get tradingSymbolLabel;

  /// No description provided for @tradingSymbolHint.
  ///
  /// In en, this message translates to:
  /// **'BBCA'**
  String get tradingSymbolHint;

  /// No description provided for @tradingDirectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get tradingDirectionLabel;

  /// No description provided for @tradingDirectionLong.
  ///
  /// In en, this message translates to:
  /// **'Long'**
  String get tradingDirectionLong;

  /// No description provided for @tradingDirectionShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get tradingDirectionShort;

  /// No description provided for @tradingQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get tradingQuantityLabel;

  /// No description provided for @tradingEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Entry price'**
  String get tradingEntryLabel;

  /// No description provided for @tradingExitLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit price'**
  String get tradingExitLabel;

  /// No description provided for @tradingFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get tradingFeeLabel;

  /// No description provided for @tradingNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get tradingNoteLabel;

  /// No description provided for @tradingOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tradingOpenBadge;

  /// No description provided for @tradingClosedBadge.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tradingClosedBadge;

  /// No description provided for @tradingCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close trade'**
  String get tradingCloseAction;

  /// No description provided for @tradingCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {symbol}'**
  String tradingCloseTitle(String symbol);

  /// No description provided for @tradingClosedToast.
  ///
  /// In en, this message translates to:
  /// **'Trade closed'**
  String get tradingClosedToast;

  /// No description provided for @tradingEntrySummary.
  ///
  /// In en, this message translates to:
  /// **'{qty} @ {price}'**
  String tradingEntrySummary(String qty, String price);

  /// No description provided for @tradingExitSummary.
  ///
  /// In en, this message translates to:
  /// **'Exit {price}'**
  String tradingExitSummary(String price);

  /// No description provided for @tradingNotClosed.
  ///
  /// In en, this message translates to:
  /// **'Not closed yet'**
  String get tradingNotClosed;

  /// No description provided for @tradingQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get tradingQuantityInvalid;

  /// No description provided for @tradingSymbolRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a symbol.'**
  String get tradingSymbolRequired;

  /// No description provided for @tradingInvalidPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price.'**
  String get tradingInvalidPrice;

  /// No description provided for @planSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get planSavedToast;

  /// No description provided for @investmentsReturnValue.
  ///
  /// In en, this message translates to:
  /// **'{amount} ({percent})'**
  String investmentsReturnValue(String amount, String percent);

  /// No description provided for @debtsRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get debtsRemainingLabel;

  /// No description provided for @habitsTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get habitsTodayLabel;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budgetTitle;

  /// No description provided for @budgetMonthPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get budgetMonthPrev;

  /// No description provided for @budgetMonthNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get budgetMonthNext;

  /// No description provided for @budgetUsedLabel.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get budgetUsedLabel;

  /// No description provided for @budgetAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get budgetAvailableLabel;

  /// No description provided for @budgetOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Of {amount}'**
  String budgetOfTotal(String amount);

  /// No description provided for @budgetCategoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get budgetCategoriesTitle;

  /// No description provided for @budgetEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get budgetEditAction;

  /// No description provided for @budgetCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create budget'**
  String get budgetCreateAction;

  /// No description provided for @budgetEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No budget for this month'**
  String get budgetEmptyTitle;

  /// No description provided for @budgetEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly limit and split it across categories so spending stays intentional.'**
  String get budgetEmptyBody;

  /// No description provided for @budgetEditorTitleNew.
  ///
  /// In en, this message translates to:
  /// **'Create budget'**
  String get budgetEditorTitleNew;

  /// No description provided for @budgetEditorTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit budget'**
  String get budgetEditorTitleEdit;

  /// No description provided for @budgetEditorMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get budgetEditorMonth;

  /// No description provided for @budgetEditorTotal.
  ///
  /// In en, this message translates to:
  /// **'Total budget'**
  String get budgetEditorTotal;

  /// No description provided for @budgetEditorTotalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a total greater than zero.'**
  String get budgetEditorTotalInvalid;

  /// No description provided for @budgetEditorAllocations.
  ///
  /// In en, this message translates to:
  /// **'Category limits'**
  String get budgetEditorAllocations;

  /// No description provided for @budgetEditorAllocationsOver.
  ///
  /// In en, this message translates to:
  /// **'Category limits can’t exceed the total budget.'**
  String get budgetEditorAllocationsOver;

  /// No description provided for @budgetEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save budget'**
  String get budgetEditorSave;

  /// No description provided for @budgetEditorWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get budgetEditorWarnings;

  /// No description provided for @budgetEditorWarn80.
  ///
  /// In en, this message translates to:
  /// **'Warn at 80%'**
  String get budgetEditorWarn80;

  /// No description provided for @budgetEditorWarnLimit.
  ///
  /// In en, this message translates to:
  /// **'Warn at the limit'**
  String get budgetEditorWarnLimit;

  /// No description provided for @budgetEditorDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete budget'**
  String get budgetEditorDelete;

  /// No description provided for @budgetSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSavedToast;

  /// No description provided for @budgetDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Budget deleted'**
  String get budgetDeletedToast;

  /// No description provided for @budgetOverBy.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetCategorySpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetCategorySpentOf(String spent, String limit);

  /// No description provided for @budgetViewBills.
  ///
  /// In en, this message translates to:
  /// **'Upcoming bills'**
  String get budgetViewBills;

  /// No description provided for @budgetViewWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get budgetViewWishlist;

  /// No description provided for @budgetOverviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly overview'**
  String get budgetOverviewLabel;

  /// No description provided for @budgetSpentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get budgetSpentThisMonth;

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get billsTitle;

  /// No description provided for @billsUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming bills'**
  String get billsUpcomingTitle;

  /// No description provided for @billsDueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Due this month'**
  String get billsDueThisMonth;

  /// No description provided for @billsRemainingMonth.
  ///
  /// In en, this message translates to:
  /// **'Left in {month}'**
  String billsRemainingMonth(String month);

  /// No description provided for @billsPaidOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total}'**
  String billsPaidOfTotal(String paid, String total);

  /// No description provided for @billsUnpaidSection.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get billsUnpaidSection;

  /// No description provided for @billsPaidSection.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billsPaidSection;

  /// No description provided for @billsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get billsAddTitle;

  /// No description provided for @billsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get billsEditTitle;

  /// No description provided for @billsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get billsEmptyTitle;

  /// No description provided for @billsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add recurring bills so due dates and payments stay in one place.'**
  String get billsEmptyBody;

  /// No description provided for @billsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get billsNameLabel;

  /// No description provided for @billsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get billsNameRequired;

  /// No description provided for @billsAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get billsAmountLabel;

  /// No description provided for @billsAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount.'**
  String get billsAmountInvalid;

  /// No description provided for @billsDueDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get billsDueDayLabel;

  /// No description provided for @billsDueDayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a day between 1 and 31.'**
  String get billsDueDayInvalid;

  /// No description provided for @billsRepeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get billsRepeatLabel;

  /// No description provided for @billsRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get billsRepeatMonthly;

  /// No description provided for @billsWalletLabel.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get billsWalletLabel;

  /// No description provided for @billsNoWallet.
  ///
  /// In en, this message translates to:
  /// **'No wallet'**
  String get billsNoWallet;

  /// No description provided for @billsWalletRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet to pay from.'**
  String get billsWalletRequired;

  /// No description provided for @billsReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get billsReminderLabel;

  /// No description provided for @billsReminderSameDay.
  ///
  /// In en, this message translates to:
  /// **'Same day'**
  String get billsReminderSameDay;

  /// No description provided for @billsReminderDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String billsReminderDays(int days);

  /// No description provided for @billsReminderLabelDays.
  ///
  /// In en, this message translates to:
  /// **'Remind {days} days before'**
  String billsReminderLabelDays(int days);

  /// No description provided for @billsSave.
  ///
  /// In en, this message translates to:
  /// **'Save bill'**
  String get billsSave;

  /// No description provided for @billsSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Bill saved'**
  String get billsSavedToast;

  /// No description provided for @billsDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Bill deleted'**
  String get billsDeletedToast;

  /// No description provided for @billsPayAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as paid'**
  String get billsPayAction;

  /// No description provided for @billsPayConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Record payment?'**
  String get billsPayConfirmTitle;

  /// No description provided for @billsPayConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Make sure you’ve paid. Orrery only records the transaction.'**
  String get billsPayConfirmBody;

  /// No description provided for @billsPayConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Yes, paid'**
  String get billsPayConfirmAction;

  /// No description provided for @billsPaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get billsPaymentRecorded;

  /// No description provided for @billsPaidBadge.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billsPaidBadge;

  /// No description provided for @billsUnpaidBadge.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get billsUnpaidBadge;

  /// No description provided for @billsOverdueBadge.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get billsOverdueBadge;

  /// No description provided for @billsDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String billsDueOn(String date);

  /// No description provided for @billsNoBillsMonth.
  ///
  /// In en, this message translates to:
  /// **'No bills due this month.'**
  String get billsNoBillsMonth;

  /// No description provided for @billsOverBudgetNote.
  ///
  /// In en, this message translates to:
  /// **'Paying now will exceed the bills budget by {amount}.'**
  String billsOverBudgetNote(String amount);

  /// No description provided for @billsEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get billsEditAction;

  /// No description provided for @billsAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get billsAddAction;

  /// No description provided for @billsPaymentDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get billsPaymentDetailTitle;

  /// No description provided for @billsPayFromWallet.
  ///
  /// In en, this message translates to:
  /// **'Pay from {wallet}'**
  String billsPayFromWallet(String wallet);

  /// No description provided for @wishlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlistTitle;

  /// No description provided for @wishlistToBuy.
  ///
  /// In en, this message translates to:
  /// **'Want to buy'**
  String get wishlistToBuy;

  /// No description provided for @wishlistAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get wishlistAddTitle;

  /// No description provided for @wishlistEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit item'**
  String get wishlistEditTitle;

  /// No description provided for @wishlistNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get wishlistNameLabel;

  /// No description provided for @wishlistNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get wishlistNameRequired;

  /// No description provided for @wishlistPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get wishlistPriceLabel;

  /// No description provided for @wishlistPriceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price.'**
  String get wishlistPriceInvalid;

  /// No description provided for @wishlistSave.
  ///
  /// In en, this message translates to:
  /// **'Save item'**
  String get wishlistSave;

  /// No description provided for @wishlistSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Item saved'**
  String get wishlistSavedToast;

  /// No description provided for @wishlistDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Item deleted'**
  String get wishlistDeletedToast;

  /// No description provided for @wishlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your wishlist'**
  String get wishlistEmptyTitle;

  /// No description provided for @wishlistEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add something you’re considering and see how it affects your budget before buying.'**
  String get wishlistEmptyBody;

  /// No description provided for @wishlistSimulationTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase simulation'**
  String get wishlistSimulationTitle;

  /// No description provided for @wishlistAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get wishlistAvailableNow;

  /// No description provided for @wishlistAfterPurchase.
  ///
  /// In en, this message translates to:
  /// **'After buying'**
  String get wishlistAfterPurchase;

  /// No description provided for @wishlistPerDayNote.
  ///
  /// In en, this message translates to:
  /// **'If bought today, about {amount} per day is left for the next {days} days.'**
  String wishlistPerDayNote(String amount, int days);

  /// No description provided for @wishlistRecordPurchase.
  ///
  /// In en, this message translates to:
  /// **'Record purchase'**
  String get wishlistRecordPurchase;

  /// No description provided for @wishlistLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get wishlistLater;

  /// No description provided for @wishlistChooseWallet.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get wishlistChooseWallet;

  /// No description provided for @wishlistPurchasedToast.
  ///
  /// In en, this message translates to:
  /// **'Purchase recorded'**
  String get wishlistPurchasedToast;

  /// No description provided for @wishlistSimulateHint.
  ///
  /// In en, this message translates to:
  /// **'See how this purchase affects your budget.'**
  String get wishlistSimulateHint;

  /// No description provided for @focusTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focusTitle;

  /// No description provided for @focusReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to focus'**
  String get focusReadyTitle;

  /// No description provided for @focusSelectActivity.
  ///
  /// In en, this message translates to:
  /// **'What are you working on?'**
  String get focusSelectActivity;

  /// No description provided for @focusActivityHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Concept presentation'**
  String get focusActivityHint;

  /// No description provided for @focusActivityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an activity first.'**
  String get focusActivityRequired;

  /// No description provided for @focusStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get focusStart;

  /// No description provided for @focusPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get focusPause;

  /// No description provided for @focusResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get focusResume;

  /// No description provided for @focusFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get focusFinish;

  /// No description provided for @focusFinishEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'End session early?'**
  String get focusFinishEarlyTitle;

  /// No description provided for @focusFinishEarlyBody.
  ///
  /// In en, this message translates to:
  /// **'Your focused time so far will still be saved.'**
  String get focusFinishEarlyBody;

  /// No description provided for @focusFinishEarlyConfirm.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get focusFinishEarlyConfirm;

  /// No description provided for @focusKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get focusKeepGoing;

  /// No description provided for @focusBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a short break'**
  String get focusBreakTitle;

  /// No description provided for @focusBreakBody.
  ///
  /// In en, this message translates to:
  /// **'Five minutes to reset before the next session.'**
  String get focusBreakBody;

  /// No description provided for @focusSkipBreak.
  ///
  /// In en, this message translates to:
  /// **'Skip break'**
  String get focusSkipBreak;

  /// No description provided for @focusNextSession.
  ///
  /// In en, this message translates to:
  /// **'Next session'**
  String get focusNextSession;

  /// No description provided for @focusSessionClearedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get focusSessionClearedTitle;

  /// No description provided for @focusSessionClearedBody.
  ///
  /// In en, this message translates to:
  /// **'Nice work. You focused for {minutes} minutes.'**
  String focusSessionClearedBody(int minutes);

  /// No description provided for @focusHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus history'**
  String get focusHistoryTitle;

  /// No description provided for @focusStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus statistics'**
  String get focusStatsTitle;

  /// No description provided for @focusToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get focusToday;

  /// No description provided for @focusYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get focusYesterday;

  /// No description provided for @focusOlder.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get focusOlder;

  /// No description provided for @focusMinutesCount.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusMinutesCount(int minutes);

  /// No description provided for @focusSessionMeta.
  ///
  /// In en, this message translates to:
  /// **'{time} • {minutes} min'**
  String focusSessionMeta(String time, int minutes);

  /// No description provided for @focusSevenDayMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes in 7 days'**
  String get focusSevenDayMinutes;

  /// No description provided for @focusSevenDayValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String focusSevenDayValue(int minutes);

  /// No description provided for @focusSessionsDone.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions completed'**
  String focusSessionsDone(int count);

  /// No description provided for @focusAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get focusAverageLabel;

  /// No description provided for @focusAverageValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min per session'**
  String focusAverageValue(int minutes);

  /// No description provided for @focusHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get focusHistoryAction;

  /// No description provided for @focusStatsAction.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get focusStatsAction;

  /// No description provided for @focusStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start focus'**
  String get focusStartAction;

  /// No description provided for @focusNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No focus sessions yet.'**
  String get focusNoHistory;

  /// No description provided for @focusSessionOf.
  ///
  /// In en, this message translates to:
  /// **'Session {current} of {total}'**
  String focusSessionOf(int current, String total);

  /// No description provided for @focusEndedEarly.
  ///
  /// In en, this message translates to:
  /// **'Ended early'**
  String get focusEndedEarly;

  /// No description provided for @focusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get focusCompleted;

  /// No description provided for @focusReadyHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a duration and start when you’re ready.'**
  String get focusReadyHint;

  /// No description provided for @focusChooseDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get focusChooseDuration;

  /// No description provided for @focusInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Session ended early'**
  String get focusInterrupted;

  /// No description provided for @focusBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get focusBack;

  /// No description provided for @focusHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get focusHistoryEmptyTitle;

  /// No description provided for @focusHistoryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start a focus session and it will appear here.'**
  String get focusHistoryEmptyBody;

  /// No description provided for @focusStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total sessions'**
  String get focusStatTotal;

  /// No description provided for @focusStatMinutes.
  ///
  /// In en, this message translates to:
  /// **'Total minutes'**
  String get focusStatMinutes;

  /// No description provided for @focusStatDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get focusStatDays;

  /// No description provided for @seed_bill_rent.
  ///
  /// In en, this message translates to:
  /// **'Room rent'**
  String get seed_bill_rent;

  /// No description provided for @seed_bill_internet.
  ///
  /// In en, this message translates to:
  /// **'Home internet'**
  String get seed_bill_internet;

  /// No description provided for @seed_bill_electricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get seed_bill_electricity;

  /// No description provided for @seed_wishlist_shoes.
  ///
  /// In en, this message translates to:
  /// **'Running shoes'**
  String get seed_wishlist_shoes;

  /// No description provided for @seed_wishlist_headphones.
  ///
  /// In en, this message translates to:
  /// **'Headphones'**
  String get seed_wishlist_headphones;

  /// No description provided for @seed_focus_presentation.
  ///
  /// In en, this message translates to:
  /// **'Concept presentation'**
  String get seed_focus_presentation;

  /// No description provided for @seed_focus_mikrotik.
  ///
  /// In en, this message translates to:
  /// **'MikroTik study'**
  String get seed_focus_mikrotik;

  /// No description provided for @seed_focus_design.
  ///
  /// In en, this message translates to:
  /// **'Design revision'**
  String get seed_focus_design;

  /// No description provided for @seed_focus_writing.
  ///
  /// In en, this message translates to:
  /// **'Writing practice'**
  String get seed_focus_writing;

  /// No description provided for @seed_focus_reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get seed_focus_reading;

  /// No description provided for @seed_focus_research.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get seed_focus_research;

  /// No description provided for @budgetWarningBadge.
  ///
  /// In en, this message translates to:
  /// **'80% used'**
  String get budgetWarningBadge;

  /// No description provided for @budgetReachedBadge.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get budgetReachedBadge;

  /// No description provided for @budgetOverBadge.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get budgetOverBadge;

  /// No description provided for @budgetNoCategories.
  ///
  /// In en, this message translates to:
  /// **'No category limits yet. Edit the budget to split your total.'**
  String get budgetNoCategories;

  /// No description provided for @focusSavedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Saved {minutes} minutes of focus.'**
  String focusSavedMinutes(int minutes);

  /// No description provided for @focusSeeStats.
  ///
  /// In en, this message translates to:
  /// **'See statistics'**
  String get focusSeeStats;

  /// No description provided for @focusRecentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent activities'**
  String get focusRecentActivities;

  /// No description provided for @billsPaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String billsPaidOn(String date);

  /// No description provided for @billsNoWalletOption.
  ///
  /// In en, this message translates to:
  /// **'Cash / decide later'**
  String get billsNoWalletOption;

  /// No description provided for @focusNoActivity.
  ///
  /// In en, this message translates to:
  /// **'No activity'**
  String get focusNoActivity;

  /// No description provided for @wishlistSimulateAction.
  ///
  /// In en, this message translates to:
  /// **'Simulate'**
  String get wishlistSimulateAction;

  /// No description provided for @focusRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Focus session'**
  String get focusRunningTitle;

  /// No description provided for @focusPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get focusPausedTitle;

  /// No description provided for @focusBreakHeader.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get focusBreakHeader;

  /// No description provided for @focusInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Session interrupted'**
  String get focusInterruptedTitle;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @profilePhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a preset avatar or pick a photo from your gallery. Photos stay on this device.'**
  String get profilePhotoHint;

  /// No description provided for @profilePhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get profilePhotoGallery;

  /// No description provided for @profilePhotoPresets.
  ///
  /// In en, this message translates to:
  /// **'Preset avatars'**
  String get profilePhotoPresets;

  /// No description provided for @profilePhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profilePhotoRemove;

  /// No description provided for @profilePhotoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the gallery. Try again.'**
  String get profilePhotoPickFailed;

  /// No description provided for @profilePresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar preset {number}'**
  String profilePresetLabel(int number);

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get profileName;

  /// No description provided for @profileNameHint.
  ///
  /// In en, this message translates to:
  /// **'How Ori greets you'**
  String get profileNameHint;

  /// No description provided for @profileNameSave.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get profileNameSave;

  /// No description provided for @profileNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name updated.'**
  String get profileNameSaved;

  /// No description provided for @profileDemo.
  ///
  /// In en, this message translates to:
  /// **'Sample profile'**
  String get profileDemo;

  /// No description provided for @profileLocal.
  ///
  /// In en, this message translates to:
  /// **'Local profile'**
  String get profileLocal;

  /// No description provided for @profileNone.
  ///
  /// In en, this message translates to:
  /// **'No profile selected'**
  String get profileNone;

  /// No description provided for @profileLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Local-first account. Data stays on this device.'**
  String get profileLocalNote;

  /// No description provided for @sectionInfo.
  ///
  /// In en, this message translates to:
  /// **'Rates & holidays'**
  String get sectionInfo;

  /// No description provided for @homeWidgetsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage widgets'**
  String get homeWidgetsManage;

  /// No description provided for @homeWidgetsVisibility.
  ///
  /// In en, this message translates to:
  /// **'Show or hide home widgets'**
  String get homeWidgetsVisibility;

  /// No description provided for @homeWidgetHide.
  ///
  /// In en, this message translates to:
  /// **'Hide widget'**
  String get homeWidgetHide;

  /// No description provided for @homeWidgetShow.
  ///
  /// In en, this message translates to:
  /// **'Show widget'**
  String get homeWidgetShow;

  /// No description provided for @homeWidgetsAllHidden.
  ///
  /// In en, this message translates to:
  /// **'All home widgets are hidden.'**
  String get homeWidgetsAllHidden;

  /// No description provided for @infoTitle.
  ///
  /// In en, this message translates to:
  /// **'Rates & holidays'**
  String get infoTitle;

  /// No description provided for @infoRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get infoRatesTitle;

  /// No description provided for @infoNextHoliday.
  ///
  /// In en, this message translates to:
  /// **'Next holiday'**
  String get infoNextHoliday;

  /// No description provided for @infoEmpty.
  ///
  /// In en, this message translates to:
  /// **'Load free exchange rates and Indonesian public holidays.'**
  String get infoEmpty;

  /// No description provided for @infoLoad.
  ///
  /// In en, this message translates to:
  /// **'Load data'**
  String get infoLoad;

  /// No description provided for @infoRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get infoRefresh;

  /// No description provided for @infoLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get infoLoading;

  /// No description provided for @infoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load data. Check your connection.'**
  String get infoError;

  /// No description provided for @infoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String infoUpdated(String time);

  /// No description provided for @infoRate.
  ///
  /// In en, this message translates to:
  /// **'1 {code} = {amount}'**
  String infoRate(String code, String amount);

  /// No description provided for @infoHolidayOn.
  ///
  /// In en, this message translates to:
  /// **'{date} · {name}'**
  String infoHolidayOn(String date, String name);

  /// No description provided for @infoNoHoliday.
  ///
  /// In en, this message translates to:
  /// **'No upcoming holiday found.'**
  String get infoNoHoliday;

  /// No description provided for @infoNoRates.
  ///
  /// In en, this message translates to:
  /// **'No rates available.'**
  String get infoNoRates;

  /// No description provided for @oriSettings.
  ///
  /// In en, this message translates to:
  /// **'Ori AI settings'**
  String get oriSettings;

  /// No description provided for @oriAiMode.
  ///
  /// In en, this message translates to:
  /// **'AI mode'**
  String get oriAiMode;

  /// No description provided for @oriAiLocal.
  ///
  /// In en, this message translates to:
  /// **'Local only · no network'**
  String get oriAiLocal;

  /// No description provided for @oriAiGroq.
  ///
  /// In en, this message translates to:
  /// **'Groq (free API key)'**
  String get oriAiGroq;

  /// No description provided for @oriAiGemini.
  ///
  /// In en, this message translates to:
  /// **'Google Gemini (free API key)'**
  String get oriAiGemini;

  /// No description provided for @oriAiOpenRouter.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter (free models)'**
  String get oriAiOpenRouter;

  /// No description provided for @oriAiApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get oriAiApiKey;

  /// No description provided for @oriAiApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Stored on this device only'**
  String get oriAiApiKeyHint;

  /// No description provided for @oriAiModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get oriAiModel;

  /// No description provided for @oriAiModelHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank for default'**
  String get oriAiModelHint;

  /// No description provided for @oriAiSave.
  ///
  /// In en, this message translates to:
  /// **'Save AI settings'**
  String get oriAiSave;

  /// No description provided for @oriAiNote.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI sends your question and a minimal ledger summary to the provider you choose. Privacy mode masks amounts. Your key stays on this device except when calling that provider.'**
  String get oriAiNote;

  /// No description provided for @oriCloudMode.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI · {provider}'**
  String oriCloudMode(String provider);

  /// No description provided for @oriThinking.
  ///
  /// In en, this message translates to:
  /// **'Ori is thinking…'**
  String get oriThinking;

  /// No description provided for @oriCloudError.
  ///
  /// In en, this message translates to:
  /// **'Cloud AI couldn’t be reached — showing the local answer.'**
  String get oriCloudError;

  /// No description provided for @oriCloudMissingKey.
  ///
  /// In en, this message translates to:
  /// **'Add a free API key in Ori settings to use cloud AI.'**
  String get oriCloudMissingKey;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
