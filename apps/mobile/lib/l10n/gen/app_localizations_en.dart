// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'MIZAN';

  @override
  String get appTagline => 'Your money, in balance';

  @override
  String get navHome => 'Home';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navBudgets => 'Budgets';

  @override
  String get navDebts => 'Debts';

  @override
  String get navMore => 'More';

  @override
  String get quickAdd => 'Add';

  @override
  String get actionExpense => 'Expense';

  @override
  String get actionIncome => 'Income';

  @override
  String get actionTransfer => 'Transfer';

  @override
  String get actionPayInstallment => 'Pay installment';

  @override
  String get actionCollectDebt => 'Collect debt';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonDone => 'Done';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonInvalidAmount => 'Enter a valid amount';

  @override
  String get commonError => 'Something went wrong. Please try again.';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This part of MIZAN is being built and will arrive in an upcoming update.';

  @override
  String get introTitle1 => 'All your money in one place';

  @override
  String get introBody1 =>
      'Cash, bank accounts and wallets, with an accurate total.';

  @override
  String get introTitle2 => 'Plan with confidence';

  @override
  String get introBody2 =>
      'Budgets, debts, bills and savings goals, with timely reminders.';

  @override
  String get introTitle3 => 'Private by design';

  @override
  String get introBody3 =>
      'Your data stays encrypted on your device. Nothing is sent without your consent.';

  @override
  String get introStart => 'Get started';

  @override
  String get setupLanguageTitle => 'Choose your language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get setupCurrencyTitle => 'Base currency';

  @override
  String get setupCurrencyBody =>
      'Totals and reports are shown in this currency.';

  @override
  String get setupAccountTitle => 'Create your first account';

  @override
  String get setupAccountBody => 'You can add more accounts later.';

  @override
  String get accountName => 'Account name';

  @override
  String get accountNameHint => 'e.g. My wallet';

  @override
  String get accountType => 'Account type';

  @override
  String get accountCurrency => 'Currency';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeBank => 'Bank account';

  @override
  String get accountTypeVodafoneCash => 'Vodafone Cash';

  @override
  String get accountTypeInstapay => 'InstaPay';

  @override
  String get accountTypeCard => 'Bank card';

  @override
  String get accountTypeOther => 'Other';

  @override
  String get setupAppearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get setupLockTitle => 'Protect MIZAN';

  @override
  String get setupLockBody =>
      'Choose a PIN to open the app. It is stored only as a secure hash.';

  @override
  String get pinLength4 => '4 digits';

  @override
  String get pinLength6 => '6 digits';

  @override
  String get pinEnter => 'Enter PIN';

  @override
  String get pinConfirm => 'Confirm PIN';

  @override
  String get pinMismatch => 'PINs do not match. Try again.';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String pinLockedOut(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String get useBiometrics => 'Unlock with fingerprint or Face ID';

  @override
  String get biometricReason => 'Unlock MIZAN';

  @override
  String get setupLockSkip => 'Not now';

  @override
  String get setupFinish => 'Finish';

  @override
  String get unlockTitle => 'MIZAN is locked';

  @override
  String get dashboardTitle => 'Overview';

  @override
  String get dashboardCustomize => 'Customize';

  @override
  String get dashboardRestoreDefaults => 'Restore default layout';

  @override
  String get dashboardHideBalances => 'Hide balances';

  @override
  String get dashboardShowBalances => 'Show balances';

  @override
  String get dashboardEditHint =>
      'Drag to reorder. Use the switch to show or hide a card.';

  @override
  String get cardTotalBalance => 'Total balance';

  @override
  String get cardMonthlyIncome => 'Income this month';

  @override
  String get cardMonthlyExpenses => 'Expenses this month';

  @override
  String get cardBudgetRemaining => 'Budget remaining';

  @override
  String get cardUpcomingDebts => 'Upcoming debts & installments';

  @override
  String get cardDueBills => 'Bills due';

  @override
  String get cardSavingsGoals => 'Savings goals';

  @override
  String get cardEmergencyFund => 'Emergency fund';

  @override
  String get cardCharts => 'Charts';

  @override
  String get cardHealthScore => 'Financial health';

  @override
  String get cardAlerts => 'Alerts';

  @override
  String cardAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
      zero: 'No accounts',
    );
    return '$_temp0';
  }

  @override
  String get cardEmptyTransactions => 'Appears once you record transactions.';

  @override
  String get cardEmptyBudget => 'Set a budget to track what\'s left.';

  @override
  String get cardEmptyDebts => 'No upcoming debts or installments.';

  @override
  String get cardEmptyBills => 'No bills due.';

  @override
  String get cardEmptyGoals => 'No savings goals yet.';

  @override
  String get cardEmptyEmergency => 'No emergency fund target yet.';

  @override
  String get cardEmptyHealth => 'Not enough data for a reliable score yet.';

  @override
  String get cardEmptyAlerts => 'You\'re all caught up.';

  @override
  String get moreAccounts => 'Accounts & wallets';

  @override
  String get moreZakat => 'Zakat';

  @override
  String get moreReports => 'Reports';

  @override
  String get moreAiAdvisor => 'AI advisor';

  @override
  String get moreSettings => 'Settings';

  @override
  String get moreHelp => 'Help center';

  @override
  String get moreBackup => 'Backup';

  @override
  String get moreDevices => 'Devices';

  @override
  String get moreAbout => 'About';

  @override
  String get accountsArchived => 'Archived';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsBaseCurrency => 'Base currency';

  @override
  String get settingsBaseCurrencyLocked =>
      'Changing the base currency arrives with multi-currency support.';

  @override
  String get settingsSecurity => 'App lock';

  @override
  String get settingsLockOn => 'On';

  @override
  String get settingsLockOff => 'Off';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutPrivacy =>
      'No ads. No tracking. Your financial data is never sold.';

  @override
  String get balanceHidden => 'Hidden';

  @override
  String get txTitle => 'Transactions';

  @override
  String get txSearchHint => 'Search description or note';

  @override
  String get txEmpty => 'No transactions yet. Tap + to add one.';

  @override
  String get txNoResults => 'No transactions match these filters.';

  @override
  String get txAll => 'All';

  @override
  String get txKindExpense => 'Expense';

  @override
  String get txKindIncome => 'Income';

  @override
  String get txKindTransfer => 'Transfer';

  @override
  String get txKindRefund => 'Refund';

  @override
  String get txKindAdjustment => 'Balance adjustment';

  @override
  String get txTip => 'Tip';

  @override
  String get txNewExpense => 'New expense';

  @override
  String get txNewIncome => 'New income';

  @override
  String get txNewTransfer => 'New transfer';

  @override
  String get txEdit => 'Edit transaction';

  @override
  String get txDetails => 'Transaction details';

  @override
  String get txAmount => 'Amount';

  @override
  String get txCurrency => 'Currency';

  @override
  String get txAccount => 'Account';

  @override
  String get txFromAccount => 'From account';

  @override
  String get txToAccount => 'To account';

  @override
  String get txCategory => 'Category';

  @override
  String get txSplitCategories => 'Split across categories';

  @override
  String get txSplitAccounts => 'Pay from several accounts';

  @override
  String get txAddLine => 'Add line';

  @override
  String txRemaining(String amount) {
    return 'Remaining to assign: $amount';
  }

  @override
  String get txDate => 'Date';

  @override
  String get txTime => 'Time';

  @override
  String get txDescription => 'Description (optional)';

  @override
  String get txNote => 'Notes';

  @override
  String get txNecessity => 'How necessary?';

  @override
  String get necessityEssential => 'Essential';

  @override
  String get necessityImportant => 'Important';

  @override
  String get necessityLuxury => 'Luxury';

  @override
  String get txTipAmount => 'Tip (optional)';

  @override
  String txRate(String from, String to) {
    return 'Exchange rate: 1 $from = ? $to';
  }

  @override
  String get txRateHint =>
      'Saved with this transaction and never changed later.';

  @override
  String txAccountAmount(String currency) {
    return 'Amount charged to the account ($currency)';
  }

  @override
  String txReceivedAmount(String currency) {
    return 'Amount received ($currency)';
  }

  @override
  String get txSaved => 'Saved';

  @override
  String get txDelete => 'Move to trash';

  @override
  String get txDeleteConfirm =>
      'Move this transaction to the trash? You can restore it within 30 days.';

  @override
  String get txDeleted => 'Moved to trash';

  @override
  String get txUndo => 'Undo';

  @override
  String get txRefund => 'Record a refund';

  @override
  String txRefundable(String amount) {
    return 'Refundable: $amount';
  }

  @override
  String get txRefunds => 'Refunds and tips';

  @override
  String txRateInfo(String rate, String source, String date) {
    return 'Rate $rate ($source, $date)';
  }

  @override
  String txInBase(String amount) {
    return 'In base currency: $amount';
  }

  @override
  String get txNoAccounts => 'Add an account first.';

  @override
  String get txLinkedHint => 'Created by a bill or debt. Undo it from there.';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodAll => 'All time';

  @override
  String get errNonPositiveAmount => 'Enter an amount greater than zero.';

  @override
  String get errZeroAdjustment => 'The adjustment cannot be zero.';

  @override
  String get errNoAccount => 'Choose an account.';

  @override
  String get errAllocationMismatch =>
      'Account amounts must add up to the total.';

  @override
  String get errSplitMismatch => 'Category amounts must add up to the total.';

  @override
  String get errSplitRequired => 'Choose a category.';

  @override
  String get errSameAccountTransfer => 'Choose two different accounts.';

  @override
  String get errMissingRate =>
      'Enter the exchange rate and the account amount.';

  @override
  String get errRefundExceeds => 'Refunds cannot exceed the original expense.';

  @override
  String get errNegativePart => 'Each part must be greater than zero.';

  @override
  String get errAccountArchived => 'This account is archived.';

  @override
  String get errPeriodClosed =>
      'This date is in a closed period. Reopen it first.';

  @override
  String get errParentMissing =>
      'The original expense is missing or in the trash.';

  @override
  String get errCategoryInUse => 'This category is used. Archive it instead.';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoryAdd => 'Add category';

  @override
  String get categoryName => 'Category name';

  @override
  String get categoryParent => 'Parent category (optional)';

  @override
  String get categoryNone => 'None';

  @override
  String get categoryRename => 'Rename';

  @override
  String get categoryArchive => 'Archive';

  @override
  String get categoryUnarchive => 'Unarchive';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonArchived => 'Archived';

  @override
  String get commonShowArchived => 'Show archived';

  @override
  String get accountAdd => 'Add account';

  @override
  String get accountEdit => 'Edit account';

  @override
  String get accountBalance => 'Current balance';

  @override
  String get accountArchive => 'Archive account';

  @override
  String get accountUnarchive => 'Unarchive account';

  @override
  String get accountArchiveHint =>
      'Archived accounts keep their history and balance.';

  @override
  String get accountAdjust => 'Adjust balance';

  @override
  String get accountAdjustHint =>
      'Enter the real balance. The difference is saved as a logged adjustment.';

  @override
  String get accountActualBalance => 'Actual balance';

  @override
  String get accountTransactions => 'Transactions';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmpty => 'The trash is empty.';

  @override
  String get trashHint => 'Items are deleted for good after 30 days.';

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashPurge => 'Delete for good';

  @override
  String get trashPurgeConfirm => 'Delete for good? This cannot be undone.';

  @override
  String trashDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String get activityTitle => 'Activity log';

  @override
  String get activityEmpty => 'No activity yet.';

  @override
  String get activityBefore => 'Before';

  @override
  String get activityAfter => 'After';

  @override
  String get ratesTitle => 'Exchange rates';

  @override
  String get ratesEmpty => 'No rates yet. Add one manually.';

  @override
  String get ratesAdd => 'Add rate';

  @override
  String get ratesFrom => 'From';

  @override
  String get ratesTo => 'To';

  @override
  String get ratesValue => 'Rate';

  @override
  String get ratesManual => 'Manual';

  @override
  String get ratesHint => 'Updating a rate never changes past transactions.';

  @override
  String get moreCategories => 'Categories';

  @override
  String get moreTrash => 'Trash';

  @override
  String get moreActivity => 'Activity log';

  @override
  String get moreRates => 'Exchange rates';

  @override
  String cardNet(String amount) {
    return 'Net: $amount';
  }

  @override
  String get cardOtherCurrencies => 'Other currencies (no rate yet):';

  @override
  String get budgetsTitle => 'Budget & savings';

  @override
  String get budgetMonthly => 'Monthly budget';

  @override
  String get budgetNone => 'No monthly budget yet.';

  @override
  String get budgetSet => 'Set budget';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String budgetOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String get budgetCategories => 'Category budgets';

  @override
  String get budgetAddCategory => 'Add category budget';

  @override
  String get budgetAmount => 'Budget amount';

  @override
  String get budgetZeroRemoves => 'Enter 0 to remove it.';

  @override
  String budgetAlert(String name, int percent) {
    return '$name: $percent% of the budget used';
  }

  @override
  String get limitsTitle => 'Spending limits';

  @override
  String get limitDaily => 'Daily limit';

  @override
  String get limitWeekly => 'Weekly limit';

  @override
  String limitToday(String amount) {
    return 'Spent today: $amount';
  }

  @override
  String limitThisWeek(String amount) {
    return 'Spent this week: $amount';
  }

  @override
  String limitAverage(String amount) {
    return 'Daily average this month: $amount';
  }

  @override
  String get monthStartDay => 'Financial month starts on day';

  @override
  String get monthStartHint => 'Changing it does not change past records.';

  @override
  String get planTitle => 'Monthly plan';

  @override
  String get planExpectedIncome => 'Expected income';

  @override
  String get planIncomeHint => 'Based on recurring income, or edit it.';

  @override
  String get planBills => 'Bills';

  @override
  String get planInstallments => 'Installments and debts';

  @override
  String get planRecurring => 'Recurring expenses';

  @override
  String get planGoals => 'Savings goals';

  @override
  String get planAvailable => 'Available to spend';

  @override
  String get goalsTitle => 'Savings goals';

  @override
  String get goalsEmpty => 'No goals yet.';

  @override
  String get goalAdd => 'Add goal';

  @override
  String get goalName => 'Goal name';

  @override
  String get goalTarget => 'Target amount';

  @override
  String get goalDeadline => 'Target date (optional)';

  @override
  String get goalNoDeadline => 'No date';

  @override
  String get goalDeposit => 'Add money';

  @override
  String get goalWithdraw => 'Take money';

  @override
  String goalSaved(String saved, String target, int percent) {
    return '$saved of $target · $percent%';
  }

  @override
  String goalPerMonth(String amount) {
    return '$amount per month to finish on time';
  }

  @override
  String goalPerWeek(String amount) {
    return '$amount per week';
  }

  @override
  String get goalDone => 'Goal reached! 🎉';

  @override
  String get goalEarmarkHint =>
      'Money stays in your accounts but is set aside from what you can spend.';

  @override
  String get goalArchive => 'Archive goal';

  @override
  String get emergencyTitle => 'Emergency fund';

  @override
  String get emergencySetup => 'Set up emergency fund';

  @override
  String get emergencyMonths => 'Months of essential spending';

  @override
  String emergencyAuto(String amount) {
    return 'Automatic target: $amount';
  }

  @override
  String get emergencyAutoHint =>
      'Average essential spending of the last 3 months × months.';

  @override
  String get emergencyManual => 'Set the target manually';

  @override
  String get emergencyWithdrawWarning =>
      'You are taking money from your emergency fund.';

  @override
  String get emergencyLow => 'Emergency fund is below 50% of its target.';

  @override
  String get canBuyTitle => 'Can I buy it?';

  @override
  String get canBuyPrice => 'Price';

  @override
  String get canBuyCheck => 'Check';

  @override
  String get canBuyYes => 'Yes, you can afford it.';

  @override
  String get canBuyCareful => 'You can, but be careful.';

  @override
  String get canBuyNo => 'Not now.';

  @override
  String canBuyAvailable(String amount) {
    return 'Spendable now (balances minus savings): $amount';
  }

  @override
  String canBuyUpcoming(String amount) {
    return 'Commitments in the next 30 days: $amount';
  }

  @override
  String canBuyAfter(String amount) {
    return 'Left after buying and commitments: $amount';
  }

  @override
  String get reasonNotEnoughCash =>
      'The price is more than your spendable money.';

  @override
  String get reasonBreaksCommitments =>
      'You would not cover upcoming bills and installments.';

  @override
  String get reasonOverBudget =>
      'It is more than what is left of this month\'s budget.';

  @override
  String get reasonDelaysGoals => 'It would delay your savings goals.';

  @override
  String get reasonAffordable =>
      'Money covers the purchase and your commitments.';

  @override
  String get canBuyBaseOnly =>
      'Only accounts in your base currency are counted.';

  @override
  String get debtsTitle => 'Debts & installments';

  @override
  String get debtPayable => 'I owe';

  @override
  String get debtReceivable => 'Owed to me';

  @override
  String get debtsEmpty => 'No debts here.';

  @override
  String get debtAdd => 'Add debt';

  @override
  String get debtCounterparty => 'Person or company';

  @override
  String get debtTotal => 'Total amount';

  @override
  String get debtHasInstallments => 'Pay in installments';

  @override
  String get debtInstallmentAmount => 'Installment amount';

  @override
  String get debtInstallmentCount => 'Number of installments';

  @override
  String get debtFirstDue => 'First due date';

  @override
  String get debtFrequency => 'Frequency';

  @override
  String debtRemaining(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String debtPaid(String amount) {
    return 'Paid: $amount';
  }

  @override
  String get debtPay => 'Pay';

  @override
  String get debtCollect => 'Collect';

  @override
  String get debtClosed => 'Settled';

  @override
  String debtNext(String amount, String date) {
    return 'Next: $amount on $date';
  }

  @override
  String get debtOverdue => 'Overdue';

  @override
  String get debtInstallments => 'Installments';

  @override
  String get debtPayments => 'Payments';

  @override
  String get debtUndoPayment => 'Undo payment';

  @override
  String get debtOverpay => 'This is more than what is left.';

  @override
  String get debtDelete => 'Delete debt';

  @override
  String get billsTitle => 'Bills & subscriptions';

  @override
  String get billsEmpty => 'No bills yet.';

  @override
  String get billAdd => 'Add bill';

  @override
  String get billName => 'Provider name';

  @override
  String get billType => 'Type';

  @override
  String get billNextDue => 'Next due date';

  @override
  String get billPay => 'Pay now';

  @override
  String get billPaid => 'Paid';

  @override
  String get billDue => 'Due';

  @override
  String get billCancelled => 'Cancelled';

  @override
  String get billCancel => 'Stop this bill';

  @override
  String get billCancelHint => 'Paid expenses are kept.';

  @override
  String get billUndo => 'Undo payment';

  @override
  String billMonthlyTotal(String month, String year) {
    return 'Subscriptions: $month per month · $year per year';
  }

  @override
  String billPriceUp(String old, String now) {
    return 'Price went up from $old to $now';
  }

  @override
  String get billHistory => 'History';

  @override
  String get billAlreadyPaid => 'This bill is already paid.';

  @override
  String get billTypeElectricity => 'Electricity';

  @override
  String get billTypeWater => 'Water';

  @override
  String get billTypeGas => 'Gas';

  @override
  String get billTypeInternet => 'Internet';

  @override
  String get billTypeMobile => 'Mobile';

  @override
  String get billTypeRent => 'Rent';

  @override
  String get billTypeDigital => 'Digital subscription';

  @override
  String get billTypeAnnual => 'Annual subscription';

  @override
  String get billTypeOther => 'Other';

  @override
  String get freqDaily => 'Daily';

  @override
  String get freqWeekly => 'Weekly';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqQuarterly => 'Every 3 months';

  @override
  String get freqSemiannual => 'Every 6 months';

  @override
  String get freqYearly => 'Yearly';

  @override
  String get freqCustom => 'Custom';

  @override
  String get freqOnce => 'One time';

  @override
  String get freqEveryDays => 'Every how many days?';

  @override
  String get recurringTitle => 'Recurring';

  @override
  String get recurringEmpty => 'No recurring items yet.';

  @override
  String get recurringAdd => 'Add recurring item';

  @override
  String get recurringStart => 'Start date';

  @override
  String get recurringEnd => 'End date (optional)';

  @override
  String get recurringRemind => 'Remind days before';

  @override
  String recurringNext(String date) {
    return 'Next: $date';
  }

  @override
  String get recurringPause => 'Pause';

  @override
  String get recurringResume => 'Resume';

  @override
  String get recurringPaused => 'Paused';

  @override
  String get recurringBillHint =>
      'For bills, use the Bills section so payments are not counted twice.';

  @override
  String recurringCreated(int count) {
    return '$count recurring transactions were added.';
  }

  @override
  String get periodCloseTitle => 'Close financial period';

  @override
  String periodCloseCurrent(String period) {
    return 'Close $period';
  }

  @override
  String get periodCloseHint =>
      'Closing saves a final summary and blocks accidental changes. You can reopen it.';

  @override
  String get periodReopen => 'Reopen';

  @override
  String get periodReopenConfirm =>
      'Reopen this period? Changes will be allowed again.';

  @override
  String get periodClosed => 'Closed';

  @override
  String get periodReopened => 'Reopened';

  @override
  String periodSummary(String income, String expenses, String net) {
    return 'Income $income · Expenses $expenses · Net $net';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'Nothing needs your attention.';

  @override
  String alertBillDue(String name, String date) {
    return '$name is due on $date';
  }

  @override
  String alertBillOverdue(String name, String date) {
    return '$name is overdue since $date';
  }

  @override
  String alertInstallmentDue(String name, String amount, String date) {
    return '$name: installment of $amount due on $date';
  }

  @override
  String alertInstallmentOverdue(String name, String date) {
    return '$name: installment overdue since $date';
  }

  @override
  String alertRecurring(String name, String date) {
    return '$name will be recorded on $date';
  }

  @override
  String alertGoalDone(String name) {
    return 'Goal reached: $name';
  }

  @override
  String get notifChannelName => 'Reminders';

  @override
  String get notifPermissionHint =>
      'Allow notifications to get reminders before bills and installments.';

  @override
  String get settingsNotifications => 'Reminders';

  @override
  String get settingsNotificationsOn => 'Reminder notifications';

  @override
  String get menuGoals => 'Savings goals';

  @override
  String get menuEmergency => 'Emergency fund';

  @override
  String get menuCanBuy => 'Can I buy it?';

  @override
  String get menuBills => 'Bills & subscriptions';

  @override
  String get menuRecurring => 'Recurring';

  @override
  String get menuPeriodClose => 'Close period';

  @override
  String get menuNotifications => 'Notifications';

  @override
  String get commonDate => 'Date';

  @override
  String commonDays(int count) {
    return '$count days';
  }

  @override
  String cardGoalsSummary(int count, int percent) {
    return '$count goals · $percent% overall';
  }

  @override
  String get cardNoBillsDue => 'No bills due in the next 7 days.';

  @override
  String get cardNoDebtsDue => 'No installments due in the next 30 days.';

  @override
  String notifInstallmentDue(String name, String date) {
    return '$name: an installment is due on $date';
  }

  @override
  String get reportsTitle => 'Reports';

  @override
  String get rangeDay => 'Day';

  @override
  String get rangeWeek => 'Week';

  @override
  String get rangeMonth => 'Month';

  @override
  String get rangeYear => 'Year';

  @override
  String get rangeCustom => 'Custom';

  @override
  String get reportIncome => 'Income';

  @override
  String get reportExpenses => 'Expenses';

  @override
  String get reportNet => 'Net';

  @override
  String reportSavingsRate(int percent) {
    return 'Savings rate: $percent%';
  }

  @override
  String reportVsPrevious(String change) {
    return '$change% vs previous period';
  }

  @override
  String get reportNoPrevious => 'No data for the previous period';

  @override
  String get reportChart => 'Income and expenses';

  @override
  String get reportTopCategories => 'Top categories';

  @override
  String get reportTopPayees => 'Top merchants';

  @override
  String get reportIncomeSources => 'Income sources';

  @override
  String get reportBalanceTrend => 'Balance trend';

  @override
  String get reportBalanceHint => 'Accounts in your base currency only.';

  @override
  String get reportCommitments => 'Commitments and debts';

  @override
  String reportOwe(String amount) {
    return 'I owe: $amount';
  }

  @override
  String reportOwed(String amount) {
    return 'Owed to me: $amount';
  }

  @override
  String reportUpcoming(String amount) {
    return 'Due in 30 days: $amount';
  }

  @override
  String get reportEmpty => 'No transactions in this period.';

  @override
  String get reportFilters => 'Report builder';

  @override
  String get reportAccounts => 'Accounts';

  @override
  String get reportCategories => 'Categories';

  @override
  String get reportKinds => 'Transaction types';

  @override
  String get reportAll => 'All';

  @override
  String get reportApply => 'Apply';

  @override
  String get reportClear => 'Clear filters';

  @override
  String get reportSaveTemplate => 'Save as template';

  @override
  String get reportTemplateName => 'Template name';

  @override
  String get reportTemplates => 'Saved templates';

  @override
  String get reportFiltered => 'Filters on';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel (XLSX)';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportHint =>
      'The file is created on your device and shared only where you choose.';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColType => 'Type';

  @override
  String get exportColCategory => 'Category';

  @override
  String get exportColDescription => 'Description';

  @override
  String exportColAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get exportFailed => 'Could not create the file.';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search everything';

  @override
  String get searchRecent => 'Recent searches';

  @override
  String get searchClearHistory => 'Clear history';

  @override
  String get searchNoResults => 'No results.';

  @override
  String get searchTransactions => 'Transactions';

  @override
  String get searchAccounts => 'Accounts';

  @override
  String get searchPeople => 'People';

  @override
  String get searchDebts => 'Debts';

  @override
  String get searchBills => 'Bills';

  @override
  String get searchCategories => 'Categories';

  @override
  String get searchGoals => 'Goals';

  @override
  String get searchMinAmount => 'Min amount';

  @override
  String get searchMaxAmount => 'Max amount';

  @override
  String get importTitle => 'Import transactions';

  @override
  String get importPick => 'Choose a file (XLSX or CSV)';

  @override
  String get importXlsHint =>
      'Old .xls files: open them and save as .xlsx or .csv first.';

  @override
  String get importBadFile => 'This file could not be read.';

  @override
  String get importStepColumns => 'Match the columns';

  @override
  String get importColDate => 'Date column';

  @override
  String get importColDescription => 'Description column';

  @override
  String get importColAmount => 'Amount column (signed)';

  @override
  String get importColDebit => 'Money out column';

  @override
  String get importColCredit => 'Money in column';

  @override
  String get importColNone => 'None';

  @override
  String get importDayFirst => 'Dates are day/month';

  @override
  String get importAccount => 'Import into account';

  @override
  String get importPreview => 'Preview';

  @override
  String importRows(int count) {
    return '$count rows ready';
  }

  @override
  String importErrors(int count) {
    return '$count rows could not be read';
  }

  @override
  String get importDuplicate => 'Already recorded';

  @override
  String get importSkipDuplicates => 'Skip rows already recorded';

  @override
  String importConfirm(int count) {
    return 'Import $count transactions';
  }

  @override
  String importDone(int count) {
    return '$count transactions were imported.';
  }

  @override
  String get importNeedColumns => 'Choose the date and amount columns.';

  @override
  String get reconcileTitle => 'Reconcile with statement';

  @override
  String get reconcileBalance => 'Closing balance on the statement';

  @override
  String get reconcileRun => 'Compare';

  @override
  String reconcileMatched(int count) {
    return '$count matched';
  }

  @override
  String get reconcileMissing => 'In the statement, not in MIZAN';

  @override
  String get reconcileExtra => 'In MIZAN, not in the statement';

  @override
  String get reconcileDuplicates => 'Possible duplicates';

  @override
  String reconcileDifference(String amount) {
    return 'Difference: $amount';
  }

  @override
  String get reconcileBalanced => 'Balances match.';

  @override
  String get reconcileAddMissing => 'Add the missing ones';

  @override
  String reconcileAdjust(String amount) {
    return 'Record an adjustment of $amount';
  }

  @override
  String get reconcileAdjustNote => 'Reconciliation adjustment';

  @override
  String get reconcileHistory => 'Reconciliation log';

  @override
  String get reconcileSaved => 'Reconciliation saved.';

  @override
  String get smartTitle => 'Quick entry';

  @override
  String get smartHint => 'e.g. lunch 120 yesterday from cash';

  @override
  String get smartContinue => 'Review and save';

  @override
  String get smartNothing => 'No amount found. Add a number.';

  @override
  String get smartVoice => 'Speak';

  @override
  String get smartListening => 'Listening…';

  @override
  String get smartVoiceUnavailable =>
      'Voice input is not available on this device.';

  @override
  String get smartVoiceHint =>
      'Speech is recognized on your device when it supports it.';

  @override
  String get smartSms => 'Paste a bank message';

  @override
  String get smartSmsHint =>
      'Copy the bank SMS, then paste it here. MIZAN never reads your messages.';

  @override
  String get smartPaste => 'Paste';

  @override
  String get smartSmsSensitive =>
      'This looks like a code or password. It was ignored.';

  @override
  String get smartSmsUnknown => 'No transaction found in this message.';

  @override
  String get smartScan => 'Scan a receipt';

  @override
  String get smartScanHint =>
      'Read on your device. The photo is not saved or uploaded. Arabic text may not be recognized; amounts and dates usually are.';

  @override
  String get smartScanCamera => 'Camera';

  @override
  String get smartScanGallery => 'Gallery';

  @override
  String get smartScanFailed => 'Could not read the receipt on this device.';

  @override
  String smartScanResult(String amount) {
    return 'Found: $amount';
  }

  @override
  String get actionSmart => 'Quick entry';

  @override
  String get moreImport => 'Import';

  @override
  String get moreReconcile => 'Reconcile';

  @override
  String get moreSearch => 'Search';

  @override
  String get advisorTitle => 'Financial advisor';

  @override
  String get advisorLocalNote =>
      'Everything on this page is calculated on your device from your own records.';

  @override
  String advisorNeedData(int months) {
    return 'Add at least $months full months of transactions to see forecasts and the health score.';
  }

  @override
  String get healthTitle => 'Financial health score';

  @override
  String healthOutOf(int score) {
    return '$score / 100';
  }

  @override
  String healthFactorSavings(int value) {
    return 'Savings rate: $value%';
  }

  @override
  String healthFactorEmergency(String value) {
    return 'Emergency cover: $value months';
  }

  @override
  String healthFactorDebt(int value) {
    return 'Debt payments: $value% of income';
  }

  @override
  String healthFactorBudget(int value) {
    return 'Months within budget: $value%';
  }

  @override
  String healthPoints(int points, int max) {
    return '$points of $max points';
  }

  @override
  String get healthFormula => 'How it is calculated';

  @override
  String get healthFormulaText =>
      'Savings rate (35 points): full at 20% or more. Emergency cover (30): liquid balances divided by an average essential month, full at 6 months. Debt payments (20): full at 10% of income or less, zero at 50%. Budget (15): share of months within the monthly budget, counted only when a budget exists. Based on the last full months.';

  @override
  String get healthTipSavings =>
      'To improve: set a monthly budget and move a fixed amount to a goal on payday.';

  @override
  String get healthTipEmergency =>
      'To improve: build the emergency fund toward 3–6 months of essential spending.';

  @override
  String get healthTipDebt =>
      'To improve: pay down the most expensive debt first and avoid new installments.';

  @override
  String get healthTipBudget =>
      'To improve: review the categories that went over budget last month.';

  @override
  String healthVsLast(int score) {
    return 'Last month: $score';
  }

  @override
  String get forecastMonthEnd => 'Expected spending by period end';

  @override
  String forecastSoFar(String amount) {
    return 'Spent so far: $amount';
  }

  @override
  String get forecastBasisHistory =>
      'Estimate: spending so far plus your typical daily spending of past months for the remaining days.';

  @override
  String get forecastBasisPace =>
      'Estimate based on this period\'s pace only, so it is less reliable.';

  @override
  String get forecastScenarios => 'Balance outlook (estimates, not guaranteed)';

  @override
  String forecastMonths(int months) {
    return '$months months';
  }

  @override
  String get forecastOptimistic => 'Optimistic';

  @override
  String get forecastMiddle => 'Middle';

  @override
  String get forecastConservative => 'Conservative';

  @override
  String forecastAssumptions(int count) {
    return 'Assumptions: base-currency accounts only; each future month saves like your past $count months (middle = median, optimistic and conservative = better and worse quarters). No interest, inflation, or new debts. Uncertainty grows with time.';
  }

  @override
  String forecastMonthly(String amount) {
    return 'Monthly net: $amount';
  }

  @override
  String get depletionTitle => 'Accounts running low';

  @override
  String depletionDays(int days) {
    return 'About $days days at the last 90 days\' pace';
  }

  @override
  String get depletionNone => 'No account is shrinking at its recent pace.';

  @override
  String get reviewTitle => 'Smart review';

  @override
  String get reviewDuplicate => 'Possibly recorded twice';

  @override
  String get reviewUnusual => 'Unusually large for its category';

  @override
  String reviewUncategorized(int count) {
    return '$count transactions without a category';
  }

  @override
  String get reviewNothing => 'Nothing to review.';

  @override
  String get reviewHint =>
      'Suggestions only. Nothing changes unless you edit it.';

  @override
  String get spikesTitle => 'Higher spending than usual';

  @override
  String spikesLine(String category, String now, String avg) {
    return '$category: $now (usual $avg)';
  }

  @override
  String get aiTitle => 'Ask the AI assistant';

  @override
  String get aiOff =>
      'Off. Turn it on to ask questions. Nothing is sent until you approve each question.';

  @override
  String get aiEnable => 'Use the AI assistant';

  @override
  String get aiPrivacy =>
      'When you ask, your question and the summary numbers shown in the preview are sent to MIZAN\'s server and then to Google Gemini (free tier). Google may use this text to improve its products, including training its models, and people at Google may review it. Account names, card numbers, receipts and messages are never sent. Don\'t type personal details in your question.';

  @override
  String get aiQuestionHint => 'e.g. Why did my spending rise this month?';

  @override
  String get aiPreview => 'Preview what will be sent';

  @override
  String get aiSend => 'Send';

  @override
  String get aiAnswerNote =>
      'AI answer. It explains your numbers; it does not change anything. Check important decisions yourself.';

  @override
  String aiLeft(int count) {
    return '$count questions left today';
  }

  @override
  String get aiNotConfigured =>
      'The AI assistant is not set up on the server yet.';

  @override
  String get aiOffline => 'No connection. Try again later.';

  @override
  String get aiDailyLimit => 'Today\'s limit of 20 questions is used up.';

  @override
  String get aiBusy => 'The assistant is busy. Try again in a minute.';

  @override
  String get aiRefused => 'The assistant could not answer this question.';

  @override
  String get aiFailed => 'Something went wrong. Try again.';

  @override
  String get zakatTitle => 'Zakat';

  @override
  String get zakatPending =>
      'Calculated using the published fatwas of Egypt\'s Dar al-Ifta. This is an estimate to help you, not a fatwa: for your own case, ask Dar al-Ifta (phone 107 in Egypt, or its website).';

  @override
  String get zakatAssetsTitle => 'Your recorded money (information only)';

  @override
  String get zakatAssetsHint =>
      'This is a total of your account balances, not a zakat amount. Ask a qualified scholar about what is due.';

  @override
  String get zakatRecordPaid => 'Record zakat paid';

  @override
  String get zakatPaidHistory => 'Zakat paid';

  @override
  String get zakatNone => 'No zakat payments recorded.';

  @override
  String get voiceCloudTitle => 'Use online speech recognition?';

  @override
  String get voiceCloudBody =>
      'On-device recognition is not available here. Your phone\'s speech service (Google or Apple) may send your voice to its servers to turn it into text. MIZAN does not receive or keep the audio.';

  @override
  String get voiceCloudAllow => 'Allow';

  @override
  String get lockAfter => 'Lock again after';

  @override
  String get lockImmediately => 'Immediately';

  @override
  String lockSeconds(int seconds) {
    return '$seconds seconds';
  }

  @override
  String lockMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get secureScreenTitle => 'Block screenshots';

  @override
  String get secureScreenHint =>
      'Android blocks screenshots and hides MIZAN in recent apps. iPhone cannot block screenshots; MIZAN covers its screen in the app switcher instead.';

  @override
  String get lockSetupHint =>
      'Set a PIN from the setup screens to turn on the app lock.';

  @override
  String get settingsDataTitle => 'Backup and devices';

  @override
  String get backupTitle => 'Encrypted backup';

  @override
  String get backupIntro =>
      'A backup file holds all your records, encrypted with a password you choose. Keep the file anywhere (Drive, email, computer): without the password nobody can read it.';

  @override
  String get backupPasswordWarning =>
      'MIZAN cannot recover a forgotten backup password. The recovery key does not open backups.';

  @override
  String get backupCreate => 'Create backup file';

  @override
  String get backupRestore => 'Restore from a file';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get backupPasswordAgain => 'Repeat the password';

  @override
  String backupPasswordShort(int min) {
    return 'Use at least $min characters.';
  }

  @override
  String get backupPasswordMismatch => 'The passwords do not match.';

  @override
  String get backupWorking => 'Encrypting…';

  @override
  String get backupReady => 'Backup created. Choose where to save it.';

  @override
  String get backupShareText => 'MIZAN encrypted backup';

  @override
  String get backupRestoreWarning =>
      'Restoring replaces all records on this device with the ones in the file. This cannot be undone.';

  @override
  String get backupRestoreConfirm => 'Replace my data';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupWrongPassword => 'Wrong password, or the file was changed.';

  @override
  String get backupBadFile => 'This is not a MIZAN backup file.';

  @override
  String get backupNewer =>
      'This backup was made by a newer version of MIZAN. Update the app first.';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupNever => 'No backup yet.';

  @override
  String get backupRemind =>
      'Make a backup file at least once a week and keep it off this phone. The daily automatic backup below stays on this phone only.';

  @override
  String get syncTitle => 'Sync and devices';

  @override
  String get syncIntro =>
      'Sync keeps your records the same on your phone and tablet. Everything is encrypted on the device before upload: the server stores only data it cannot read.';

  @override
  String get syncOff => 'Sync is off on this device.';

  @override
  String get syncOn => 'Sync is on.';

  @override
  String get syncStart => 'Turn on sync on this device';

  @override
  String get syncJoin => 'Join from another device';

  @override
  String get syncRecover => 'Use a recovery key';

  @override
  String get syncNow => 'Sync now';

  @override
  String syncLast(String date) {
    return 'Last sync: $date';
  }

  @override
  String syncDone(int sent, int received) {
    return 'Synced: $sent sent, $received received.';
  }

  @override
  String syncSkipped(int count) {
    return '$count changes could not be read and were skipped.';
  }

  @override
  String get syncRecoveryTitle => 'Your recovery key';

  @override
  String get syncRecoveryBody =>
      'Write this key down and keep it somewhere safe. It is shown only once. If you lose all your devices and this key, your cloud data cannot be recovered: there is no back door.';

  @override
  String get syncRecoverySaved => 'I wrote it down';

  @override
  String get syncRecoveryCopy => 'Copy';

  @override
  String get syncAddDevice => 'Add a device';

  @override
  String get syncAddScan =>
      'On the new device open Devices, choose \"Join from another device\", and scan this code. It works for 5 minutes.';

  @override
  String get syncWaiting => 'Waiting for the other device…';

  @override
  String syncCheckCode(String code) {
    return 'Check code: $code';
  }

  @override
  String get syncCheckHint =>
      'Make sure the same code shows on both devices. If they differ, cancel.';

  @override
  String get syncApprove => 'Codes match, add the device';

  @override
  String get syncScan => 'Scan code';

  @override
  String get syncPasteCode => 'Or paste the code';

  @override
  String get syncJoinWaiting =>
      'Confirm on your other device that it shows this code.';

  @override
  String get syncJoined => 'This device is now part of your vault.';

  @override
  String get syncRecoveryHint =>
      'Enter the recovery key exactly as you wrote it.';

  @override
  String get syncDevices => 'Devices';

  @override
  String get syncThisDevice => 'This device';

  @override
  String syncDeviceAdded(String date) {
    return 'Added $date';
  }

  @override
  String get syncRemove => 'Remove';

  @override
  String get syncRemoveConfirm =>
      'Remove this device? It will stop receiving changes and the vault moves to a new key. Data it already downloaded cannot be erased remotely.';

  @override
  String get syncConflicts => 'Needs your choice';

  @override
  String get syncConflictBody =>
      'This transaction was changed on two devices before they synced.';

  @override
  String syncConflictTheirs(String text) {
    return 'Other device: $text';
  }

  @override
  String get syncKeepMine => 'Keep this device';

  @override
  String get syncTakeTheirs => 'Use the other device';

  @override
  String get syncDelete => 'Delete my cloud data';

  @override
  String get syncDeleteConfirm =>
      'Delete your encrypted data from the server and stop sync on all devices? Records on this device stay.';

  @override
  String get syncDeleted => 'Cloud data deleted.';

  @override
  String get syncErrNotConfigured => 'Sync is not available in this build.';

  @override
  String get syncErrOffline =>
      'No connection. Your data is safe on this device; try again later.';

  @override
  String get syncErrUnauthorized =>
      'This device is no longer part of the vault.';

  @override
  String get syncErrCode => 'The code or key is not valid, or it expired.';

  @override
  String get syncErrConflict => 'This device already belongs to a vault.';

  @override
  String get syncErrFailed => 'Something went wrong. Try again.';

  @override
  String get cameraUnavailable =>
      'The camera is not available. Paste the code instead.';

  @override
  String get helpTitle => 'Help center';

  @override
  String get helpQ1 => 'Where is my data stored?';

  @override
  String get helpA1 =>
      'On this device, in an encrypted database. Nothing leaves it unless you turn on sync, export a file or ask the AI assistant, and each of these tells you first.';

  @override
  String get helpQ2 => 'How are balances calculated?';

  @override
  String get helpA2 =>
      'Opening balance plus every transaction that touches the account. Deleted transactions stop counting; restoring them brings them back.';

  @override
  String get helpQ3 => 'I forgot my PIN';

  @override
  String get helpA3 =>
      'For your security MIZAN cannot reset the PIN. Reinstall the app and restore your latest backup file, or join your vault again with the recovery key.';

  @override
  String get helpQ4 =>
      'What is the difference between the backup password and the recovery key?';

  @override
  String get helpA4 =>
      'The backup password opens backup files only. The recovery key brings back access to sync on a new device. Keep both; one cannot replace the other.';

  @override
  String get helpQ5 => 'Why can\'t MIZAN read my bank SMS?';

  @override
  String get helpA5 =>
      'Phones do not let apps read messages freely. Copy the message and use Quick entry → Paste bank SMS; MIZAN fills the form and you confirm.';

  @override
  String get helpQ6 => 'Does the AI assistant see my transactions?';

  @override
  String get helpA6 =>
      'No. It only receives totals you preview and approve, never transaction details or account numbers. It cannot change your data.';

  @override
  String helpVersion(String version) {
    return 'Version $version';
  }

  @override
  String get zakatCalcTitle => 'Zakat calculator';

  @override
  String get zakatGoldPrice => 'Price of 1 gram of 21-karat gold today';

  @override
  String get zakatGoldPriceHint =>
      'MIZAN does not fetch prices. Enter today\'s price from a source you trust.';

  @override
  String get zakatCash => 'Cash, bank and wallets';

  @override
  String get zakatCashHint =>
      'Filled from your accounts. Includes what you saved from your salary; the salary itself has no zakat.';

  @override
  String get zakatCertificates =>
      'Bank certificates and deposits (principal + profits)';

  @override
  String get zakatSavingsGold => 'Gold kept for saving or trade (value)';

  @override
  String get zakatSavingsGoldHint =>
      'Gold worn as jewelry has no zakat according to Dar al-Ifta.';

  @override
  String get zakatShares => 'Shares held for trading (market value)';

  @override
  String get zakatSharesHint =>
      'For long-term shares in industrial or service companies, zakat is on their profits only, and those are already in your accounts.';

  @override
  String get zakatDebts => 'Debts you owe to people';

  @override
  String get zakatDebtsHint =>
      'Filled from your open debts. Debts are deducted before comparing with the nisab.';

  @override
  String get zakatYear =>
      'A full hijri year has passed with my money at or above the nisab';

  @override
  String get zakatNisab => 'Nisab (85 g of 21-karat gold)';

  @override
  String get zakatTotal => 'Total zakatable money';

  @override
  String get zakatBase => 'After deducting debts';

  @override
  String get zakatDue => 'Zakat due (2.5%)';

  @override
  String get zakatBelowNisab =>
      'Your money after debts is below the nisab, so no zakat is due.';

  @override
  String get zakatYearNotComplete =>
      'You are above the nisab. Zakat becomes due when a full hijri year has passed.';

  @override
  String get zakatEnterPrice => 'Enter the gold price to calculate.';

  @override
  String get zakatOtherCurrencies =>
      'Accounts in other currencies are not included. Convert them and add them yourself.';

  @override
  String get zakatAskCases =>
      'Ask Dar al-Ifta about: money owed to you, a deposit you live off (some scholars allow 10% of the profits instead), business or property, and agriculture.';

  @override
  String get zakatSources => 'Sources (Dar al-Ifta fatwas)';

  @override
  String get zakatSrcNisab => 'Nisab: 85 g of 21-karat gold';

  @override
  String get zakatSrcRate => 'Rate 2.5%, year, certificates';

  @override
  String get zakatSrcDebts => 'Deducting debts';

  @override
  String get zakatSrcJewelry => 'Gold jewelry';

  @override
  String get zakatSrcSalary => 'Monthly salary';

  @override
  String get zakatSrcDeposits => 'Bank deposits';

  @override
  String get zakatSrcShares => 'Shares';

  @override
  String get zakatPayDue => 'Record this zakat as paid';

  @override
  String get fileWrongType =>
      'This file type isn\'t supported. Pick the right file and try again.';

  @override
  String fileTooBig(int mb) {
    return 'This file is empty or larger than $mb MB.';
  }

  @override
  String get autoBackupTitle => 'Daily automatic backup';

  @override
  String get autoBackupSwitch => 'Back up automatically every day';

  @override
  String get autoBackupIntro =>
      'Once a day, while the app is open, MIZAN saves an encrypted copy on this phone and keeps the last 7. They protect you from mistakes on this phone, but they can\'t be opened on another phone: for a new phone, use a backup file or sync.';

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String get autoBackupDone => 'Backup saved on this phone.';

  @override
  String get autoBackupRestore => 'Restore';
}
