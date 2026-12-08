import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Screens/keys_screen.dart';
import 'package:you_and_me/Services/proof_crypto.dart';
import 'package:you_and_me/Services/proof_service.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const domKey = 'AQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyA=';
  const fakeKey = 'IB8eHRwbGhkYFxYVFBMSERAPDg0MCwoJCAcGBQQDAgE=';

  AppController couple() {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'pet', name: 'Luna', role: MemberRole.pet, species: 'puppy'),
    ]);
    c.settings.activeMemberId = 'pet';
    c.data.deviceKeys.add(DeviceKey(id: 'dom:a', authorId: 'dom', deviceId: 'a', publicKey: domKey));
    return c;
  }

  test('the code is stable, readable and different for each key', () async {
    final code = await securityCode(domKey);
    expect(code, matches(RegExp(r'^(\d{5} ){5}\d{5}$')));
    expect(await securityCode(domKey), code);
    expect(await securityCode(fakeKey), isNot(code));
  });

  test('after verifying, a new unknown device raises a warning', () {
    final c = couple();
    expect(c.hasUnverifiedRecipient('mine'), isFalse, reason: 'no warnings until someone verifies');
    c.setKeyTrusted(domKey, true);
    expect(c.hasUnverifiedRecipient('mine'), isFalse);
    c.data.deviceKeys.add(DeviceKey(id: 'dom:b', authorId: 'dom', deviceId: 'b', publicKey: fakeKey));
    expect(c.hasUnverifiedRecipient('mine'), isTrue);
  });

  test('a partner key cannot be removed from this side, and trust is not exported', () {
    final c = couple();
    c.removeDeviceKey(c.data.deviceKeys.single);
    expect(c.data.deviceKeys, hasLength(1));
    c.setKeyTrusted(domKey, true);
    expect(c.exportJson(), isNot(contains('"trustedKeys": [\n  "')));
    expect(c.settings.trustedKeys, {domKey});
  });

  testWidgets('the screen lists the partner device and marks it verified', (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = couple();
    final kit = ProofKit(OfflineProofStorage());
    final code = await tester.runAsync(() async {
      await kit.crypto.identity();
      return securityCode(domKey);
    });
    await tester.pumpWidget(MultiProvider(
      providers: [ChangeNotifierProvider.value(value: c), Provider<ProofKit>.value(value: kit)],
      child: MaterialApp(
        theme: AppTheme.build(0xFFBDA8EE, Brightness.light),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.5)), child: child!),
        home: const KeysScreen(),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(find.text('Dispositivo de Tay'), findsOneWidget);
    expect(find.text(code!), findsOneWidget);
    await tester.ensureVisible(find.text('El código coincide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('El código coincide'));
    await tester.pumpAndSettle();
    expect(find.text('Verificado'), findsOneWidget);
  });
}
