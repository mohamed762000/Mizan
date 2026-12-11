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
}
