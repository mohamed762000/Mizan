import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'MIZAN'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your money, in balance'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @navBudgets.
  ///
  /// In en, this message translates to:
  /// **'Budgets'**
  String get navBudgets;

  /// No description provided for @navDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get navDebts;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get quickAdd;

  /// No description provided for @actionExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get actionExpense;

  /// No description provided for @actionIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get actionIncome;

  /// No description provided for @actionTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get actionTransfer;

  /// No description provided for @actionPayInstallment.
  ///
  /// In en, this message translates to:
  /// **'Pay installment'**
  String get actionPayInstallment;

  /// No description provided for @actionCollectDebt.
  ///
  /// In en, this message translates to:
  /// **'Collect debt'**
  String get actionCollectDebt;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get commonInvalidAmount;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get commonError;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This part of MIZAN is being built and will arrive in an upcoming update.'**
  String get comingSoonBody;

  /// No description provided for @introTitle1.
  ///
  /// In en, this message translates to:
  /// **'All your money in one place'**
  String get introTitle1;

  /// No description provided for @introBody1.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank accounts and wallets, with an accurate total.'**
  String get introBody1;

  /// No description provided for @introTitle2.
  ///
  /// In en, this message translates to:
  /// **'Plan with confidence'**
  String get introTitle2;

  /// No description provided for @introBody2.
  ///
  /// In en, this message translates to:
  /// **'Budgets, debts, bills and savings goals, with timely reminders.'**
  String get introBody2;

  /// No description provided for @introTitle3.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get introTitle3;

  /// No description provided for @introBody3.
  ///
  /// In en, this message translates to:
  /// **'Your data stays encrypted on your device. Nothing is sent without your consent.'**
  String get introBody3;

  /// No description provided for @introStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introStart;

  /// No description provided for @setupLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get setupLanguageTitle;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @setupCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get setupCurrencyTitle;

  /// No description provided for @setupCurrencyBody.
  ///
  /// In en, this message translates to:
  /// **'Totals and reports are shown in this currency.'**
  String get setupCurrencyBody;

  /// No description provided for @setupAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your first account'**
  String get setupAccountTitle;

  /// No description provided for @setupAccountBody.
  ///
  /// In en, this message translates to:
  /// **'You can add more accounts later.'**
  String get setupAccountBody;

  /// No description provided for @accountName.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountName;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. My wallet'**
  String get accountNameHint;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @accountCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountCurrency;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get openingBalance;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get accountTypeBank;

  /// No description provided for @accountTypeVodafoneCash.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash'**
  String get accountTypeVodafoneCash;

  /// No description provided for @accountTypeInstapay.
  ///
  /// In en, this message translates to:
  /// **'InstaPay'**
  String get accountTypeInstapay;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Bank card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @setupAppearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get setupAppearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @setupLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect MIZAN'**
  String get setupLockTitle;

  /// No description provided for @setupLockBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN to open the app. It is stored only as a secure hash.'**
  String get setupLockBody;

  /// No description provided for @pinLength4.
  ///
  /// In en, this message translates to:
  /// **'4 digits'**
  String get pinLength4;

  /// No description provided for @pinLength6.
  ///
  /// In en, this message translates to:
  /// **'6 digits'**
  String get pinLength6;

  /// No description provided for @pinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinEnter;

  /// No description provided for @pinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get pinConfirm;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get pinMismatch;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String pinLockedOut(int seconds);

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Unlock with fingerprint or Face ID'**
  String get useBiometrics;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock MIZAN'**
  String get biometricReason;

  /// No description provided for @setupLockSkip.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get setupLockSkip;

  /// No description provided for @setupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get setupFinish;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'MIZAN is locked'**
  String get unlockTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get dashboardTitle;

  /// No description provided for @dashboardCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get dashboardCustomize;

  /// No description provided for @dashboardRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore default layout'**
  String get dashboardRestoreDefaults;

  /// No description provided for @dashboardHideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get dashboardHideBalances;

  /// No description provided for @dashboardShowBalances.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get dashboardShowBalances;

  /// No description provided for @dashboardEditHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Use the switch to show or hide a card.'**
  String get dashboardEditHint;

  /// No description provided for @cardTotalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get cardTotalBalance;

  /// No description provided for @cardMonthlyIncome.
  ///
  /// In en, this message translates to:
  /// **'Income this month'**
  String get cardMonthlyIncome;

  /// No description provided for @cardMonthlyExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses this month'**
  String get cardMonthlyExpenses;

  /// No description provided for @cardBudgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Budget remaining'**
  String get cardBudgetRemaining;

  /// No description provided for @cardUpcomingDebts.
  ///
  /// In en, this message translates to:
  /// **'Upcoming debts & installments'**
  String get cardUpcomingDebts;

  /// No description provided for @cardDueBills.
  ///
  /// In en, this message translates to:
  /// **'Bills due'**
  String get cardDueBills;

  /// No description provided for @cardSavingsGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get cardSavingsGoals;

  /// No description provided for @cardEmergencyFund.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get cardEmergencyFund;

  /// No description provided for @cardCharts.
  ///
  /// In en, this message translates to:
  /// **'Charts'**
  String get cardCharts;

  /// No description provided for @cardHealthScore.
  ///
  /// In en, this message translates to:
  /// **'Financial health'**
  String get cardHealthScore;

  /// No description provided for @cardAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get cardAlerts;

  /// No description provided for @cardAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No accounts} =1{1 account} other{{count} accounts}}'**
  String cardAccountsCount(int count);

  /// No description provided for @cardEmptyTransactions.
  ///
  /// In en, this message translates to:
  /// **'Appears once you record transactions.'**
  String get cardEmptyTransactions;

  /// No description provided for @cardEmptyBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a budget to track what\'s left.'**
  String get cardEmptyBudget;

  /// No description provided for @cardEmptyDebts.
  ///
  /// In en, this message translates to:
  /// **'No upcoming debts or installments.'**
  String get cardEmptyDebts;

  /// No description provided for @cardEmptyBills.
  ///
  /// In en, this message translates to:
  /// **'No bills due.'**
  String get cardEmptyBills;

  /// No description provided for @cardEmptyGoals.
  ///
  /// In en, this message translates to:
  /// **'No savings goals yet.'**
  String get cardEmptyGoals;

  /// No description provided for @cardEmptyEmergency.
  ///
  /// In en, this message translates to:
  /// **'No emergency fund target yet.'**
  String get cardEmptyEmergency;

  /// No description provided for @cardEmptyHealth.
  ///
  /// In en, this message translates to:
  /// **'Not enough data for a reliable score yet.'**
  String get cardEmptyHealth;

  /// No description provided for @cardEmptyAlerts.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get cardEmptyAlerts;

  /// No description provided for @moreAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts & wallets'**
  String get moreAccounts;

  /// No description provided for @moreZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get moreZakat;

  /// No description provided for @moreReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get moreReports;

  /// No description provided for @moreAiAdvisor.
  ///
  /// In en, this message translates to:
  /// **'AI advisor'**
  String get moreAiAdvisor;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// No description provided for @moreHelp.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get moreHelp;

  /// No description provided for @moreBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get moreBackup;

  /// No description provided for @moreDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get moreDevices;

  /// No description provided for @moreAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get moreAbout;

  /// No description provided for @accountsArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accountsArchived;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get settingsBaseCurrency;

  /// No description provided for @settingsBaseCurrencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Changing the base currency arrives with multi-currency support.'**
  String get settingsBaseCurrencyLocked;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsSecurity;

  /// No description provided for @settingsLockOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsLockOn;

  /// No description provided for @settingsLockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsLockOff;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'No ads. No tracking. Your financial data is never sold.'**
  String get aboutPrivacy;

  /// No description provided for @balanceHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get balanceHidden;

  /// No description provided for @txTitle.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get txTitle;

  /// No description provided for @txSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search description or note'**
  String get txSearchHint;

  /// No description provided for @txEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Tap + to add one.'**
  String get txEmpty;

  /// No description provided for @txNoResults.
  ///
  /// In en, this message translates to:
  /// **'No transactions match these filters.'**
  String get txNoResults;

  /// No description provided for @txAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get txAll;

  /// No description provided for @txKindExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get txKindExpense;

  /// No description provided for @txKindIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get txKindIncome;

  /// No description provided for @txKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get txKindTransfer;

  /// No description provided for @txKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get txKindRefund;

  /// No description provided for @txKindAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Balance adjustment'**
  String get txKindAdjustment;

  /// No description provided for @txTip.
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get txTip;

  /// No description provided for @txNewExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get txNewExpense;

  /// No description provided for @txNewIncome.
  ///
  /// In en, this message translates to:
  /// **'New income'**
  String get txNewIncome;

  /// No description provided for @txNewTransfer.
  ///
  /// In en, this message translates to:
  /// **'New transfer'**
  String get txNewTransfer;

  /// No description provided for @txEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get txEdit;

  /// No description provided for @txDetails.
  ///
  /// In en, this message translates to:
  /// **'Transaction details'**
  String get txDetails;

  /// No description provided for @txAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get txAmount;

  /// No description provided for @txCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get txCurrency;

  /// No description provided for @txAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get txAccount;

  /// No description provided for @txFromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get txFromAccount;

  /// No description provided for @txToAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get txToAccount;

  /// No description provided for @txCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get txCategory;

  /// No description provided for @txSplitCategories.
  ///
  /// In en, this message translates to:
  /// **'Split across categories'**
  String get txSplitCategories;

  /// No description provided for @txSplitAccounts.
  ///
  /// In en, this message translates to:
  /// **'Pay from several accounts'**
  String get txSplitAccounts;

  /// No description provided for @txAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get txAddLine;

  /// No description provided for @txRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining to assign: {amount}'**
  String txRemaining(String amount);

  /// No description provided for @txDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get txDate;

  /// No description provided for @txTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get txTime;

  /// No description provided for @txDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get txDescription;

  /// No description provided for @txNote.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get txNote;

  /// No description provided for @txNecessity.
  ///
  /// In en, this message translates to:
  /// **'How necessary?'**
  String get txNecessity;

  /// No description provided for @necessityEssential.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get necessityEssential;

  /// No description provided for @necessityImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get necessityImportant;

  /// No description provided for @necessityLuxury.
  ///
  /// In en, this message translates to:
  /// **'Luxury'**
  String get necessityLuxury;

  /// No description provided for @txTipAmount.
  ///
  /// In en, this message translates to:
  /// **'Tip (optional)'**
  String get txTipAmount;

  /// No description provided for @txRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange rate: 1 {from} = ? {to}'**
  String txRate(String from, String to);

  /// No description provided for @txRateHint.
  ///
  /// In en, this message translates to:
  /// **'Saved with this transaction and never changed later.'**
  String get txRateHint;

  /// No description provided for @txAccountAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount charged to the account ({currency})'**
  String txAccountAmount(String currency);

  /// No description provided for @txReceivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount received ({currency})'**
  String txReceivedAmount(String currency);

  /// No description provided for @txSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get txSaved;

  /// No description provided for @txDelete.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get txDelete;

  /// No description provided for @txDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Move this transaction to the trash? You can restore it within 30 days.'**
  String get txDeleteConfirm;

  /// No description provided for @txDeleted.
  ///
  /// In en, this message translates to:
  /// **'Moved to trash'**
  String get txDeleted;

  /// No description provided for @txUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get txUndo;

  /// No description provided for @txRefund.
  ///
  /// In en, this message translates to:
  /// **'Record a refund'**
  String get txRefund;

  /// No description provided for @txRefundable.
  ///
  /// In en, this message translates to:
  /// **'Refundable: {amount}'**
  String txRefundable(String amount);

  /// No description provided for @txRefunds.
  ///
  /// In en, this message translates to:
  /// **'Refunds and tips'**
  String get txRefunds;

  /// No description provided for @txRateInfo.
  ///
  /// In en, this message translates to:
  /// **'Rate {rate} ({source}, {date})'**
  String txRateInfo(String rate, String source, String date);

  /// No description provided for @txInBase.
  ///
  /// In en, this message translates to:
  /// **'In base currency: {amount}'**
  String txInBase(String amount);

  /// No description provided for @txNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'Add an account first.'**
  String get txNoAccounts;

  /// No description provided for @txLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Created by a bill or debt. Undo it from there.'**
  String get txLinkedHint;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAll;

  /// No description provided for @errNonPositiveAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than zero.'**
  String get errNonPositiveAmount;

  /// No description provided for @errZeroAdjustment.
  ///
  /// In en, this message translates to:
  /// **'The adjustment cannot be zero.'**
  String get errZeroAdjustment;

  /// No description provided for @errNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose an account.'**
  String get errNoAccount;

  /// No description provided for @errAllocationMismatch.
  ///
  /// In en, this message translates to:
  /// **'Account amounts must add up to the total.'**
  String get errAllocationMismatch;

  /// No description provided for @errSplitMismatch.
  ///
  /// In en, this message translates to:
  /// **'Category amounts must add up to the total.'**
  String get errSplitMismatch;

  /// No description provided for @errSplitRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get errSplitRequired;

  /// No description provided for @errSameAccountTransfer.
  ///
  /// In en, this message translates to:
  /// **'Choose two different accounts.'**
  String get errSameAccountTransfer;

  /// No description provided for @errMissingRate.
  ///
  /// In en, this message translates to:
  /// **'Enter the exchange rate and the account amount.'**
  String get errMissingRate;

  /// No description provided for @errRefundExceeds.
  ///
  /// In en, this message translates to:
  /// **'Refunds cannot exceed the original expense.'**
  String get errRefundExceeds;

  /// No description provided for @errNegativePart.
  ///
  /// In en, this message translates to:
  /// **'Each part must be greater than zero.'**
  String get errNegativePart;

  /// No description provided for @errAccountArchived.
  ///
  /// In en, this message translates to:
  /// **'This account is archived.'**
  String get errAccountArchived;

  /// No description provided for @errPeriodClosed.
  ///
  /// In en, this message translates to:
  /// **'This date is in a closed period. Reopen it first.'**
  String get errPeriodClosed;

  /// No description provided for @errParentMissing.
  ///
  /// In en, this message translates to:
  /// **'The original expense is missing or in the trash.'**
  String get errParentMissing;

  /// No description provided for @errCategoryInUse.
  ///
  /// In en, this message translates to:
  /// **'This category is used. Archive it instead.'**
  String get errCategoryInUse;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categoryAdd;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @categoryParent.
  ///
  /// In en, this message translates to:
  /// **'Parent category (optional)'**
  String get categoryParent;

  /// No description provided for @categoryNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get categoryNone;

  /// No description provided for @categoryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get categoryRename;

  /// No description provided for @categoryArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get categoryArchive;

  /// No description provided for @categoryUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get categoryUnarchive;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get commonArchived;

  /// No description provided for @commonShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get commonShowArchived;

  /// No description provided for @accountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get accountAdd;

  /// No description provided for @accountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEdit;

  /// No description provided for @accountBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get accountBalance;

  /// No description provided for @accountArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive account'**
  String get accountArchive;

  /// No description provided for @accountUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive account'**
  String get accountUnarchive;

  /// No description provided for @accountArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Archived accounts keep their history and balance.'**
  String get accountArchiveHint;

  /// No description provided for @accountAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust balance'**
  String get accountAdjust;

  /// No description provided for @accountAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the real balance. The difference is saved as a logged adjustment.'**
  String get accountAdjustHint;

  /// No description provided for @accountActualBalance.
  ///
  /// In en, this message translates to:
  /// **'Actual balance'**
  String get accountActualBalance;

  /// No description provided for @accountTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get accountTransactions;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'The trash is empty.'**
  String get trashEmpty;

  /// No description provided for @trashHint.
  ///
  /// In en, this message translates to:
  /// **'Items are deleted for good after 30 days.'**
  String get trashHint;

  /// No description provided for @trashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// No description provided for @trashPurge.
  ///
  /// In en, this message translates to:
  /// **'Delete for good'**
  String get trashPurge;

  /// No description provided for @trashPurgeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete for good? This cannot be undone.'**
  String get trashPurgeConfirm;

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String trashDaysLeft(int days);

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityTitle;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get activityEmpty;

  /// No description provided for @activityBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get activityBefore;

  /// No description provided for @activityAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get activityAfter;

  /// No description provided for @ratesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get ratesTitle;

  /// No description provided for @ratesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rates yet. Add one manually.'**
  String get ratesEmpty;

  /// No description provided for @ratesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rate'**
  String get ratesAdd;

  /// No description provided for @ratesFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get ratesFrom;

  /// No description provided for @ratesTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get ratesTo;

  /// No description provided for @ratesValue.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get ratesValue;

  /// No description provided for @ratesManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get ratesManual;

  /// No description provided for @ratesHint.
  ///
  /// In en, this message translates to:
  /// **'Updating a rate never changes past transactions.'**
  String get ratesHint;

  /// No description provided for @moreCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get moreCategories;

  /// No description provided for @moreTrash.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get moreTrash;

  /// No description provided for @moreActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get moreActivity;

  /// No description provided for @moreRates.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates'**
  String get moreRates;

  /// No description provided for @cardNet.
  ///
  /// In en, this message translates to:
  /// **'Net: {amount}'**
  String cardNet(String amount);

  /// No description provided for @cardOtherCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Other currencies (no rate yet):'**
  String get cardOtherCurrencies;

  /// No description provided for @budgetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget & savings'**
  String get budgetsTitle;

  /// No description provided for @budgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get budgetMonthly;

  /// No description provided for @budgetNone.
  ///
  /// In en, this message translates to:
  /// **'No monthly budget yet.'**
  String get budgetNone;

  /// No description provided for @budgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get budgetSet;

  /// No description provided for @budgetSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit}'**
  String budgetSpentOf(String spent, String limit);

  /// No description provided for @budgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String budgetRemaining(String amount);

  /// No description provided for @budgetOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String budgetOver(String amount);

  /// No description provided for @budgetCategories.
  ///
  /// In en, this message translates to:
  /// **'Category budgets'**
  String get budgetCategories;

  /// No description provided for @budgetAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category budget'**
  String get budgetAddCategory;

  /// No description provided for @budgetAmount.
  ///
  /// In en, this message translates to:
  /// **'Budget amount'**
  String get budgetAmount;

  /// No description provided for @budgetZeroRemoves.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to remove it.'**
  String get budgetZeroRemoves;

  /// No description provided for @budgetAlert.
  ///
  /// In en, this message translates to:
  /// **'{name}: {percent}% of the budget used'**
  String budgetAlert(String name, int percent);

  /// No description provided for @limitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending limits'**
  String get limitsTitle;

  /// No description provided for @limitDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily limit'**
  String get limitDaily;

  /// No description provided for @limitWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly limit'**
  String get limitWeekly;

  /// No description provided for @limitToday.
  ///
  /// In en, this message translates to:
  /// **'Spent today: {amount}'**
  String limitToday(String amount);

  /// No description provided for @limitThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Spent this week: {amount}'**
  String limitThisWeek(String amount);

  /// No description provided for @limitAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average this month: {amount}'**
  String limitAverage(String amount);

  /// No description provided for @monthStartDay.
  ///
  /// In en, this message translates to:
  /// **'Financial month starts on day'**
  String get monthStartDay;

  /// No description provided for @monthStartHint.
  ///
  /// In en, this message translates to:
  /// **'Changing it does not change past records.'**
  String get monthStartHint;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get planTitle;

  /// No description provided for @planExpectedIncome.
  ///
  /// In en, this message translates to:
  /// **'Expected income'**
  String get planExpectedIncome;

  /// No description provided for @planIncomeHint.
  ///
  /// In en, this message translates to:
  /// **'Based on recurring income, or edit it.'**
  String get planIncomeHint;

  /// No description provided for @planBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get planBills;

  /// No description provided for @planInstallments.
  ///
  /// In en, this message translates to:
  /// **'Installments and debts'**
  String get planInstallments;

  /// No description provided for @planRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring expenses'**
  String get planRecurring;

  /// No description provided for @planGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get planGoals;

  /// No description provided for @planAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available to spend'**
  String get planAvailable;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get goalsTitle;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet.'**
  String get goalsEmpty;

  /// No description provided for @goalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalAdd;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalName;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'Target amount'**
  String get goalTarget;

  /// No description provided for @goalDeadline.
  ///
  /// In en, this message translates to:
  /// **'Target date (optional)'**
  String get goalDeadline;

  /// No description provided for @goalNoDeadline.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get goalNoDeadline;

  /// No description provided for @goalDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get goalDeposit;

  /// No description provided for @goalWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Take money'**
  String get goalWithdraw;

  /// No description provided for @goalSaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {target} · {percent}%'**
  String goalSaved(String saved, String target, int percent);

  /// No description provided for @goalPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} per month to finish on time'**
  String goalPerMonth(String amount);

  /// No description provided for @goalPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} per week'**
  String goalPerWeek(String amount);

  /// No description provided for @goalDone.
  ///
  /// In en, this message translates to:
  /// **'Goal reached! 🎉'**
  String get goalDone;

  /// No description provided for @goalEarmarkHint.
  ///
  /// In en, this message translates to:
  /// **'Money stays in your accounts but is set aside from what you can spend.'**
  String get goalEarmarkHint;

  /// No description provided for @goalArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive goal'**
  String get goalArchive;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get emergencyTitle;

  /// No description provided for @emergencySetup.
  ///
  /// In en, this message translates to:
  /// **'Set up emergency fund'**
  String get emergencySetup;

  /// No description provided for @emergencyMonths.
  ///
  /// In en, this message translates to:
  /// **'Months of essential spending'**
  String get emergencyMonths;

  /// No description provided for @emergencyAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic target: {amount}'**
  String emergencyAuto(String amount);

  /// No description provided for @emergencyAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Average essential spending of the last 3 months × months.'**
  String get emergencyAutoHint;

  /// No description provided for @emergencyManual.
  ///
  /// In en, this message translates to:
  /// **'Set the target manually'**
  String get emergencyManual;

  /// No description provided for @emergencyWithdrawWarning.
  ///
  /// In en, this message translates to:
  /// **'You are taking money from your emergency fund.'**
  String get emergencyWithdrawWarning;

  /// No description provided for @emergencyLow.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund is below 50% of its target.'**
  String get emergencyLow;

  /// No description provided for @canBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I buy it?'**
  String get canBuyTitle;

  /// No description provided for @canBuyPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get canBuyPrice;

  /// No description provided for @canBuyCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get canBuyCheck;

  /// No description provided for @canBuyYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, you can afford it.'**
  String get canBuyYes;

  /// No description provided for @canBuyCareful.
  ///
  /// In en, this message translates to:
  /// **'You can, but be careful.'**
  String get canBuyCareful;

  /// No description provided for @canBuyNo.
  ///
  /// In en, this message translates to:
  /// **'Not now.'**
  String get canBuyNo;

  /// No description provided for @canBuyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Spendable now (balances minus savings): {amount}'**
  String canBuyAvailable(String amount);

  /// No description provided for @canBuyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Commitments in the next 30 days: {amount}'**
  String canBuyUpcoming(String amount);

  /// No description provided for @canBuyAfter.
  ///
  /// In en, this message translates to:
  /// **'Left after buying and commitments: {amount}'**
  String canBuyAfter(String amount);

  /// No description provided for @reasonNotEnoughCash.
  ///
  /// In en, this message translates to:
  /// **'The price is more than your spendable money.'**
  String get reasonNotEnoughCash;

  /// No description provided for @reasonBreaksCommitments.
  ///
  /// In en, this message translates to:
  /// **'You would not cover upcoming bills and installments.'**
  String get reasonBreaksCommitments;

  /// No description provided for @reasonOverBudget.
  ///
  /// In en, this message translates to:
  /// **'It is more than what is left of this month\'s budget.'**
  String get reasonOverBudget;

  /// No description provided for @reasonDelaysGoals.
  ///
  /// In en, this message translates to:
  /// **'It would delay your savings goals.'**
  String get reasonDelaysGoals;

  /// No description provided for @reasonAffordable.
  ///
  /// In en, this message translates to:
  /// **'Money covers the purchase and your commitments.'**
  String get reasonAffordable;

  /// No description provided for @canBuyBaseOnly.
  ///
  /// In en, this message translates to:
  /// **'Only accounts in your base currency are counted.'**
  String get canBuyBaseOnly;

  /// No description provided for @debtsTitle.
  ///
  /// In en, this message translates to:
  /// **'Debts & installments'**
  String get debtsTitle;

  /// No description provided for @debtPayable.
  ///
  /// In en, this message translates to:
  /// **'I owe'**
  String get debtPayable;

  /// No description provided for @debtReceivable.
  ///
  /// In en, this message translates to:
  /// **'Owed to me'**
  String get debtReceivable;

  /// No description provided for @debtsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No debts here.'**
  String get debtsEmpty;

  /// No description provided for @debtAdd.
  ///
  /// In en, this message translates to:
  /// **'Add debt'**
  String get debtAdd;

  /// No description provided for @debtCounterparty.
  ///
  /// In en, this message translates to:
  /// **'Person or company'**
  String get debtCounterparty;

  /// No description provided for @debtTotal.
  ///
  /// In en, this message translates to:
  /// **'Total amount'**
  String get debtTotal;

  /// No description provided for @debtHasInstallments.
  ///
  /// In en, this message translates to:
  /// **'Pay in installments'**
  String get debtHasInstallments;

  /// No description provided for @debtInstallmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Installment amount'**
  String get debtInstallmentAmount;

  /// No description provided for @debtInstallmentCount.
  ///
  /// In en, this message translates to:
  /// **'Number of installments'**
  String get debtInstallmentCount;

  /// No description provided for @debtFirstDue.
  ///
  /// In en, this message translates to:
  /// **'First due date'**
  String get debtFirstDue;

  /// No description provided for @debtFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get debtFrequency;

  /// No description provided for @debtRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String debtRemaining(String amount);

  /// No description provided for @debtPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid: {amount}'**
  String debtPaid(String amount);

  /// No description provided for @debtPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get debtPay;

  /// No description provided for @debtCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get debtCollect;

  /// No description provided for @debtClosed.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get debtClosed;

  /// No description provided for @debtNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {amount} on {date}'**
  String debtNext(String amount, String date);

  /// No description provided for @debtOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get debtOverdue;

  /// No description provided for @debtInstallments.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get debtInstallments;

  /// No description provided for @debtPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get debtPayments;

  /// No description provided for @debtUndoPayment.
  ///
  /// In en, this message translates to:
  /// **'Undo payment'**
  String get debtUndoPayment;

  /// No description provided for @debtOverpay.
  ///
  /// In en, this message translates to:
  /// **'This is more than what is left.'**
  String get debtOverpay;

  /// No description provided for @debtDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete debt'**
  String get debtDelete;

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills & subscriptions'**
  String get billsTitle;

  /// No description provided for @billsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bills yet.'**
  String get billsEmpty;

  /// No description provided for @billAdd.
  ///
  /// In en, this message translates to:
  /// **'Add bill'**
  String get billAdd;

  /// No description provided for @billName.
  ///
  /// In en, this message translates to:
  /// **'Provider name'**
  String get billName;

  /// No description provided for @billType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get billType;

  /// No description provided for @billNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get billNextDue;

  /// No description provided for @billPay.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get billPay;

  /// No description provided for @billPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billPaid;

  /// No description provided for @billDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get billDue;

  /// No description provided for @billCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get billCancelled;

  /// No description provided for @billCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop this bill'**
  String get billCancel;

  /// No description provided for @billCancelHint.
  ///
  /// In en, this message translates to:
  /// **'Paid expenses are kept.'**
  String get billCancelHint;

  /// No description provided for @billUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo payment'**
  String get billUndo;

  /// No description provided for @billMonthlyTotal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions: {month} per month · {year} per year'**
  String billMonthlyTotal(String month, String year);

  /// No description provided for @billPriceUp.
  ///
  /// In en, this message translates to:
  /// **'Price went up from {old} to {now}'**
  String billPriceUp(String old, String now);

  /// No description provided for @billHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get billHistory;

  /// No description provided for @billAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'This bill is already paid.'**
  String get billAlreadyPaid;

  /// No description provided for @billTypeElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get billTypeElectricity;

  /// No description provided for @billTypeWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get billTypeWater;

  /// No description provided for @billTypeGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get billTypeGas;

  /// No description provided for @billTypeInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get billTypeInternet;

  /// No description provided for @billTypeMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get billTypeMobile;

  /// No description provided for @billTypeRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get billTypeRent;

  /// No description provided for @billTypeDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital subscription'**
  String get billTypeDigital;

  /// No description provided for @billTypeAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual subscription'**
  String get billTypeAnnual;

  /// No description provided for @billTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get billTypeOther;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freqDaily;

  /// No description provided for @freqWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get freqWeekly;

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get freqQuarterly;

  /// No description provided for @freqSemiannual.
  ///
  /// In en, this message translates to:
  /// **'Every 6 months'**
  String get freqSemiannual;

  /// No description provided for @freqYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get freqYearly;

  /// No description provided for @freqCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get freqCustom;

  /// No description provided for @freqOnce.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get freqOnce;

  /// No description provided for @freqEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every how many days?'**
  String get freqEveryDays;

  /// No description provided for @recurringTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringTitle;

  /// No description provided for @recurringEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recurring items yet.'**
  String get recurringEmpty;

  /// No description provided for @recurringAdd.
  ///
  /// In en, this message translates to:
  /// **'Add recurring item'**
  String get recurringAdd;

  /// No description provided for @recurringStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get recurringStart;

  /// No description provided for @recurringEnd.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get recurringEnd;

  /// No description provided for @recurringRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind days before'**
  String get recurringRemind;

  /// No description provided for @recurringNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String recurringNext(String date);

  /// No description provided for @recurringPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recurringPause;

  /// No description provided for @recurringResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get recurringResume;

  /// No description provided for @recurringPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get recurringPaused;

  /// No description provided for @recurringBillHint.
  ///
  /// In en, this message translates to:
  /// **'For bills, use the Bills section so payments are not counted twice.'**
  String get recurringBillHint;

  /// No description provided for @recurringCreated.
  ///
  /// In en, this message translates to:
  /// **'{count} recurring transactions were added.'**
  String recurringCreated(int count);

  /// No description provided for @periodCloseTitle.
  ///
  /// In en, this message translates to:
  /// **'Close financial period'**
  String get periodCloseTitle;

  /// No description provided for @periodCloseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Close {period}'**
  String periodCloseCurrent(String period);

  /// No description provided for @periodCloseHint.
  ///
  /// In en, this message translates to:
  /// **'Closing saves a final summary and blocks accidental changes. You can reopen it.'**
  String get periodCloseHint;

  /// No description provided for @periodReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get periodReopen;

  /// No description provided for @periodReopenConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reopen this period? Changes will be allowed again.'**
  String get periodReopenConfirm;

  /// No description provided for @periodClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get periodClosed;

  /// No description provided for @periodReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get periodReopened;

  /// No description provided for @periodSummary.
  ///
  /// In en, this message translates to:
  /// **'Income {income} · Expenses {expenses} · Net {net}'**
  String periodSummary(String income, String expenses, String net);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention.'**
  String get notificationsEmpty;

  /// No description provided for @alertBillDue.
  ///
  /// In en, this message translates to:
  /// **'{name} is due on {date}'**
  String alertBillDue(String name, String date);

  /// No description provided for @alertBillOverdue.
  ///
  /// In en, this message translates to:
  /// **'{name} is overdue since {date}'**
  String alertBillOverdue(String name, String date);

  /// No description provided for @alertInstallmentDue.
  ///
  /// In en, this message translates to:
  /// **'{name}: installment of {amount} due on {date}'**
  String alertInstallmentDue(String name, String amount, String date);

  /// No description provided for @alertInstallmentOverdue.
  ///
  /// In en, this message translates to:
  /// **'{name}: installment overdue since {date}'**
  String alertInstallmentOverdue(String name, String date);

  /// No description provided for @alertRecurring.
  ///
  /// In en, this message translates to:
  /// **'{name} will be recorded on {date}'**
  String alertRecurring(String name, String date);

  /// No description provided for @alertGoalDone.
  ///
  /// In en, this message translates to:
  /// **'Goal reached: {name}'**
  String alertGoalDone(String name);

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelName;

  /// No description provided for @notifPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications to get reminders before bills and installments.'**
  String get notifPermissionHint;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder notifications'**
  String get settingsNotificationsOn;

  /// No description provided for @menuGoals.
  ///
  /// In en, this message translates to:
  /// **'Savings goals'**
  String get menuGoals;

  /// No description provided for @menuEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get menuEmergency;

  /// No description provided for @menuCanBuy.
  ///
  /// In en, this message translates to:
  /// **'Can I buy it?'**
  String get menuCanBuy;

  /// No description provided for @menuBills.
  ///
  /// In en, this message translates to:
  /// **'Bills & subscriptions'**
  String get menuBills;

  /// No description provided for @menuRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get menuRecurring;

  /// No description provided for @menuPeriodClose.
  ///
  /// In en, this message translates to:
  /// **'Close period'**
  String get menuPeriodClose;

  /// No description provided for @menuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get menuNotifications;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonDays.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String commonDays(int count);

  /// No description provided for @cardGoalsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} goals · {percent}% overall'**
  String cardGoalsSummary(int count, int percent);

  /// No description provided for @cardNoBillsDue.
  ///
  /// In en, this message translates to:
  /// **'No bills due in the next 7 days.'**
  String get cardNoBillsDue;

  /// No description provided for @cardNoDebtsDue.
  ///
  /// In en, this message translates to:
  /// **'No installments due in the next 30 days.'**
  String get cardNoDebtsDue;

  /// No description provided for @notifInstallmentDue.
  ///
  /// In en, this message translates to:
  /// **'{name}: an installment is due on {date}'**
  String notifInstallmentDue(String name, String date);

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @rangeDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get rangeDay;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get rangeMonth;

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get rangeYear;

  /// No description provided for @rangeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get rangeCustom;

  /// No description provided for @reportIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get reportIncome;

  /// No description provided for @reportExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reportExpenses;

  /// No description provided for @reportNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get reportNet;

  /// No description provided for @reportSavingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings rate: {percent}%'**
  String reportSavingsRate(int percent);

  /// No description provided for @reportVsPrevious.
  ///
  /// In en, this message translates to:
  /// **'{change}% vs previous period'**
  String reportVsPrevious(String change);

  /// No description provided for @reportNoPrevious.
  ///
  /// In en, this message translates to:
  /// **'No data for the previous period'**
  String get reportNoPrevious;

  /// No description provided for @reportChart.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get reportChart;

  /// No description provided for @reportTopCategories.
  ///
  /// In en, this message translates to:
  /// **'Top categories'**
  String get reportTopCategories;

  /// No description provided for @reportTopPayees.
  ///
  /// In en, this message translates to:
  /// **'Top merchants'**
  String get reportTopPayees;

  /// No description provided for @reportIncomeSources.
  ///
  /// In en, this message translates to:
  /// **'Income sources'**
  String get reportIncomeSources;

  /// No description provided for @reportBalanceTrend.
  ///
  /// In en, this message translates to:
  /// **'Balance trend'**
  String get reportBalanceTrend;

  /// No description provided for @reportBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Accounts in your base currency only.'**
  String get reportBalanceHint;

  /// No description provided for @reportCommitments.
  ///
  /// In en, this message translates to:
  /// **'Commitments and debts'**
  String get reportCommitments;

  /// No description provided for @reportOwe.
  ///
  /// In en, this message translates to:
  /// **'I owe: {amount}'**
  String reportOwe(String amount);

  /// No description provided for @reportOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed to me: {amount}'**
  String reportOwed(String amount);

  /// No description provided for @reportUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Due in 30 days: {amount}'**
  String reportUpcoming(String amount);

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period.'**
  String get reportEmpty;

  /// No description provided for @reportFilters.
  ///
  /// In en, this message translates to:
  /// **'Report builder'**
  String get reportFilters;

  /// No description provided for @reportAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get reportAccounts;

  /// No description provided for @reportCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get reportCategories;

  /// No description provided for @reportKinds.
  ///
  /// In en, this message translates to:
  /// **'Transaction types'**
  String get reportKinds;

  /// No description provided for @reportAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reportAll;

  /// No description provided for @reportApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get reportApply;

  /// No description provided for @reportClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get reportClear;

  /// No description provided for @reportSaveTemplate.
  ///
  /// In en, this message translates to:
  /// **'Save as template'**
  String get reportSaveTemplate;

  /// No description provided for @reportTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get reportTemplateName;

  /// No description provided for @reportTemplates.
  ///
  /// In en, this message translates to:
  /// **'Saved templates'**
  String get reportTemplates;

  /// No description provided for @reportFiltered.
  ///
  /// In en, this message translates to:
  /// **'Filters on'**
  String get reportFiltered;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportTitle;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel (XLSX)'**
  String get exportExcel;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get exportCsv;

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'The file is created on your device and shared only where you choose.'**
  String get exportHint;

  /// No description provided for @exportColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exportColDate;

  /// No description provided for @exportColType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get exportColType;

  /// No description provided for @exportColCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get exportColCategory;

  /// No description provided for @exportColDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get exportColDescription;

  /// No description provided for @exportColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String exportColAmount(String currency);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the file.'**
  String get exportFailed;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search everything'**
  String get searchHint;

  /// No description provided for @searchRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get searchRecent;

  /// No description provided for @searchClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get searchClearHistory;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results.'**
  String get searchNoResults;

  /// No description provided for @searchTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get searchTransactions;

  /// No description provided for @searchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get searchAccounts;

  /// No description provided for @searchPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchPeople;

  /// No description provided for @searchDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get searchDebts;

  /// No description provided for @searchBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get searchBills;

  /// No description provided for @searchCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get searchCategories;

  /// No description provided for @searchGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get searchGoals;

  /// No description provided for @searchMinAmount.
  ///
  /// In en, this message translates to:
  /// **'Min amount'**
  String get searchMinAmount;

  /// No description provided for @searchMaxAmount.
  ///
  /// In en, this message translates to:
  /// **'Max amount'**
  String get searchMaxAmount;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import transactions'**
  String get importTitle;

  /// No description provided for @importPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a file (XLSX or CSV)'**
  String get importPick;

  /// No description provided for @importXlsHint.
  ///
  /// In en, this message translates to:
  /// **'Old .xls files: open them and save as .xlsx or .csv first.'**
  String get importXlsHint;

  /// No description provided for @importBadFile.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read.'**
  String get importBadFile;

  /// No description provided for @importStepColumns.
  ///
  /// In en, this message translates to:
  /// **'Match the columns'**
  String get importStepColumns;

  /// No description provided for @importColDate.
  ///
  /// In en, this message translates to:
  /// **'Date column'**
  String get importColDate;

  /// No description provided for @importColDescription.
  ///
  /// In en, this message translates to:
  /// **'Description column'**
  String get importColDescription;

  /// No description provided for @importColAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount column (signed)'**
  String get importColAmount;

  /// No description provided for @importColDebit.
  ///
  /// In en, this message translates to:
  /// **'Money out column'**
  String get importColDebit;

  /// No description provided for @importColCredit.
  ///
  /// In en, this message translates to:
  /// **'Money in column'**
  String get importColCredit;

  /// No description provided for @importColNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get importColNone;

  /// No description provided for @importDayFirst.
  ///
  /// In en, this message translates to:
  /// **'Dates are day/month'**
  String get importDayFirst;

  /// No description provided for @importAccount.
  ///
  /// In en, this message translates to:
  /// **'Import into account'**
  String get importAccount;

  /// No description provided for @importPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreview;

  /// No description provided for @importRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows ready'**
  String importRows(int count);

  /// No description provided for @importErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} rows could not be read'**
  String importErrors(int count);

  /// No description provided for @importDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already recorded'**
  String get importDuplicate;

  /// No description provided for @importSkipDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Skip rows already recorded'**
  String get importSkipDuplicates;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import {count} transactions'**
  String importConfirm(int count);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions were imported.'**
  String importDone(int count);

  /// No description provided for @importNeedColumns.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and amount columns.'**
  String get importNeedColumns;

  /// No description provided for @reconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconcile with statement'**
  String get reconcileTitle;

  /// No description provided for @reconcileBalance.
  ///
  /// In en, this message translates to:
  /// **'Closing balance on the statement'**
  String get reconcileBalance;

  /// No description provided for @reconcileRun.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get reconcileRun;

  /// No description provided for @reconcileMatched.
  ///
  /// In en, this message translates to:
  /// **'{count} matched'**
  String reconcileMatched(int count);

  /// No description provided for @reconcileMissing.
  ///
  /// In en, this message translates to:
  /// **'In the statement, not in MIZAN'**
  String get reconcileMissing;

  /// No description provided for @reconcileExtra.
  ///
  /// In en, this message translates to:
  /// **'In MIZAN, not in the statement'**
  String get reconcileExtra;

  /// No description provided for @reconcileDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get reconcileDuplicates;

  /// No description provided for @reconcileDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference: {amount}'**
  String reconcileDifference(String amount);

  /// No description provided for @reconcileBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balances match.'**
  String get reconcileBalanced;

  /// No description provided for @reconcileAddMissing.
  ///
  /// In en, this message translates to:
  /// **'Add the missing ones'**
  String get reconcileAddMissing;

  /// No description provided for @reconcileAdjust.
  ///
  /// In en, this message translates to:
  /// **'Record an adjustment of {amount}'**
  String reconcileAdjust(String amount);

  /// No description provided for @reconcileAdjustNote.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation adjustment'**
  String get reconcileAdjustNote;

  /// No description provided for @reconcileHistory.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation log'**
  String get reconcileHistory;

  /// No description provided for @reconcileSaved.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation saved.'**
  String get reconcileSaved;

  /// No description provided for @smartTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get smartTitle;

  /// No description provided for @smartHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. lunch 120 yesterday from cash'**
  String get smartHint;

  /// No description provided for @smartContinue.
  ///
  /// In en, this message translates to:
  /// **'Review and save'**
  String get smartContinue;

  /// No description provided for @smartNothing.
  ///
  /// In en, this message translates to:
  /// **'No amount found. Add a number.'**
  String get smartNothing;

  /// No description provided for @smartVoice.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get smartVoice;

  /// No description provided for @smartListening.
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get smartListening;

  /// No description provided for @smartVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input is not available on this device.'**
  String get smartVoiceUnavailable;

  /// No description provided for @smartVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Speech is recognized on your device when it supports it.'**
  String get smartVoiceHint;

  /// No description provided for @smartSms.
  ///
  /// In en, this message translates to:
  /// **'Paste a bank message'**
  String get smartSms;

  /// No description provided for @smartSmsHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the bank SMS, then paste it here. MIZAN never reads your messages.'**
  String get smartSmsHint;

  /// No description provided for @smartPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get smartPaste;

  /// No description provided for @smartSmsSensitive.
  ///
  /// In en, this message translates to:
  /// **'This looks like a code or password. It was ignored.'**
  String get smartSmsSensitive;

  /// No description provided for @smartSmsUnknown.
  ///
  /// In en, this message translates to:
  /// **'No transaction found in this message.'**
  String get smartSmsUnknown;

  /// No description provided for @smartScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get smartScan;

  /// No description provided for @smartScanHint.
  ///
  /// In en, this message translates to:
  /// **'Read on your device. The photo is not saved or uploaded. Arabic text may not be recognized; amounts and dates usually are.'**
  String get smartScanHint;

  /// No description provided for @smartScanCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get smartScanCamera;

  /// No description provided for @smartScanGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get smartScanGallery;

  /// No description provided for @smartScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the receipt on this device.'**
  String get smartScanFailed;

  /// No description provided for @smartScanResult.
  ///
  /// In en, this message translates to:
  /// **'Found: {amount}'**
  String smartScanResult(String amount);

  /// No description provided for @actionSmart.
  ///
  /// In en, this message translates to:
  /// **'Quick entry'**
  String get actionSmart;

  /// No description provided for @moreImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get moreImport;

  /// No description provided for @moreReconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get moreReconcile;

  /// No description provided for @moreSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get moreSearch;

  /// No description provided for @advisorTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial advisor'**
  String get advisorTitle;

  /// No description provided for @advisorLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Everything on this page is calculated on your device from your own records.'**
  String get advisorLocalNote;

  /// No description provided for @advisorNeedData.
  ///
  /// In en, this message translates to:
  /// **'Add at least {months} full months of transactions to see forecasts and the health score.'**
  String advisorNeedData(int months);

  /// No description provided for @healthTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial health score'**
  String get healthTitle;

  /// No description provided for @healthOutOf.
  ///
  /// In en, this message translates to:
  /// **'{score} / 100'**
  String healthOutOf(int score);

  /// No description provided for @healthFactorSavings.
  ///
  /// In en, this message translates to:
  /// **'Savings rate: {value}%'**
  String healthFactorSavings(int value);

  /// No description provided for @healthFactorEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency cover: {value} months'**
  String healthFactorEmergency(String value);

  /// No description provided for @healthFactorDebt.
  ///
  /// In en, this message translates to:
  /// **'Debt payments: {value}% of income'**
  String healthFactorDebt(int value);

  /// No description provided for @healthFactorBudget.
  ///
  /// In en, this message translates to:
  /// **'Months within budget: {value}%'**
  String healthFactorBudget(int value);

  /// No description provided for @healthPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} of {max} points'**
  String healthPoints(int points, int max);

  /// No description provided for @healthFormula.
  ///
  /// In en, this message translates to:
  /// **'How it is calculated'**
  String get healthFormula;

  /// No description provided for @healthFormulaText.
  ///
  /// In en, this message translates to:
  /// **'Savings rate (35 points): full at 20% or more. Emergency cover (30): liquid balances divided by an average essential month, full at 6 months. Debt payments (20): full at 10% of income or less, zero at 50%. Budget (15): share of months within the monthly budget, counted only when a budget exists. Based on the last full months.'**
  String get healthFormulaText;

  /// No description provided for @healthTipSavings.
  ///
  /// In en, this message translates to:
  /// **'To improve: set a monthly budget and move a fixed amount to a goal on payday.'**
  String get healthTipSavings;

  /// No description provided for @healthTipEmergency.
  ///
  /// In en, this message translates to:
  /// **'To improve: build the emergency fund toward 3–6 months of essential spending.'**
  String get healthTipEmergency;

  /// No description provided for @healthTipDebt.
  ///
  /// In en, this message translates to:
  /// **'To improve: pay down the most expensive debt first and avoid new installments.'**
  String get healthTipDebt;

  /// No description provided for @healthTipBudget.
  ///
  /// In en, this message translates to:
  /// **'To improve: review the categories that went over budget last month.'**
  String get healthTipBudget;

  /// No description provided for @healthVsLast.
  ///
  /// In en, this message translates to:
  /// **'Last month: {score}'**
  String healthVsLast(int score);

  /// No description provided for @forecastMonthEnd.
  ///
  /// In en, this message translates to:
  /// **'Expected spending by period end'**
  String get forecastMonthEnd;

  /// No description provided for @forecastSoFar.
  ///
  /// In en, this message translates to:
  /// **'Spent so far: {amount}'**
  String forecastSoFar(String amount);

  /// No description provided for @forecastBasisHistory.
  ///
  /// In en, this message translates to:
  /// **'Estimate: spending so far plus your typical daily spending of past months for the remaining days.'**
  String get forecastBasisHistory;

  /// No description provided for @forecastBasisPace.
  ///
  /// In en, this message translates to:
  /// **'Estimate based on this period\'s pace only, so it is less reliable.'**
  String get forecastBasisPace;

  /// No description provided for @forecastScenarios.
  ///
  /// In en, this message translates to:
  /// **'Balance outlook (estimates, not guaranteed)'**
  String get forecastScenarios;

  /// No description provided for @forecastMonths.
  ///
  /// In en, this message translates to:
  /// **'{months} months'**
  String forecastMonths(int months);

  /// No description provided for @forecastOptimistic.
  ///
  /// In en, this message translates to:
  /// **'Optimistic'**
  String get forecastOptimistic;

  /// No description provided for @forecastMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get forecastMiddle;

  /// No description provided for @forecastConservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get forecastConservative;

  /// No description provided for @forecastAssumptions.
  ///
  /// In en, this message translates to:
  /// **'Assumptions: base-currency accounts only; each future month saves like your past {count} months (middle = median, optimistic and conservative = better and worse quarters). No interest, inflation, or new debts. Uncertainty grows with time.'**
  String forecastAssumptions(int count);

  /// No description provided for @forecastMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly net: {amount}'**
  String forecastMonthly(String amount);

  /// No description provided for @depletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts running low'**
  String get depletionTitle;

  /// No description provided for @depletionDays.
  ///
  /// In en, this message translates to:
  /// **'About {days} days at the last 90 days\' pace'**
  String depletionDays(int days);

  /// No description provided for @depletionNone.
  ///
  /// In en, this message translates to:
  /// **'No account is shrinking at its recent pace.'**
  String get depletionNone;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart review'**
  String get reviewTitle;

  /// No description provided for @reviewDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possibly recorded twice'**
  String get reviewDuplicate;

  /// No description provided for @reviewUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusually large for its category'**
  String get reviewUnusual;

  /// No description provided for @reviewUncategorized.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions without a category'**
  String reviewUncategorized(int count);

  /// No description provided for @reviewNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review.'**
  String get reviewNothing;

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Suggestions only. Nothing changes unless you edit it.'**
  String get reviewHint;

  /// No description provided for @spikesTitle.
  ///
  /// In en, this message translates to:
  /// **'Higher spending than usual'**
  String get spikesTitle;

  /// No description provided for @spikesLine.
  ///
  /// In en, this message translates to:
  /// **'{category}: {now} (usual {avg})'**
  String spikesLine(String category, String now, String avg);

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI assistant'**
  String get aiTitle;

  /// No description provided for @aiOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Turn it on to ask questions. Nothing is sent until you approve each question.'**
  String get aiOff;

  /// No description provided for @aiEnable.
  ///
  /// In en, this message translates to:
  /// **'Use the AI assistant'**
  String get aiEnable;

  /// No description provided for @aiPrivacy.
  ///
  /// In en, this message translates to:
  /// **'When you ask, your question and the summary numbers shown in the preview are sent to MIZAN\'s server and then to Google Gemini (free tier). Google may use this text to improve its products, including training its models, and people at Google may review it. Account names, card numbers, receipts and messages are never sent. Don\'t type personal details in your question.'**
  String get aiPrivacy;

  /// No description provided for @aiQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Why did my spending rise this month?'**
  String get aiQuestionHint;

  /// No description provided for @aiPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview what will be sent'**
  String get aiPreview;

  /// No description provided for @aiSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiSend;

  /// No description provided for @aiAnswerNote.
  ///
  /// In en, this message translates to:
  /// **'AI answer. It explains your numbers; it does not change anything. Check important decisions yourself.'**
  String get aiAnswerNote;

  /// No description provided for @aiLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left today'**
  String aiLeft(int count);

  /// No description provided for @aiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The AI assistant is not set up on the server yet.'**
  String get aiNotConfigured;

  /// No description provided for @aiOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again later.'**
  String get aiOffline;

  /// No description provided for @aiDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s limit of 20 questions is used up.'**
  String get aiDailyLimit;

  /// No description provided for @aiBusy.
  ///
  /// In en, this message translates to:
  /// **'The assistant is busy. Try again in a minute.'**
  String get aiBusy;

  /// No description provided for @aiRefused.
  ///
  /// In en, this message translates to:
  /// **'The assistant could not answer this question.'**
  String get aiRefused;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get aiFailed;

  /// No description provided for @zakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakatTitle;

  /// No description provided for @zakatPending.
  ///
  /// In en, this message translates to:
  /// **'Calculated using the published fatwas of Egypt\'s Dar al-Ifta. This is an estimate to help you, not a fatwa: for your own case, ask Dar al-Ifta (phone 107 in Egypt, or its website).'**
  String get zakatPending;

  /// No description provided for @zakatAssetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recorded money (information only)'**
  String get zakatAssetsTitle;

  /// No description provided for @zakatAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'This is a total of your account balances, not a zakat amount. Ask a qualified scholar about what is due.'**
  String get zakatAssetsHint;

  /// No description provided for @zakatRecordPaid.
  ///
  /// In en, this message translates to:
  /// **'Record zakat paid'**
  String get zakatRecordPaid;

  /// No description provided for @zakatPaidHistory.
  ///
  /// In en, this message translates to:
  /// **'Zakat paid'**
  String get zakatPaidHistory;

  /// No description provided for @zakatNone.
  ///
  /// In en, this message translates to:
  /// **'No zakat payments recorded.'**
  String get zakatNone;

  /// No description provided for @voiceCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Use online speech recognition?'**
  String get voiceCloudTitle;

  /// No description provided for @voiceCloudBody.
  ///
  /// In en, this message translates to:
  /// **'On-device recognition is not available here. Your phone\'s speech service (Google or Apple) may send your voice to its servers to turn it into text. MIZAN does not receive or keep the audio.'**
  String get voiceCloudBody;

  /// No description provided for @voiceCloudAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get voiceCloudAllow;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock again after'**
  String get lockAfter;

  /// No description provided for @lockImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockImmediately;

  /// No description provided for @lockSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String lockSeconds(int seconds);

  /// No description provided for @lockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String lockMinutes(int minutes);

  /// No description provided for @secureScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get secureScreenTitle;

  /// No description provided for @secureScreenHint.
  ///
  /// In en, this message translates to:
  /// **'Android blocks screenshots and hides MIZAN in recent apps. iPhone cannot block screenshots; MIZAN covers its screen in the app switcher instead.'**
  String get secureScreenHint;

  /// No description provided for @lockSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN from the setup screens to turn on the app lock.'**
  String get lockSetupHint;

  /// No description provided for @settingsDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and devices'**
  String get settingsDataTitle;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'A backup file holds all your records, encrypted with a password you choose. Keep the file anywhere (Drive, email, computer): without the password nobody can read it.'**
  String get backupIntro;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'MIZAN cannot recover a forgotten backup password. The recovery key does not open backups.'**
  String get backupPasswordWarning;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create backup file'**
  String get backupCreate;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get backupRestore;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @backupPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get backupPasswordAgain;

  /// No description provided for @backupPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters.'**
  String backupPasswordShort(int min);

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get backupPasswordMismatch;

  /// No description provided for @backupWorking.
  ///
  /// In en, this message translates to:
  /// **'Encrypting…'**
  String get backupWorking;

  /// No description provided for @backupReady.
  ///
  /// In en, this message translates to:
  /// **'Backup created. Choose where to save it.'**
  String get backupReady;

  /// No description provided for @backupShareText.
  ///
  /// In en, this message translates to:
  /// **'MIZAN encrypted backup'**
  String get backupShareText;

  /// No description provided for @backupRestoreWarning.
  ///
  /// In en, this message translates to:
  /// **'Restoring replaces all records on this device with the ones in the file. This cannot be undone.'**
  String get backupRestoreWarning;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace my data'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored.'**
  String get backupRestored;

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or the file was changed.'**
  String get backupWrongPassword;

  /// No description provided for @backupBadFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a MIZAN backup file.'**
  String get backupBadFile;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of MIZAN. Update the app first.'**
  String get backupNewer;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String backupLast(String date);

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet.'**
  String get backupNever;

  /// No description provided for @backupRemind.
  ///
  /// In en, this message translates to:
  /// **'Make a backup file at least once a week and keep it off this phone. The daily automatic backup below stays on this phone only.'**
  String get backupRemind;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync and devices'**
  String get syncTitle;

  /// No description provided for @syncIntro.
  ///
  /// In en, this message translates to:
  /// **'Sync keeps your records the same on your phone and tablet. Everything is encrypted on the device before upload: the server stores only data it cannot read.'**
  String get syncIntro;

  /// No description provided for @syncOff.
  ///
  /// In en, this message translates to:
  /// **'Sync is off on this device.'**
  String get syncOff;

  /// No description provided for @syncOn.
  ///
  /// In en, this message translates to:
  /// **'Sync is on.'**
  String get syncOn;

  /// No description provided for @syncStart.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync on this device'**
  String get syncStart;

  /// No description provided for @syncJoin.
  ///
  /// In en, this message translates to:
  /// **'Join from another device'**
  String get syncJoin;

  /// No description provided for @syncRecover.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery key'**
  String get syncRecover;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncLast.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {date}'**
  String syncLast(String date);

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced: {sent} sent, {received} received.'**
  String syncDone(int sent, int received);

  /// No description provided for @syncSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} changes could not be read and were skipped.'**
  String syncSkipped(int count);

  /// No description provided for @syncRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery key'**
  String get syncRecoveryTitle;

  /// No description provided for @syncRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Write this key down and keep it somewhere safe. It is shown only once. If you lose all your devices and this key, your cloud data cannot be recovered: there is no back door.'**
  String get syncRecoveryBody;

  /// No description provided for @syncRecoverySaved.
  ///
  /// In en, this message translates to:
  /// **'I wrote it down'**
  String get syncRecoverySaved;

  /// No description provided for @syncRecoveryCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get syncRecoveryCopy;

  /// No description provided for @syncAddDevice.
  ///
  /// In en, this message translates to:
  /// **'Add a device'**
  String get syncAddDevice;

  /// No description provided for @syncAddScan.
  ///
  /// In en, this message translates to:
  /// **'On the new device open Devices, choose \"Join from another device\", and scan this code. It works for 5 minutes.'**
  String get syncAddScan;

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other device…'**
  String get syncWaiting;

  /// No description provided for @syncCheckCode.
  ///
  /// In en, this message translates to:
  /// **'Check code: {code}'**
  String syncCheckCode(String code);

  /// No description provided for @syncCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Make sure the same code shows on both devices. If they differ, cancel.'**
  String get syncCheckHint;

  /// No description provided for @syncApprove.
  ///
  /// In en, this message translates to:
  /// **'Codes match, add the device'**
  String get syncApprove;

  /// No description provided for @syncScan.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get syncScan;

  /// No description provided for @syncPasteCode.
  ///
  /// In en, this message translates to:
  /// **'Or paste the code'**
  String get syncPasteCode;

  /// No description provided for @syncJoinWaiting.
  ///
  /// In en, this message translates to:
  /// **'Confirm on your other device that it shows this code.'**
  String get syncJoinWaiting;

  /// No description provided for @syncJoined.
  ///
  /// In en, this message translates to:
  /// **'This device is now part of your vault.'**
  String get syncJoined;

  /// No description provided for @syncRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the recovery key exactly as you wrote it.'**
  String get syncRecoveryHint;

  /// No description provided for @syncDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get syncDevices;

  /// No description provided for @syncThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get syncThisDevice;

  /// No description provided for @syncDeviceAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String syncDeviceAdded(String date);

  /// No description provided for @syncRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get syncRemove;

  /// No description provided for @syncRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this device? It will stop receiving changes and the vault moves to a new key. Data it already downloaded cannot be erased remotely.'**
  String get syncRemoveConfirm;

  /// No description provided for @syncConflicts.
  ///
  /// In en, this message translates to:
  /// **'Needs your choice'**
  String get syncConflicts;

  /// No description provided for @syncConflictBody.
  ///
  /// In en, this message translates to:
  /// **'This transaction was changed on two devices before they synced.'**
  String get syncConflictBody;

  /// No description provided for @syncConflictTheirs.
  ///
  /// In en, this message translates to:
  /// **'Other device: {text}'**
  String syncConflictTheirs(String text);

  /// No description provided for @syncKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep this device'**
  String get syncKeepMine;

  /// No description provided for @syncTakeTheirs.
  ///
  /// In en, this message translates to:
  /// **'Use the other device'**
  String get syncTakeTheirs;

  /// No description provided for @syncDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my cloud data'**
  String get syncDelete;

  /// No description provided for @syncDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your encrypted data from the server and stop sync on all devices? Records on this device stay.'**
  String get syncDeleteConfirm;

  /// No description provided for @syncDeleted.
  ///
  /// In en, this message translates to:
  /// **'Cloud data deleted.'**
  String get syncDeleted;

  /// No description provided for @syncErrNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Sync is not available in this build.'**
  String get syncErrNotConfigured;

  /// No description provided for @syncErrOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your data is safe on this device; try again later.'**
  String get syncErrOffline;

  /// No description provided for @syncErrUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'This device is no longer part of the vault.'**
  String get syncErrUnauthorized;

  /// No description provided for @syncErrCode.
  ///
  /// In en, this message translates to:
  /// **'The code or key is not valid, or it expired.'**
  String get syncErrCode;

  /// No description provided for @syncErrConflict.
  ///
  /// In en, this message translates to:
  /// **'This device already belongs to a vault.'**
  String get syncErrConflict;

  /// No description provided for @syncErrFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get syncErrFailed;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. Paste the code instead.'**
  String get cameraUnavailable;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get helpTitle;

  /// No description provided for @helpQ1.
  ///
  /// In en, this message translates to:
  /// **'Where is my data stored?'**
  String get helpQ1;

  /// No description provided for @helpA1.
  ///
  /// In en, this message translates to:
  /// **'On this device, in an encrypted database. Nothing leaves it unless you turn on sync, export a file or ask the AI assistant, and each of these tells you first.'**
  String get helpA1;

  /// No description provided for @helpQ2.
  ///
  /// In en, this message translates to:
  /// **'How are balances calculated?'**
  String get helpQ2;

  /// No description provided for @helpA2.
  ///
  /// In en, this message translates to:
  /// **'Opening balance plus every transaction that touches the account. Deleted transactions stop counting; restoring them brings them back.'**
  String get helpA2;

  /// No description provided for @helpQ3.
  ///
  /// In en, this message translates to:
  /// **'I forgot my PIN'**
  String get helpQ3;

  /// No description provided for @helpA3.
  ///
  /// In en, this message translates to:
  /// **'For your security MIZAN cannot reset the PIN. Reinstall the app and restore your latest backup file, or join your vault again with the recovery key.'**
  String get helpA3;

  /// No description provided for @helpQ4.
  ///
  /// In en, this message translates to:
  /// **'What is the difference between the backup password and the recovery key?'**
  String get helpQ4;

  /// No description provided for @helpA4.
  ///
  /// In en, this message translates to:
  /// **'The backup password opens backup files only. The recovery key brings back access to sync on a new device. Keep both; one cannot replace the other.'**
  String get helpA4;

  /// No description provided for @helpQ5.
  ///
  /// In en, this message translates to:
  /// **'Why can\'t MIZAN read my bank SMS?'**
  String get helpQ5;

  /// No description provided for @helpA5.
  ///
  /// In en, this message translates to:
  /// **'Phones do not let apps read messages freely. Copy the message and use Quick entry → Paste bank SMS; MIZAN fills the form and you confirm.'**
  String get helpA5;

  /// No description provided for @helpQ6.
  ///
  /// In en, this message translates to:
  /// **'Does the AI assistant see my transactions?'**
  String get helpQ6;

  /// No description provided for @helpA6.
  ///
  /// In en, this message translates to:
  /// **'No. It only receives totals you preview and approve, never transaction details or account numbers. It cannot change your data.'**
  String get helpA6;

  /// No description provided for @helpVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String helpVersion(String version);

  /// No description provided for @zakatCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat calculator'**
  String get zakatCalcTitle;

  /// No description provided for @zakatGoldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price of 1 gram of 21-karat gold today'**
  String get zakatGoldPrice;

  /// No description provided for @zakatGoldPriceHint.
  ///
  /// In en, this message translates to:
  /// **'MIZAN does not fetch prices. Enter today\'s price from a source you trust.'**
  String get zakatGoldPriceHint;

  /// No description provided for @zakatCash.
  ///
  /// In en, this message translates to:
  /// **'Cash, bank and wallets'**
  String get zakatCash;

  /// No description provided for @zakatCashHint.
  ///
  /// In en, this message translates to:
  /// **'Filled from your accounts. Includes what you saved from your salary; the salary itself has no zakat.'**
  String get zakatCashHint;

  /// No description provided for @zakatCertificates.
  ///
  /// In en, this message translates to:
  /// **'Bank certificates and deposits (principal + profits)'**
  String get zakatCertificates;

  /// No description provided for @zakatSavingsGold.
  ///
  /// In en, this message translates to:
  /// **'Gold kept for saving or trade (value)'**
  String get zakatSavingsGold;

  /// No description provided for @zakatSavingsGoldHint.
  ///
  /// In en, this message translates to:
  /// **'Gold worn as jewelry has no zakat according to Dar al-Ifta.'**
  String get zakatSavingsGoldHint;

  /// No description provided for @zakatShares.
  ///
  /// In en, this message translates to:
  /// **'Shares held for trading (market value)'**
  String get zakatShares;

  /// No description provided for @zakatSharesHint.
  ///
  /// In en, this message translates to:
  /// **'For long-term shares in industrial or service companies, zakat is on their profits only, and those are already in your accounts.'**
  String get zakatSharesHint;

  /// No description provided for @zakatDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts you owe to people'**
  String get zakatDebts;

  /// No description provided for @zakatDebtsHint.
  ///
  /// In en, this message translates to:
  /// **'Filled from your open debts. Debts are deducted before comparing with the nisab.'**
  String get zakatDebtsHint;

  /// No description provided for @zakatYear.
  ///
  /// In en, this message translates to:
  /// **'A full hijri year has passed with my money at or above the nisab'**
  String get zakatYear;

  /// No description provided for @zakatNisab.
  ///
  /// In en, this message translates to:
  /// **'Nisab (85 g of 21-karat gold)'**
  String get zakatNisab;

  /// No description provided for @zakatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total zakatable money'**
  String get zakatTotal;

  /// No description provided for @zakatBase.
  ///
  /// In en, this message translates to:
  /// **'After deducting debts'**
  String get zakatBase;

  /// No description provided for @zakatDue.
  ///
  /// In en, this message translates to:
  /// **'Zakat due (2.5%)'**
  String get zakatDue;

  /// No description provided for @zakatBelowNisab.
  ///
  /// In en, this message translates to:
  /// **'Your money after debts is below the nisab, so no zakat is due.'**
  String get zakatBelowNisab;

  /// No description provided for @zakatYearNotComplete.
  ///
  /// In en, this message translates to:
  /// **'You are above the nisab. Zakat becomes due when a full hijri year has passed.'**
  String get zakatYearNotComplete;

  /// No description provided for @zakatEnterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter the gold price to calculate.'**
  String get zakatEnterPrice;

  /// No description provided for @zakatOtherCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Accounts in other currencies are not included. Convert them and add them yourself.'**
  String get zakatOtherCurrencies;

  /// No description provided for @zakatAskCases.
  ///
  /// In en, this message translates to:
  /// **'Ask Dar al-Ifta about: money owed to you, a deposit you live off (some scholars allow 10% of the profits instead), business or property, and agriculture.'**
  String get zakatAskCases;

  /// No description provided for @zakatSources.
  ///
  /// In en, this message translates to:
  /// **'Sources (Dar al-Ifta fatwas)'**
  String get zakatSources;

  /// No description provided for @zakatSrcNisab.
  ///
  /// In en, this message translates to:
  /// **'Nisab: 85 g of 21-karat gold'**
  String get zakatSrcNisab;

  /// No description provided for @zakatSrcRate.
  ///
  /// In en, this message translates to:
  /// **'Rate 2.5%, year, certificates'**
  String get zakatSrcRate;

  /// No description provided for @zakatSrcDebts.
  ///
  /// In en, this message translates to:
  /// **'Deducting debts'**
  String get zakatSrcDebts;

  /// No description provided for @zakatSrcJewelry.
  ///
  /// In en, this message translates to:
  /// **'Gold jewelry'**
  String get zakatSrcJewelry;

  /// No description provided for @zakatSrcSalary.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get zakatSrcSalary;

  /// No description provided for @zakatSrcDeposits.
  ///
  /// In en, this message translates to:
  /// **'Bank deposits'**
  String get zakatSrcDeposits;

  /// No description provided for @zakatSrcShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get zakatSrcShares;

  /// No description provided for @zakatPayDue.
  ///
  /// In en, this message translates to:
  /// **'Record this zakat as paid'**
  String get zakatPayDue;

  /// No description provided for @fileWrongType.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported. Pick the right file and try again.'**
  String get fileWrongType;

  /// No description provided for @fileTooBig.
  ///
  /// In en, this message translates to:
  /// **'This file is empty or larger than {mb} MB.'**
  String fileTooBig(int mb);

  /// No description provided for @autoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily automatic backup'**
  String get autoBackupTitle;

  /// No description provided for @autoBackupSwitch.
  ///
  /// In en, this message translates to:
  /// **'Back up automatically every day'**
  String get autoBackupSwitch;

  /// No description provided for @autoBackupIntro.
  ///
  /// In en, this message translates to:
  /// **'Once a day, while the app is open, MIZAN saves an encrypted copy on this phone and keeps the last 7. They protect you from mistakes on this phone, but they can\'t be opened on another phone: for a new phone, use a backup file or sync.'**
  String get autoBackupIntro;

  /// No description provided for @autoBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get autoBackupNow;

  /// No description provided for @autoBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup saved on this phone.'**
  String get autoBackupDone;

  /// No description provided for @autoBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get autoBackupRestore;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
