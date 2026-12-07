import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Screens/lock_screen.dart';
import 'package:you_and_me/Services/biometric_service.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/app.dart';

import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';

class FakeBiometrics implements BiometricService {
  bool accept = false;
  bool deviceLock = true;
  final asked = <bool>[]; // biometricOnly de cada petición

  @override
  Future<bool> supported() async => true;
  @override
  Future<bool> enrolled() async => true;
  @override
  Future<bool> canUnlock() async => deviceLock;
  @override
  Future<bool> authenticate(String reason, {required bool biometricOnly}) async {
    asked.add(biometricOnly);
    return accept;
  }
}

void main() {
  AppController locked({String? pin}) {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    final dom = Member(name: 'Tay', role: MemberRole.handler, title: 'dominant');
    c.data.members.add(dom);
    c.settings
      ..activeMemberId = dom.id
      ..onboarded = true;
    if (pin != null) c.setPin(pin);
    c.setBiometric(true);
    c.lockNow();
    return c;
  }

  Future<void> open(WidgetTester tester, AppController c, FakeBiometrics bio) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
      biometrics: bio,
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('asks on open and stays locked if it is cancelled', (tester) async {
    final c = locked();
    final bio = FakeBiometrics();
    await open(tester, c, bio);
    expect(bio.asked, [false], reason: 'without an app PIN the phone lock is the fallback');
    expect(c.locked, isTrue);
    expect(find.byType(NavigationBar), findsNothing);

    bio.accept = true;
    await tester.tap(find.byIcon(Icons.fingerprint_rounded));
    await tester.pumpAndSettle();
    expect(c.locked, isFalse);
    expect(find.byType(LockScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('with an app PIN only biometrics are accepted, and the PIN still works', (tester) async {
    final c = locked(pin: '1234');
    final bio = FakeBiometrics();
    await open(tester, c, bio);
    expect(bio.asked, [true]);
    expect(c.tryUnlock('0000'), isFalse);
    expect(c.tryUnlock('1234'), isTrue);
  });

  testWidgets('a phone without any lock does not shut its owner out', (tester) async {
    final c = locked();
    final bio = FakeBiometrics()..deviceLock = false;
    await open(tester, c, bio);
    expect(c.locked, isFalse);
    expect(c.settings.biometric, isFalse);
  });

  test('opening the camera does not lock, unless it takes too long', () async {
    final c = locked();
    c.unlockWithBiometrics();
    await c.keepUnlocked(() async => c.lockNow());
    expect(c.locked, isFalse);
    c.lockNow();
    expect(c.locked, isTrue);

    c.unlockWithBiometrics();
    await c.keepUnlocked(() async => c.lockNow(), limit: Duration.zero);
    expect(c.locked, isTrue);
  });

  test('the setting stays on this device', () {
    final c = locked();
    expect(c.exportJson(), contains('"biometric": false'));
  });
}
