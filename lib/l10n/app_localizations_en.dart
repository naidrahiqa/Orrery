// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Orrery';

  @override
  String get navHome => 'Home';

  @override
  String get navFinance => 'Finance';

  @override
  String get navQuickAdd => 'Quick add';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navOri => 'Ori';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get actionClose => 'Close';

  @override
  String get actionBack => 'Back';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionDone => 'Done';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionReset => 'Reset';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionStart => 'Start';

  @override
  String get actionOpenSettings => 'Appearance';

  @override
  String get actionDismiss => 'Dismiss';

  @override
  String get amountHidden => 'Amount hidden';

  @override
  String get privacyShow => 'Show amounts';

  @override
  String get privacyHide => 'Hide amounts';

  @override
  String get privacyOn => 'Privacy on';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';

  @override
  String get ledgerLoadError => 'Couldn’t load your data.';

  @override
  String get comingSoonBadge => 'Soon';

  @override
  String featureUnavailable(String feature) {
    return '$feature isn’t available in this phase yet.';
  }

  @override
  String versionLabel(String version) {
    return 'Orrery V4 · version $version';
  }

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name!';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name!';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name!';
  }

  @override
  String greetingNight(String name) {
    return 'Good night, $name!';
  }

  @override
  String get greetingMorningAnonymous => 'Good morning!';

  @override
  String get greetingAfternoonAnonymous => 'Good afternoon!';

  @override
  String get greetingEveningAnonymous => 'Good evening!';

  @override
  String get greetingNightAnonymous => 'Good night!';

  @override
  String get onboardingHeadline => 'One place for your money and time.';

  @override
  String get onboardingBody =>
      'Plan your daily budget, shape your schedule, and understand your habits with Ori.';

  @override
  String get onboardingSample => 'Try sample data';

  @override
  String get onboardingLocal => 'Start fresh';

  @override
  String get onboardingLocalHint =>
      'Local data stays on this device. Sample data uses a separate database.';

  @override
  String get onboardingOffline => 'No account · on-device data';

  @override
  String get onboardingAppearance => 'Appearance';

  @override
  String get homeAvailableToday => 'Available today';

  @override
  String homeOfBudget(String amount) {
    return 'From a budget of $amount';
  }

  @override
  String homeBudgetUsage(String month, String amount) {
    return '$month • $amount used';
  }

  @override
  String get homeBudgetPrompt => 'Set a daily budget';

  @override
  String get homeBudgetSetTitle => 'Set daily budget';

  @override
  String get homeBudgetSetBody =>
      'Choose a daily spending limit. Ori subtracts today’s spending and active agenda reservations from it.';

  @override
  String get homeBudgetField => 'Daily budget';

  @override
  String get homeBudgetInvalid => 'The budget must be greater than zero.';

  @override
  String get homeAgendaProgress => 'Agenda progress';

  @override
  String homeAgendaDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get homeWalletBalance => 'Wallet balance';

  @override
  String get homeWalletEmpty => 'No wallets yet';

  @override
  String get homeWalletAddPrompt => 'Add a wallet';

  @override
  String homeOriInsightRemaining(int count) {
    return 'Ori: $count agendas left today.';
  }

  @override
  String get homeOriInsightAllDone => 'Ori: All agendas today are done.';

  @override
  String get homeOriInsightNoAgenda => 'Ori: No agendas today yet.';

  @override
  String get homeTodayAgenda => 'Today’s agenda';

  @override
  String get homeRecentTransactions => 'Recent transactions';

  @override
  String get homeReorder => 'Arrange home';

  @override
  String get homeReorderHint => 'Hold and drag to change the order.';

  @override
  String get homeReorderReset => 'Restore default order';

  @override
  String get homeEmptyTitle => 'Start with your wallet';

  @override
  String get homeEmptyBody =>
      'Add an opening balance so Orrery can calculate the money you have available.';

  @override
  String get homeTransactionsEmpty =>
      'No transactions yet. Tap + to record your first one.';

  @override
  String get homeAgendaEmpty => 'No agendas today yet.';

  @override
  String get sectionBudget => 'Daily budget';

  @override
  String get sectionAgendaProgress => 'Agenda progress';

  @override
  String get sectionWallet => 'Wallet balance';

  @override
  String get sectionOri => 'Ori insight';

  @override
  String get sectionTodayAgenda => 'Today’s agenda';

  @override
  String get sectionRecent => 'Recent transactions';

  @override
  String get cat_food => 'Food';

  @override
  String get cat_transport => 'Transport';

  @override
  String get cat_shopping => 'Shopping';

  @override
  String get cat_bills => 'Bills';

  @override
  String get cat_home => 'Housing';

  @override
  String get cat_health => 'Health';

  @override
  String get cat_fun => 'Entertainment';

  @override
  String get cat_other => 'Other';

  @override
  String get cat_salary => 'Salary';

  @override
  String get cat_bonus => 'Bonus';

  @override
  String get cat_gift => 'Gift';

  @override
  String get cat_investment => 'Investment';

  @override
  String get seed_wallet_cash => 'Cash';

  @override
  String get seed_agenda_standup => 'Morning standup';

  @override
  String get seed_agenda_review => 'Design review';

  @override
  String get seed_agenda_report => 'Send report';

  @override
  String get seed_agenda_kickoff => 'Concept presentation';

  @override
  String get seed_agenda_dinner => 'Dinner';

  @override
  String get seed_tx_breakfast => 'Breakfast';

  @override
  String get seed_tx_monthly_groceries => 'Monthly groceries';

  @override
  String get seed_tx_office_lunch => 'Office lunch';

  @override
  String get seed_tx_rent => 'House rent';

  @override
  String get seed_tx_fuel => 'Fuel';

  @override
  String get seed_tx_public_transport => 'Public transport';

  @override
  String get seed_tx_electricity => 'Electricity bill';

  @override
  String get seed_tx_snack => 'Snacks';

  @override
  String get seed_tx_salary => 'Monthly salary';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaSummaryTitle => 'Today’s summary';

  @override
  String agendaProgressCount(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get agendaStart => 'Start';

  @override
  String get agendaPause => 'Pause';

  @override
  String get agendaComplete => 'Complete';

  @override
  String get agendaEmpty => 'No agendas today yet.';

  @override
  String get agendaEmptyHint => 'Add your first agenda for today.';

  @override
  String get agendaAdd => 'Add agenda';

  @override
  String get agendaTitleLabel => 'Agenda name';

  @override
  String get agendaTimeLabel => 'Time (HH:mm)';

  @override
  String get agendaTimeInvalid => 'Use the 24-hour format, for example 19:00.';

  @override
  String agendaEstimateShort(String amount) {
    return 'Estimate $amount';
  }

  @override
  String get agendaEstimateField => 'Estimated cost';

  @override
  String get agendaWalletRequired =>
      'Choose a wallet for an agenda with an estimate.';

  @override
  String get agendaWalletNone => 'No wallet';

  @override
  String agendaReserved(String amount) {
    return 'Reserved $amount';
  }

  @override
  String get agendaStagePlanned => 'Planned';

  @override
  String get agendaStageRunning => 'In progress';

  @override
  String get agendaStageDone => 'Done';

  @override
  String get agendaStageCancelled => 'Cancelled';

  @override
  String get agendaModeNew => 'Record actual spending';

  @override
  String get agendaPaymentTitle => 'Complete agenda';

  @override
  String agendaPaymentBody(String title) {
    return 'Record the actual spending for “$title”.';
  }

  @override
  String get agendaActualLabel => 'Actual amount';

  @override
  String get agendaUseExisting => 'Link an expense you already recorded';

  @override
  String get agendaMarkDoneNoPay => 'Complete without recording spending';

  @override
  String get agendaReserveNote => 'Today’s budget reserves the estimated cost.';

  @override
  String get agendaRunningHint => 'In progress';

  @override
  String get agendaTitleRequired => 'Agenda name is required.';

  @override
  String get agendaWalletMissing => 'The wallet for this agenda was not found.';

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get quickAddAiHint => 'Try “coffee 25k” or “salary 5m”';

  @override
  String get quickAddTabType => 'Type';

  @override
  String get quickAddTabVoice => 'Voice';

  @override
  String get quickAddTabScan => 'Scan';

  @override
  String get quickAddTabManual => 'Manual';

  @override
  String get quickAddManualHint => 'Choose the kind of record below.';

  @override
  String get quickAddVoiceUnavailable =>
      'Voice input isn’t available yet. Use Type or Manual.';

  @override
  String get quickAddScanUnavailable =>
      'Receipt scanning isn’t available yet. Use Type or Manual.';

  @override
  String get quickAddAiUnavailable =>
      'I couldn’t find an amount in that text. Add one, like “coffee 25k”.';

  @override
  String get quickAddExpense => 'Expense';

  @override
  String get quickAddIncome => 'Income';

  @override
  String get quickAddTransfer => 'Transfer';

  @override
  String get quickAddAgenda => 'Agenda';

  @override
  String get quickAddInvestment => 'Investment';

  @override
  String get quickAddTradingJournal => 'Trading journal';

  @override
  String get quickAddHabit => 'Habits';

  @override
  String get quickAddDebt => 'Debt';

  @override
  String get quickAddSavings => 'Savings';

  @override
  String get quickAddAskOri => 'Ask Ori';

  @override
  String quickAddUnavailableTitle(String feature) {
    return '$feature is coming soon';
  }

  @override
  String get quickAddUnavailableBody =>
      'This feature isn’t active in the current migration phase yet.';

  @override
  String get composerExpenseTitle => 'Record expense';

  @override
  String get composerIncomeTitle => 'Record income';

  @override
  String get composerAmountLabel => 'Amount';

  @override
  String get composerTitleLabel => 'What for?';

  @override
  String get composerTitleHint => 'Transaction name';

  @override
  String get composerTitleRequired => 'Transaction name is required.';

  @override
  String get composerAmountRequired => 'Enter an amount greater than zero.';

  @override
  String get composerAmountTooLarge => 'That amount is too large.';

  @override
  String get composerCategoryLabel => 'Category';

  @override
  String get composerWalletLabel => 'Wallet';

  @override
  String get composerDateLabel => 'Date';

  @override
  String get composerMoreDetails => 'More details';

  @override
  String get composerNoteLabel => 'Note';

  @override
  String get composerNoteHint => 'Optional';

  @override
  String get composerSaveExpense => 'Save expense';

  @override
  String get composerSaveIncome => 'Save income';

  @override
  String get composerKeyDelete => 'Delete digit';

  @override
  String get composerSelectWallet => 'Choose a wallet';

  @override
  String get composerNoWalletTitle => 'No wallets yet';

  @override
  String get composerNoWalletBody => 'Add a wallet in Finance first.';

  @override
  String get composerGoToFinance => 'Open Finance';

  @override
  String get composerSavedExpense => 'Expense saved';

  @override
  String get composerSavedIncome => 'Income saved';

  @override
  String get composerDuplicateTitle => 'This looks like a duplicate';

  @override
  String composerDuplicateBody(String title, String amount) {
    return '“$title” for $amount already exists today. Save it anyway?';
  }

  @override
  String get composerSaveAnyway => 'Save anyway';

  @override
  String get composerInsufficient =>
      'This wallet doesn’t have enough balance for that expense.';

  @override
  String get composerDatePick => 'Pick a date';

  @override
  String get financeTitle => 'Finance';

  @override
  String get financeTotalBalance => 'Total balance';

  @override
  String get financeIncome => 'Income';

  @override
  String get financeExpense => 'Spending';

  @override
  String get financePeriodPrev => 'Previous month';

  @override
  String get financePeriodNext => 'Next month';

  @override
  String get financeCashflow => 'Cash flow';

  @override
  String get financeShortcutTransfer => 'Transfer';

  @override
  String get financeShortcutBudget => 'Budget';

  @override
  String get financeShortcutStatistics => 'Statistics';

  @override
  String get financeShortcutInvestments => 'Investments';

  @override
  String get financeWallets => 'Wallets';

  @override
  String financeWalletCount(String current, int total) {
    return 'Wallet $current of $total';
  }

  @override
  String get financeAddWallet => 'Add wallet';

  @override
  String get financeWalletName => 'Wallet name';

  @override
  String get financeWalletOpening => 'Opening balance';

  @override
  String get financeWalletType => 'Wallet type';

  @override
  String get financeWalletTypeBank => 'Bank';

  @override
  String get financeWalletTypeEwallet => 'E-wallet';

  @override
  String get financeWalletTypeCash => 'Cash';

  @override
  String get financeWalletNameRequired => 'Wallet name is required.';

  @override
  String get financeWalletOpeningInvalid =>
      'Opening balance can’t be negative.';

  @override
  String get financeWalletOpeningTooLarge => 'Opening balance is too large.';

  @override
  String get financeEmptyTitle => 'No wallets yet';

  @override
  String get financeEmptyBody => 'Add your first wallet to start recording.';

  @override
  String get financeNoTransactions => 'No transactions this month yet.';

  @override
  String get financeSearchHint => 'Search transactions…';

  @override
  String get financeSearchClear => 'Clear search';

  @override
  String get financeSearchEmpty => 'No matching transactions.';

  @override
  String get financeBucket1 => '1–7';

  @override
  String get financeBucket2 => '8–14';

  @override
  String get financeBucket3 => '15–21';

  @override
  String get financeBucket4 => '22–end';

  @override
  String financeCashflowSemantics(
    String bucket,
    String income,
    String expense,
  ) {
    return '$bucket: income $income, spending $expense';
  }

  @override
  String get entryDetailTitle => 'Transaction details';

  @override
  String get entryVoidAction => 'Void transaction';

  @override
  String get entryVoidedNote =>
      'This transaction is voided and no longer counted in balances or budgets.';

  @override
  String get entryVoided => 'Transaction voided';

  @override
  String get entryRestoreAction => 'Restore transaction';

  @override
  String get entryRestored => 'Transaction restored';

  @override
  String get entryVoidBlocked =>
      'This transaction is linked to a completed agenda and can’t be voided here.';

  @override
  String get entryVoidConfirmTitle => 'Void this transaction?';

  @override
  String get entryVoidConfirmBody =>
      'It will no longer count toward your balances or budget.';

  @override
  String get entryVoidConfirmYes => 'Yes, void it';

  @override
  String get oriTitle => 'Ori';

  @override
  String get oriGreeting => 'Hi, I’m Ori.';

  @override
  String get oriBody =>
      'I help you understand your money and time. Ask anything, or pick one of the ideas below.';

  @override
  String get oriLocalMode => 'Local mode · cloud AI off';

  @override
  String get oriPhaseNote =>
      'Cloud conversations connect in a later phase. The insights below are calculated directly from the data on this device.';

  @override
  String get oriSuggestionBudget => 'How much budget is left today?';

  @override
  String get oriSuggestionSpending => 'Where did my money go this month?';

  @override
  String get oriSuggestionAgenda => 'What’s my next agenda?';

  @override
  String get oriAskHint => 'Ask Ori…';

  @override
  String get oriSend => 'Send message';

  @override
  String get oriSpentToday => 'Spent today';

  @override
  String get oriReserved => 'Reserved';

  @override
  String oriReplyBudget(String amount, String spent, String reserved) {
    return 'Today’s remaining budget is $amount ($spent spent, $reserved reserved).';
  }

  @override
  String oriReplySpending(
    String amount,
    String category,
    String categoryAmount,
  ) {
    return 'This month you have spent $amount. The largest category is $category ($categoryAmount).';
  }

  @override
  String get oriReplySpendingEmpty =>
      'There is no spending recorded this month yet.';

  @override
  String oriReplyAgenda(String time, String title) {
    return 'Next agenda: $time — $title.';
  }

  @override
  String get oriReplyAgendaNone => 'There are no agendas left today.';

  @override
  String oriReplyFallback(String amount, int done, int total) {
    return 'I can’t answer open questions without cloud AI yet. Today’s summary: $amount available, $done of $total agendas done.';
  }

  @override
  String get oriUserLabel => 'You';

  @override
  String get oriAssistantLabel => 'Ori';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceTheme => 'Theme';

  @override
  String get themeSolar => 'Solar';

  @override
  String get themeLunar => 'Lunar';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get appearanceAccent => 'Accent color';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentOcean => 'Ocean';

  @override
  String get accentForest => 'Forest';

  @override
  String get accentOrange => 'Orange';

  @override
  String get appearanceDynamicColor => 'Dynamic color';

  @override
  String get appearanceDynamicUnsupported => 'Not supported on this device';

  @override
  String get appearanceLanguage => 'Language';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get appearanceMotion => 'Motion';

  @override
  String get motionFull => 'Full';

  @override
  String get motionReduced => 'Reduced';

  @override
  String get appearanceTextScale => 'Text size';

  @override
  String get textScaleNormal => 'Normal';

  @override
  String get textScaleLarge => 'Large · 1.3×';

  @override
  String get textScaleExtraLarge => 'Extra large · 1.6×';

  @override
  String get textScaleHuge => 'Maximum · 2×';

  @override
  String get appearanceHaptics => 'Haptics';

  @override
  String get hapticsOff => 'Off';

  @override
  String get hapticsLight => 'Light';

  @override
  String get hapticsFull => 'Full';

  @override
  String get appearancePreview => 'Live preview';

  @override
  String get amountMasked => 'Rp••••••';

  @override
  String get budgetBreakdownTitle => 'Budget breakdown';

  @override
  String get budgetSpentToday => 'Spent today';

  @override
  String get budgetReserved => 'Reserved for agendas';

  @override
  String get budgetAvailable => 'Available';

  @override
  String get budgetEdit => 'Change budget';

  @override
  String get entryVoidedBadge => 'Voided';

  @override
  String get composerUndone => 'Transaction undone';

  @override
  String get agendaEstimateInvalid => 'Estimate must be a valid amount.';

  @override
  String get agendaNoExisting => 'No matching expense from this wallet today.';

  @override
  String get agendaCompletedToast => 'Agenda completed';

  @override
  String get oriReplyBudgetUnset =>
      'You haven’t set a daily budget yet. Set one on Home to see what is available today.';

  @override
  String get walletColorLabel => 'Card color';

  @override
  String get walletColorOcean => 'Ocean';

  @override
  String get walletColorViolet => 'Violet';

  @override
  String get walletColorForest => 'Forest';

  @override
  String get walletColorSunset => 'Sunset';

  @override
  String get composerDetailsOpen => 'Hide details';

  @override
  String get homeReorderSection => 'Section order';

  @override
  String get errorAgendaState => 'The agenda changed. Reload and try again.';

  @override
  String get errorWalletNotFound => 'Wallet not found.';

  @override
  String get errorEntryNotFound => 'Transaction not found.';

  @override
  String get errorInvalidAmount => 'That amount is not valid.';

  @override
  String get errorInvalidEntry => 'The transaction details are incomplete.';

  @override
  String get errorAgendaLinkedEntry =>
      'This transaction is already linked to an agenda.';

  @override
  String get errorAgendaNotRunning =>
      'The agenda isn’t running or is already complete.';

  @override
  String get errorExistingEntryInvalid =>
      'A linked transaction must be an expense on the same day from the agenda’s wallet.';

  @override
  String get errorNoWalletForAgenda => 'Choose a wallet for this agenda first.';

  @override
  String get cat_transfer => 'Transfer';

  @override
  String get transferTitle => 'Transfer';

  @override
  String get transferOutTitle => 'Transfer out';

  @override
  String get transferInTitle => 'Transfer in';

  @override
  String get transferFromLabel => 'From';

  @override
  String get transferToLabel => 'To';

  @override
  String get transferNoteLabel => 'Note';

  @override
  String get transferNoteHint => 'Optional';

  @override
  String get transferSave => 'Save transfer';

  @override
  String get transferSaved => 'Transfer saved';

  @override
  String get transferSameWallet => 'Choose two different wallets.';

  @override
  String get transferInsufficient =>
      'The source wallet doesn’t have enough balance.';

  @override
  String get transferSwap => 'Swap wallets';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get statisticsNet => 'Net this month';

  @override
  String get statisticsByCategory => 'Spending by category';

  @override
  String get statisticsByCategoryEmpty =>
      'No spending recorded this month yet.';

  @override
  String get statisticsDaily => 'Daily spending';

  @override
  String get statisticsDailyEmpty =>
      'Spending bars will appear once you record a transaction.';

  @override
  String statisticsPeakDay(String day, String amount) {
    return 'Highest day: $day · $amount';
  }

  @override
  String get statisticsNoSpending => 'No spending recorded yet.';

  @override
  String statisticsAveragePerDay(String amount) {
    return 'Average per active day: $amount';
  }

  @override
  String statisticsTransactionCount(int count) {
    return '$count transactions';
  }

  @override
  String get quickAddMore => 'More';

  @override
  String get statisticsSpending => 'Spending';
}
