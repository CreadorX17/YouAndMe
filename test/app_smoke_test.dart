import 'package:you_and_me/Services/auth_service.dart';
import 'package:you_and_me/Services/dynamics_service.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/app.dart';

import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';

void main() {
  testWidgets('first run shows setup and completing it opens home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(
      YouAndMeApp(
        controller: c,
        auth: AuthController(FakeAuthService(true)),
        dynamics: FakeDynamicsService(),
        sync: syncFor(c),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FilledButton), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.needsSetup, isFalse);
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  Future<AppController> openSetup(
    WidgetTester tester, [
    FakeDynamicsService? fake,
  ]) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(
      YouAndMeApp(
        controller: c,
        auth: AuthController(FakeAuthService(true)),
        dynamics: fake ?? FakeDynamicsService(),
        sync: syncFor(c),
      ),
    );
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('setup stores the chosen dom title', (tester) async {
    final c = await openSetup(tester);
    expect(find.text('Your partner'), findsNothing);
    await tester.tap(find.text('Daddy'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.members, hasLength(1));
    expect(c.members[0].title, 'daddy');
    expect(c.members[0].isHandlerLike, isTrue);
  });

  testWidgets('setup stores the chosen pet kind', (tester) async {
    final c = await openSetup(tester);
    await tester.tap(find.text('Sub'));
    await tester.pump();
    await tester.tap(find.text('Pet'));
    await tester.pump();
    await tester.tap(find.text('Bunny'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.members, hasLength(1));
    expect(c.members[0].species, 'bunny');
    expect(c.members[0].isPetLike, isTrue);
  });

  testWidgets('creating the dynamic links this account to it', (tester) async {
    final fake = FakeDynamicsService();
    final c = await openSetup(tester, fake);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(fake.calls.where((c) => c != 'mine').single, startsWith('create:'));
    expect(fake.calls.where((c) => c != 'mine').single, endsWith(':handler'));
    expect(c.settings.dynamicId, 'dyn-1');
  });

  testWidgets('joining with a code uses the dynamic name from the server', (
    tester,
  ) async {
    final fake = FakeDynamicsService()..joinedName = 'Nuestra manada';
    final c = await openSetup(tester, fake);
    await tester.tap(find.text('Join with a code'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Invite code'),
      'abcd1234',
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(fake.calls.where((c) => c != 'mine').single, 'redeem:abcd1234');
    expect(c.settings.dynamicId, 'dyn-1');
    expect(c.settings.dynamicName, 'Nuestra manada');
    expect(c.members, hasLength(1));
  });

  testWidgets('an invalid code shows an error and stays on setup', (
    tester,
  ) async {
    final fake = FakeDynamicsService()
      ..failNext = DynamicsFailure.invalidInvite;
    final c = await openSetup(tester, fake);
    await tester.tap(find.text('Join with a code'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Invite code'),
      'WRONG',
    );
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('not valid or has expired'), findsOneWidget);
    expect(c.needsSetup, isTrue);
  });

  testWidgets('an empty code asks for it without calling the server', (
    tester,
  ) async {
    final fake = FakeDynamicsService();
    await openSetup(tester, fake);
    await tester.tap(find.text('Join with a code'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Enter the invite code.'), findsOneWidget);
    expect(fake.calls.where((c) => c != 'mine'), isEmpty);
  });

  testWidgets('settings can create an invite code once linked', (tester) async {
    final fake = FakeDynamicsService();
    await openSetup(tester, fake);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(NavigationRail));
    GoRouter.of(ctx).go('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invite your partner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create code'));
    await tester.pumpAndSettle();
    expect(find.text('ABCD1234'), findsOneWidget);
    expect(fake.calls.last, 'invite:dyn-1:pet');
  });

  testWidgets('settings can switch to the pixel font', (tester) async {
    final c = await openSetup(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavigationRail))).go('/settings');
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.byType(Scaffold).last)).textTheme.bodyMedium?.fontFamily, isNot('PkmnPixel'));
    await tester.scrollUntilVisible(find.text('Pixel (retro)'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Pixel (retro)'));
    await tester.pumpAndSettle();
    expect(c.settings.fontStyle, 'pixel');
    expect(Theme.of(tester.element(find.byType(Scaffold).last)).textTheme.bodyMedium?.fontFamily, 'PkmnPixel');
  });

  testWidgets('an account that already has a dynamic can restore it', (tester) async {
    final fake = FakeDynamicsService()..existing = const LinkedDynamic('dyn-9', 'Nuestra manada', 'm1', 'handler');
    final c = await openSetup(tester, fake);
    expect(find.text('You already have the dynamic "Nuestra manada"'), findsOneWidget);
    await tester.tap(find.text('Restore my dynamic'));
    await tester.pumpAndSettle();
    expect(c.needsSetup, isFalse);
    expect(c.settings.dynamicId, 'dyn-9');
    expect(c.settings.activeMemberId, 'm1');
  });

  testWidgets('without an existing dynamic there is no restore card', (tester) async {
    await openSetup(tester);
    expect(find.text('Restore my dynamic'), findsNothing);
  });

  testWidgets('deleting the account needs the typed email and wipes this device', (tester) async {
    final auth = FakeAuthService(true);
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(auth),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.needsSetup, isFalse);
    GoRouter.of(tester.element(find.byType(NavigationRail))).go('/settings');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Delete my account'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();

    FilledButton button() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Delete forever'));
    expect(button().onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'otro@test.invalid');
    await tester.pump();
    expect(button().onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'ME@test.invalid');
    await tester.pump();
    expect(button().onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pumpAndSettle();

    expect(auth.calls, contains('delete'));
    expect(c.needsSetup, isTrue);
    expect(find.text('Sign in to YouAndMe'), findsOneWidget);
  });

  testWidgets('a failed account deletion keeps the data', (tester) async {
    final auth = FakeAuthService(true)..failNext = AuthFailure.network;
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(auth),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavigationRail))).go('/settings');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Delete my account'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'me@test.invalid');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete forever'));
    await tester.pumpAndSettle();
    expect(c.needsSetup, isFalse);
    expect(find.text("Can't reach the server. Try again."), findsOneWidget);
  });
}
