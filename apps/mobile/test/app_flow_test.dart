import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/features/about/about_screen.dart';

import 'helpers.dart';

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.byKey(ValueKey('pin-$digit')));
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pumpAndSettle();
}

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  testWidgets('first run: Arabic RTL by default, onboarding creates the account and PIN', (tester) async {
    final keyStore = MemoryKeyStore();
    final services = await testServices(keyStore: keyStore);
    await pumpApp(tester, services);

    // Arabic is the default language and the layout is right-to-left.
    expect(find.text('تخطي'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('تخطي'))), TextDirection.rtl);

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    // Language: switch to English, layout flips to LTR.
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your language'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Next'))), TextDirection.ltr);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Base currency: keep EGP.
    expect(find.text('Base currency'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // First account: name is required.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('account-name')), 'Wallet');
    await tester.enterText(find.byKey(const ValueKey('opening-balance')), '1,500.505');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid amount'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('opening-balance')), '1,500.50');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Appearance.
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Lock: mismatching PINs are rejected, then a matching PIN is saved.
    await enterPin(tester, '123456');
    await enterPin(tester, '654321');
    expect(find.text('PINs do not match. Try again.'), findsOneWidget);
    await enterPin(tester, '123456');
    await enterPin(tester, '123456');

    // Dashboard shows the real total with Western digits.
    expect(find.byKey(const ValueKey('brand-title')), findsOneWidget);
    expect(find.text('EGP 1,500.50'), findsOneWidget);
    expect(find.text('1 account'), findsOneWidget);
    expect(await keyStore.pinHash(), 'fake:123456');

    final rows = await services.db.select(services.db.accounts).get();
    expect(rows.single.openingBalanceMinor, 150050);
    expect(rows.single.currency, 'EGP');
    expect(rows.single.type, AccountType.cash.name);
    expect(await services.db.select(services.db.syncOutbox).get(), hasLength(1));

    // Hide balances.
    await tester.tap(find.byKey(const ValueKey('toggle-balances')));
    await tester.pumpAndSettle();
    expect(find.text('EGP 1,500.50'), findsNothing);
    expect(find.text('••••••'), findsNWidgets(3), reason: 'balance, monthly income and expenses are masked');

    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('a returning user with a PIN must unlock first', (tester) async {
    final keyStore = MemoryKeyStore();
    await keyStore.setPinHash('fake:2468');
    final services = await (() async {
      final db = memoryDatabase();
      final seeded = await testServices(db: db, keyStore: keyStore);
      await seeded.settings.write(SettingKeys.onboardingDone, 'true');
      await seeded.settings.write(SettingKeys.language, 'en');
      await seeded.settings.write('security.pin_length', '4');
      // Re-read settings as a fresh app start would.
      return testServices(db: db, keyStore: keyStore);
    })();
    await pumpApp(tester, services);

    expect(find.text('MIZAN is locked'), findsOneWidget);
    expect(find.textContaining('EGP'), findsNothing, reason: 'no financial data on the lock screen');

    await enterPin(tester, '1111');
    expect(find.text('Wrong PIN'), findsOneWidget);

    await enterPin(tester, '2468');
    expect(find.byKey(const ValueKey('brand-title')), findsOneWidget);

    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('About shows the developer name, and only there', (tester) async {
    final services = await (() async {
      final db = memoryDatabase();
      final seeded = await testServices(db: db);
      await seeded.settings.write(SettingKeys.onboardingDone, 'true');
      return testServices(db: db);
    })();
    await pumpApp(tester, services);

    // Dashboard (Arabic) does not show the developer name.
    expect(find.text(developerName), findsNothing);

    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('عن التطبيق'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('عن التطبيق'));
    await tester.pumpAndSettle();

    expect(find.text('المطوّر'), findsOneWidget);
    expect(find.text(developerName), findsOneWidget);

    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('tablet layout uses a navigation rail with the add button', (tester) async {
    final services = await (() async {
      final db = memoryDatabase();
      final seeded = await testServices(db: db);
      await seeded.settings.write(SettingKeys.onboardingDone, 'true');
      return testServices(db: db);
    })();
    await pumpApp(tester, services, size: const Size(1200, 800));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byKey(const ValueKey('quick-add')), findsOneWidget);

    await disposeApp(tester, services);
  }, timeout: timeout);
}
