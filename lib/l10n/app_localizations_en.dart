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
  String get homeAllCaughtUp => 'You’re all caught up.';

  @override
  String get homeNotifications => 'Notifications';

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
  String get agendaAllDone => 'All done for today';

  @override
  String agendaRemainingMany(int count) {
    return '$count activities left';
  }

  @override
  String get agendaRemainingOne => 'One activity left';

  @override
  String agendaProgressCount(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get agendaStart => 'Start focus';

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
  String get agendaCategoryPersonal => 'Personal';

  @override
  String get agendaCategoryWork => 'Work';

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
  String get financeShortcutInvestments => 'Investment';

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
  String get financeBucket1 => '1-7';

  @override
  String get financeBucket2 => '8-14';

  @override
  String get financeBucket3 => '15-21';

  @override
  String get financeBucket4 => '22-end';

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
  String get oriHowCanIHelp => 'How can I help?';

  @override
  String get oriTodayTitle => 'Today';

  @override
  String get oriScheduleDinner => 'Schedule dinner';

  @override
  String get oriGreeting => 'Hi, I’m Ori.';

  @override
  String get oriBody =>
      'I help you understand your money and time. Ask anything, or pick one of the ideas below.';

  @override
  String get oriLocalMode => 'Local mode · cloud AI off';

  @override
  String get oriPhaseNote =>
      'Cloud AI is optional — add a free provider key in Ori settings. Without a key, insights stay calculated on this device.';

  @override
  String get oriSuggestionBudget => 'Budget left';

  @override
  String get oriSuggestionSpending => 'Monthly spending';

  @override
  String get oriSuggestionAgenda => 'Next agenda';

  @override
  String get oriPromptAgenda => 'What’s my next agenda?';

  @override
  String get oriPromptSpending => 'Where did my money go this month?';

  @override
  String get oriPromptBudget => 'What’s left in my budget?';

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
    return 'Your next agenda is $title at $time.';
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

  @override
  String get seed_savings_emergency => 'Emergency fund';

  @override
  String get seed_savings_holiday => 'Holiday fund';

  @override
  String get seed_debt_laptop => 'Laptop installment';

  @override
  String get seed_debt_laptop_note => 'Paid monthly';

  @override
  String get seed_debt_friend => 'Loan to Adit';

  @override
  String get seed_habit_water => 'Drink water';

  @override
  String get seed_habit_exercise => 'Exercise';

  @override
  String get seed_investment_bbca => 'BBCA shares';

  @override
  String get seed_investment_fund => 'Money market fund';

  @override
  String get seed_investment_gold => 'Digital gold';

  @override
  String planDeleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get planDeleteConfirmBody => 'This can’t be undone.';

  @override
  String get planInvalidName => 'Enter a name.';

  @override
  String get planInvalidAmount => 'Enter a valid amount.';

  @override
  String get planAmountTooLarge => 'That amount is too large.';

  @override
  String get planOptionalHint => 'Optional';

  @override
  String get planDeletedToast => 'Deleted';

  @override
  String get savingsTitle => 'Savings';

  @override
  String get savingsTotalSaved => 'Total saved';

  @override
  String savingsTotalTarget(String amount) {
    return 'of $amount target';
  }

  @override
  String savingsGoalCount(int count) {
    return '$count goals';
  }

  @override
  String get savingsEmptyTitle => 'No savings goals yet';

  @override
  String get savingsEmptyBody => 'Create a goal and add funds as you go.';

  @override
  String get savingsAddTitle => 'New savings goal';

  @override
  String get savingsNameLabel => 'Goal name';

  @override
  String get savingsNameHint => 'Emergency fund';

  @override
  String get savingsTargetLabel => 'Target amount';

  @override
  String get savingsInitialLabel => 'Already saved';

  @override
  String get savingsAddFunds => 'Add funds';

  @override
  String savingsDepositTitle(String name) {
    return 'Add to $name';
  }

  @override
  String get savingsDepositField => 'Amount';

  @override
  String get savingsDeposited => 'Funds added';

  @override
  String savingsProgressLabel(String saved, String target) {
    return '$saved of $target';
  }

  @override
  String savingsPercent(int percent) {
    return '$percent%';
  }

  @override
  String get savingsInitialTooHigh =>
      'Saved amount can’t be more than the target.';

  @override
  String get debtsTitle => 'Debts';

  @override
  String get debtsOwedByMe => 'I owe';

  @override
  String get debtsOwedToMe => 'Owed to me';

  @override
  String get debtsNetLabel => 'Net position';

  @override
  String get debtsEmptyTitle => 'No debts tracked';

  @override
  String get debtsEmptyBody => 'Track what you owe and what others owe you.';

  @override
  String get debtsAddTitle => 'New debt';

  @override
  String get debtsNameLabel => 'Name';

  @override
  String get debtsNameHint => 'Laptop installment';

  @override
  String get debtsDirectionLabel => 'Type';

  @override
  String get debtsTotalLabel => 'Total amount';

  @override
  String get debtsNoteLabel => 'Note';

  @override
  String debtsPaidLabel(String paid, String total) {
    return '$paid of $total paid';
  }

  @override
  String debtsRemaining(String amount) {
    return 'Remaining $amount';
  }

  @override
  String get debtsRecordPayment => 'Record payment';

  @override
  String debtsPaymentTitle(String name) {
    return 'Payment for $name';
  }

  @override
  String get debtsPaymentField => 'Payment amount';

  @override
  String get debtsPaymentWallet => 'Link to wallet';

  @override
  String get debtsPaymentNoWallet => 'Don’t link a wallet';

  @override
  String get debtsPaymentTooLarge =>
      'Payment is larger than the remaining balance.';

  @override
  String get debtsPaymentRecorded => 'Payment recorded';

  @override
  String get debtsSettledBadge => 'Settled';

  @override
  String get habitsTitle => 'Habits';

  @override
  String habitsTodayProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get habitsEmptyTitle => 'No habits yet';

  @override
  String get habitsEmptyBody =>
      'Add a habit and check in each day to build a streak.';

  @override
  String get habitsAddTitle => 'New habit';

  @override
  String get habitsNameLabel => 'Habit name';

  @override
  String get habitsNameHint => 'Drink water';

  @override
  String get habitsColorLabel => 'Color';

  @override
  String habitsStreak(int count) {
    return '$count day streak';
  }

  @override
  String get habitsStreakZero => 'No streak yet';

  @override
  String get habitsDoneToday => 'Done today';

  @override
  String get habitsNotDoneToday => 'Not done yet today';

  @override
  String habitsCheckDay(String habit, String day) {
    return 'Toggle $habit for $day';
  }

  @override
  String get investmentsTitle => 'Investments';

  @override
  String get investmentsPortfolioValue => 'Portfolio value';

  @override
  String get investmentsInvested => 'Invested';

  @override
  String get investmentsReturn => 'Return';

  @override
  String get investmentsAllocation => 'Allocation';

  @override
  String get investmentsEmptyTitle => 'No investments yet';

  @override
  String get investmentsEmptyBody =>
      'Add holdings to track cost, value, and return.';

  @override
  String get investmentsAddTitle => 'New investment';

  @override
  String get investmentsNameLabel => 'Asset name';

  @override
  String get investmentsNameHint => 'BBCA shares';

  @override
  String get investmentsTypeLabel => 'Asset type';

  @override
  String get investmentsCostLabel => 'Invested amount';

  @override
  String get investmentsValueLabel => 'Current value';

  @override
  String get investmentsNoteLabel => 'Note';

  @override
  String get investmentsUpdateValue => 'Update value';

  @override
  String investmentsUpdateTitle(String name) {
    return 'Update $name';
  }

  @override
  String get investmentsValueUpdated => 'Value updated';

  @override
  String get investmentTypeStock => 'Stock';

  @override
  String get investmentTypeFund => 'Fund';

  @override
  String get investmentTypeBond => 'Bond';

  @override
  String get investmentTypeGold => 'Gold';

  @override
  String get investmentTypeCrypto => 'Crypto';

  @override
  String get investmentTypeOther => 'Other';

  @override
  String investmentsOfPortfolio(int percent) {
    return '$percent% of portfolio';
  }

  @override
  String get tradingTitle => 'Trading journal';

  @override
  String get tradingRealizedPnl => 'Realized P&L';

  @override
  String get tradingWinRate => 'Win rate';

  @override
  String get tradingOpenTrades => 'Open';

  @override
  String get tradingClosedTrades => 'Closed';

  @override
  String tradingWinRateValue(int rate) {
    return '$rate%';
  }

  @override
  String get tradingEmptyTitle => 'No trades logged';

  @override
  String get tradingEmptyBody =>
      'Record entries and close them to see your P&L.';

  @override
  String get tradingAddTitle => 'New trade';

  @override
  String get tradingSymbolLabel => 'Symbol';

  @override
  String get tradingSymbolHint => 'BBCA';

  @override
  String get tradingDirectionLabel => 'Direction';

  @override
  String get tradingDirectionLong => 'Long';

  @override
  String get tradingDirectionShort => 'Short';

  @override
  String get tradingQuantityLabel => 'Quantity';

  @override
  String get tradingEntryLabel => 'Entry price';

  @override
  String get tradingExitLabel => 'Exit price';

  @override
  String get tradingFeeLabel => 'Fee';

  @override
  String get tradingNoteLabel => 'Note';

  @override
  String get tradingOpenBadge => 'Open';

  @override
  String get tradingClosedBadge => 'Closed';

  @override
  String get tradingCloseAction => 'Close trade';

  @override
  String tradingCloseTitle(String symbol) {
    return 'Close $symbol';
  }

  @override
  String get tradingClosedToast => 'Trade closed';

  @override
  String tradingEntrySummary(String qty, String price) {
    return '$qty @ $price';
  }

  @override
  String tradingExitSummary(String price) {
    return 'Exit $price';
  }

  @override
  String get tradingNotClosed => 'Not closed yet';

  @override
  String get tradingQuantityInvalid => 'Quantity must be greater than zero.';

  @override
  String get tradingSymbolRequired => 'Enter a symbol.';

  @override
  String get tradingInvalidPrice => 'Enter a valid price.';

  @override
  String get planSavedToast => 'Saved';

  @override
  String investmentsReturnValue(String amount, String percent) {
    return '$amount ($percent)';
  }

  @override
  String get debtsRemainingLabel => 'Remaining';

  @override
  String get habitsTodayLabel => 'Today';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get budgetMonthPrev => 'Previous month';

  @override
  String get budgetMonthNext => 'Next month';

  @override
  String get budgetUsedLabel => 'Used';

  @override
  String get budgetAvailableLabel => 'Available';

  @override
  String budgetOfTotal(String amount) {
    return 'Of $amount';
  }

  @override
  String get budgetCategoriesTitle => 'Categories';

  @override
  String get budgetEditAction => 'Edit';

  @override
  String get budgetCreateAction => 'Create budget';

  @override
  String get budgetEmptyTitle => 'No budget for this month';

  @override
  String get budgetEmptyBody =>
      'Set a monthly limit and split it across categories so spending stays intentional.';

  @override
  String get budgetEditorTitleNew => 'Create budget';

  @override
  String get budgetEditorTitleEdit => 'Edit budget';

  @override
  String get budgetEditorMonth => 'Month';

  @override
  String get budgetEditorTotal => 'Total budget';

  @override
  String get budgetEditorTotalInvalid => 'Enter a total greater than zero.';

  @override
  String get budgetEditorAllocations => 'Category limits';

  @override
  String get budgetEditorAllocationsOver =>
      'Category limits can’t exceed the total budget.';

  @override
  String get budgetEditorSave => 'Save budget';

  @override
  String get budgetEditorWarnings => 'Warnings';

  @override
  String get budgetEditorWarn80 => 'Warn at 80%';

  @override
  String get budgetEditorWarnLimit => 'Warn at the limit';

  @override
  String get budgetEditorDelete => 'Delete budget';

  @override
  String get budgetSavedToast => 'Budget saved';

  @override
  String get budgetDeletedToast => 'Budget deleted';

  @override
  String budgetOverBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String budgetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String budgetCategorySpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String get budgetViewBills => 'Upcoming bills';

  @override
  String get budgetViewWishlist => 'Wishlist';

  @override
  String get budgetOverviewLabel => 'Monthly overview';

  @override
  String get budgetSpentThisMonth => 'Spent this month';

  @override
  String get billsTitle => 'Bills';

  @override
  String get billsUpcomingTitle => 'Upcoming bills';

  @override
  String get billsDueThisMonth => 'Due this month';

  @override
  String billsRemainingMonth(String month) {
    return 'Left in $month';
  }

  @override
  String billsPaidOfTotal(String paid, String total) {
    return '$paid of $total';
  }

  @override
  String get billsUnpaidSection => 'To pay';

  @override
  String get billsPaidSection => 'Paid';

  @override
  String get billsAddTitle => 'New bill';

  @override
  String get billsEditTitle => 'Edit bill';

  @override
  String get billsEmptyTitle => 'No bills yet';

  @override
  String get billsEmptyBody =>
      'Add recurring bills so due dates and payments stay in one place.';

  @override
  String get billsNameLabel => 'Name';

  @override
  String get billsNameRequired => 'Enter a name.';

  @override
  String get billsAmountLabel => 'Amount';

  @override
  String get billsAmountInvalid => 'Enter a valid amount.';

  @override
  String get billsDueDayLabel => 'Due day';

  @override
  String get billsDueDayInvalid => 'Choose a day between 1 and 31.';

  @override
  String get billsRepeatLabel => 'Repeat';

  @override
  String get billsRepeatMonthly => 'Every month';

  @override
  String get billsWalletLabel => 'Wallet';

  @override
  String get billsNoWallet => 'No wallet';

  @override
  String get billsWalletRequired => 'Choose a wallet to pay from.';

  @override
  String get billsReminderLabel => 'Reminder';

  @override
  String get billsReminderSameDay => 'Same day';

  @override
  String billsReminderDays(int days) {
    return '$days days before';
  }

  @override
  String billsReminderLabelDays(int days) {
    return 'Remind $days days before';
  }

  @override
  String get billsSave => 'Save bill';

  @override
  String get billsSavedToast => 'Bill saved';

  @override
  String get billsDeletedToast => 'Bill deleted';

  @override
  String get billsPayAction => 'Mark as paid';

  @override
  String get billsPayConfirmTitle => 'Record payment?';

  @override
  String get billsPayConfirmBody =>
      'Make sure you’ve paid. Orrery only records the transaction.';

  @override
  String get billsPayConfirmAction => 'Yes, paid';

  @override
  String get billsPaymentRecorded => 'Payment recorded';

  @override
  String get billsPaidBadge => 'Paid';

  @override
  String get billsUnpaidBadge => 'Unpaid';

  @override
  String get billsOverdueBadge => 'Overdue';

  @override
  String billsDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get billsNoBillsMonth => 'No bills due this month.';

  @override
  String billsOverBudgetNote(String amount) {
    return 'Paying now will exceed the bills budget by $amount.';
  }

  @override
  String get billsEditAction => 'Edit bill';

  @override
  String get billsAddAction => 'Add bill';

  @override
  String get billsPaymentDetailTitle => 'Payment details';

  @override
  String billsPayFromWallet(String wallet) {
    return 'Pay from $wallet';
  }

  @override
  String get wishlistTitle => 'Wishlist';

  @override
  String get wishlistToBuy => 'Want to buy';

  @override
  String get wishlistAddTitle => 'Add item';

  @override
  String get wishlistEditTitle => 'Edit item';

  @override
  String get wishlistNameLabel => 'Name';

  @override
  String get wishlistNameRequired => 'Enter a name.';

  @override
  String get wishlistPriceLabel => 'Price';

  @override
  String get wishlistPriceInvalid => 'Enter a valid price.';

  @override
  String get wishlistSave => 'Save item';

  @override
  String get wishlistSavedToast => 'Item saved';

  @override
  String get wishlistDeletedToast => 'Item deleted';

  @override
  String get wishlistEmptyTitle => 'Nothing on your wishlist';

  @override
  String get wishlistEmptyBody =>
      'Add something you’re considering and see how it affects your budget before buying.';

  @override
  String get wishlistSimulationTitle => 'Purchase simulation';

  @override
  String get wishlistAvailableNow => 'Available now';

  @override
  String get wishlistAfterPurchase => 'After buying';

  @override
  String wishlistPerDayNote(String amount, int days) {
    return 'If bought today, about $amount per day is left for the next $days days.';
  }

  @override
  String get wishlistRecordPurchase => 'Record purchase';

  @override
  String get wishlistLater => 'Maybe later';

  @override
  String get wishlistChooseWallet => 'Pay from';

  @override
  String get wishlistPurchasedToast => 'Purchase recorded';

  @override
  String get wishlistSimulateHint =>
      'See how this purchase affects your budget.';

  @override
  String get focusTitle => 'Focus';

  @override
  String get focusReadyTitle => 'Ready to focus';

  @override
  String get focusSelectActivity => 'What are you working on?';

  @override
  String get focusActivityHint => 'e.g. Concept presentation';

  @override
  String get focusActivityRequired => 'Enter an activity first.';

  @override
  String get focusStart => 'Start';

  @override
  String get focusPause => 'Pause';

  @override
  String get focusResume => 'Resume';

  @override
  String get focusFinish => 'Finish';

  @override
  String get focusFinishEarlyTitle => 'End session early?';

  @override
  String get focusFinishEarlyBody =>
      'Your focused time so far will still be saved.';

  @override
  String get focusFinishEarlyConfirm => 'End session';

  @override
  String get focusKeepGoing => 'Keep going';

  @override
  String get focusBreakTitle => 'Take a short break';

  @override
  String get focusBreakBody => 'Five minutes to reset before the next session.';

  @override
  String get focusSkipBreak => 'Skip break';

  @override
  String get focusNextSession => 'Next session';

  @override
  String get focusSessionClearedTitle => 'Session complete';

  @override
  String focusSessionClearedBody(int minutes) {
    return 'Nice work. You focused for $minutes minutes.';
  }

  @override
  String get focusHistoryTitle => 'Focus history';

  @override
  String get focusStatsTitle => 'Focus statistics';

  @override
  String get focusToday => 'Today';

  @override
  String get focusYesterday => 'Yesterday';

  @override
  String get focusOlder => 'Earlier';

  @override
  String focusMinutesCount(int minutes) {
    return '$minutes min';
  }

  @override
  String focusSessionMeta(String time, int minutes) {
    return '$time • $minutes min';
  }

  @override
  String get focusSevenDayMinutes => 'Minutes in 7 days';

  @override
  String focusSevenDayValue(int minutes) {
    return '$minutes minutes';
  }

  @override
  String focusSessionsDone(int count) {
    return '$count sessions completed';
  }

  @override
  String get focusAverageLabel => 'Average';

  @override
  String focusAverageValue(int minutes) {
    return '$minutes min per session';
  }

  @override
  String get focusHistoryAction => 'History';

  @override
  String get focusStatsAction => 'Statistics';

  @override
  String get focusStartAction => 'Start focus';

  @override
  String get focusNoHistory => 'No focus sessions yet.';

  @override
  String focusSessionOf(int current, String total) {
    return 'Session $current of $total';
  }

  @override
  String get focusEndedEarly => 'Ended early';

  @override
  String get focusCompleted => 'Completed';

  @override
  String get focusReadyHint => 'Choose a duration and start when you’re ready.';

  @override
  String get focusChooseDuration => 'Duration';

  @override
  String get focusInterrupted => 'Session ended early';

  @override
  String get focusBack => 'Back';

  @override
  String get focusHistoryEmptyTitle => 'No sessions yet';

  @override
  String get focusHistoryEmptyBody =>
      'Start a focus session and it will appear here.';

  @override
  String get focusStatTotal => 'Total sessions';

  @override
  String get focusStatMinutes => 'Total minutes';

  @override
  String get focusStatDays => 'Active days';

  @override
  String get seed_bill_rent => 'Room rent';

  @override
  String get seed_bill_internet => 'Home internet';

  @override
  String get seed_bill_electricity => 'Electricity';

  @override
  String get seed_wishlist_shoes => 'Running shoes';

  @override
  String get seed_wishlist_headphones => 'Headphones';

  @override
  String get seed_focus_presentation => 'Concept presentation';

  @override
  String get seed_focus_mikrotik => 'MikroTik study';

  @override
  String get seed_focus_design => 'Design revision';

  @override
  String get seed_focus_writing => 'Writing practice';

  @override
  String get seed_focus_reading => 'Reading';

  @override
  String get seed_focus_research => 'Research';

  @override
  String get budgetWarningBadge => '80% used';

  @override
  String get budgetReachedBadge => 'Limit reached';

  @override
  String get budgetOverBadge => 'Over budget';

  @override
  String get budgetNoCategories =>
      'No category limits yet. Edit the budget to split your total.';

  @override
  String focusSavedMinutes(int minutes) {
    return 'Saved $minutes minutes of focus.';
  }

  @override
  String get focusSeeStats => 'See statistics';

  @override
  String get focusRecentActivities => 'Recent activities';

  @override
  String billsPaidOn(String date) {
    return 'Paid $date';
  }

  @override
  String get billsNoWalletOption => 'Cash / decide later';

  @override
  String get focusNoActivity => 'No activity';

  @override
  String get wishlistSimulateAction => 'Simulate';

  @override
  String get focusRunningTitle => 'Focus session';

  @override
  String get focusPausedTitle => 'Paused';

  @override
  String get focusBreakHeader => 'Break';

  @override
  String get focusInterruptedTitle => 'Session interrupted';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get profilePhotoHint =>
      'Choose a preset avatar or pick a photo from your gallery. Photos stay on this device.';

  @override
  String get profilePhotoGallery => 'Choose from gallery';

  @override
  String get profilePhotoPresets => 'Preset avatars';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoPickFailed => 'Couldn’t open the gallery. Try again.';

  @override
  String profilePresetLabel(int number) {
    return 'Avatar preset $number';
  }

  @override
  String get profileName => 'Display name';

  @override
  String get profileNameHint => 'How Ori greets you';

  @override
  String get profileNameSave => 'Save name';

  @override
  String get profileNameSaved => 'Name updated.';

  @override
  String get profileDemo => 'Sample profile';

  @override
  String get profileLocal => 'Local profile';

  @override
  String get profileNone => 'No profile selected';

  @override
  String get profileLocalNote =>
      'Local-first account. Data stays on this device.';

  @override
  String get sectionInfo => 'Rates & holidays';

  @override
  String get homeWidgetsManage => 'Manage widgets';

  @override
  String get homeWidgetsVisibility => 'Show or hide home widgets';

  @override
  String get homeWidgetHide => 'Hide widget';

  @override
  String get homeWidgetShow => 'Show widget';

  @override
  String get homeWidgetsAllHidden => 'All home widgets are hidden.';

  @override
  String get infoTitle => 'Rates & holidays';

  @override
  String get infoRatesTitle => 'Exchange rates';

  @override
  String get infoNextHoliday => 'Next holiday';

  @override
  String get infoEmpty =>
      'Load free exchange rates and Indonesian public holidays.';

  @override
  String get infoLoad => 'Load data';

  @override
  String get infoRefresh => 'Refresh';

  @override
  String get infoLoading => 'Loading…';

  @override
  String get infoError => 'Couldn’t load data. Check your connection.';

  @override
  String infoUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String infoRate(String code, String amount) {
    return '1 $code = $amount';
  }

  @override
  String infoHolidayOn(String date, String name) {
    return '$date · $name';
  }

  @override
  String get infoNoHoliday => 'No upcoming holiday found.';

  @override
  String get infoNoRates => 'No rates available.';

  @override
  String get oriSettings => 'Ori AI settings';

  @override
  String get oriAiMode => 'AI mode';

  @override
  String get oriAiLocal => 'Local only · no network';

  @override
  String get oriAiGroq => 'Groq (free API key)';

  @override
  String get oriAiGemini => 'Google Gemini (free API key)';

  @override
  String get oriAiOpenRouter => 'OpenRouter (free models)';

  @override
  String get oriAiApiKey => 'API key';

  @override
  String get oriAiApiKeyHint => 'Stored on this device only';

  @override
  String get oriAiModel => 'Model';

  @override
  String get oriAiModelHint => 'Leave blank for default';

  @override
  String get oriAiSave => 'Save AI settings';

  @override
  String get oriAiNote =>
      'Cloud AI sends your question and a minimal ledger summary to the provider you choose. Privacy mode masks amounts. Your key stays on this device except when calling that provider.';

  @override
  String oriCloudMode(String provider) {
    return 'Cloud AI · $provider';
  }

  @override
  String get oriThinking => 'Ori is thinking…';

  @override
  String get oriCloudError =>
      'Cloud AI couldn’t be reached — showing the local answer.';

  @override
  String get oriCloudMissingKey =>
      'Add a free API key in Ori settings to use cloud AI.';
}
