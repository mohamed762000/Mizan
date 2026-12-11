import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan/app/sync_providers.dart';
import 'package:mizan/security/vault_crypto.dart';

import 'fake_sync_server.dart';
import 'helpers.dart';
import 'tx_flow_test.dart' show readyServices;

void main() {
  const timeout = Timeout(Duration(seconds: 90));

  Future<void> openMore(WidgetTester tester, String item) async {
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(item), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text(item));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 300)));
  }

  testWidgets('secure screen setting is on by default and can be changed', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await openMore(tester, 'Settings');
    final toggle = find.byKey(const ValueKey('secure-screen'));
    await tester.scrollUntilVisible(toggle, 200, scrollable: find.byType(Scrollable).first);
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
    // Without a PIN there is no auto-lock timer to choose.
    expect(find.byKey(const ValueKey('lock-timeout')), findsNothing);
    await tester.tap(toggle);
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 100)));
    final stored = await tester.runAsync(() => services.settings.readAll());
    expect(stored!['security.secure_screen'], 'false');
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('backup asks for a strong, repeated password', (tester) async {
    final services = await readyServices();
    await pumpApp(tester, services);
    await openMore(tester, 'Backup');
    await tester.tap(find.byKey(const ValueKey('backup-create')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('backup-password')), 'short');
    await tester.enterText(find.byKey(const ValueKey('backup-password-again')), 'short');
    await tester.tap(find.byKey(const ValueKey('backup-password-ok')));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('backup-password')), 'long enough 1');
    await tester.enterText(find.byKey(const ValueKey('backup-password-again')), 'long enough 2');
    await tester.tap(find.byKey(const ValueKey('backup-password-ok')));
    await tester.pumpAndSettle();
    expect(find.text('The passwords do not match.'), findsOneWidget);
    await disposeApp(tester, services);
  }, timeout: timeout);

  testWidgets('turning on sync shows the recovery key once', (tester) async {
    final services = await readyServices();
    final crypto = (await tester.runAsync(VaultCrypto.create))!;
    final server = FakeSyncServer();
    await pumpApp(tester, services, overrides: [
      syncTransportProvider.overrideWithValue(server.as('user-1')),
      vaultCryptoProvider.overrideWithValue(Future.value(crypto)),
    ]);
    await openMore(tester, 'Devices');
    expect(find.text('Sync is off on this device.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sync-start')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 500)));
    expect(find.text('Your recovery key'), findsOneWidget);
    final key = tester.widget<SelectableText>(find.byKey(const ValueKey('recovery-key'))).data!;
    expect(key.replaceAll('-', ''), hasLength(54));
    await tester.tap(find.byKey(const ValueKey('recovery-saved')));
    await settle(tester, () => Future<void>.delayed(const Duration(milliseconds: 500)));
    expect(find.text('Sync is on.'), findsOneWidget);
    expect(server.vaults, hasLength(1));
    expect(server.ops, isNotEmpty, reason: 'existing records were uploaded, encrypted');
    await disposeApp(tester, services);
  }, timeout: timeout);
}
