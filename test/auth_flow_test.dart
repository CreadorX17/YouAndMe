import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Services/auth_service.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/app.dart';

import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';

Future<(AppController, FakeAuthService)> boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final c = AppController(StorageService());
  await c.load();
  final fake = FakeAuthService();
  await tester.pumpWidget(YouAndMeApp(controller: c, auth: AuthController(fake), dynamics: FakeDynamicsService(), sync: syncFor(c)));
  await tester.pumpAndSettle();
  return (c, fake);
}

void main() {
  testWidgets('signed out users only see the sign-in screen', (tester) async {
    await boot(tester);
    expect(find.text('Sign in to YouAndMe'), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('signing in moves on to the setup', (tester) async {
    final (_, fake) = await boot(tester);
    await tester.enterText(find.byType(TextField).at(0), 'me@test.invalid');
    await tester.enterText(find.byType(TextField).at(1), 'longpassword');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(fake.calls, ['signIn:me@test.invalid']);
    expect(find.text('Welcome to YouAndMe'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget); // setup start button
  });

  testWidgets('wrong credentials show an error and stay on the screen', (tester) async {
    final (_, fake) = await boot(tester);
    fake.failNext = AuthFailure.invalidCredentials;
    await tester.enterText(find.byType(TextField).at(0), 'me@test.invalid');
    await tester.enterText(find.byType(TextField).at(1), 'longpassword');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Sign in to YouAndMe'), findsOneWidget);
  });

  testWidgets('creating an account needs the age confirmation and a long password', (tester) async {
    final (_, fake) = await boot(tester);
    await tester.tap(find.text('Create account').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'me@test.invalid');
    await tester.enterText(find.byType(TextField).at(1), 'short');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('The password needs at least 8 characters.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'longpassword');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('You must be 18 or older.'), findsOneWidget);
    expect(fake.calls, isEmpty);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(fake.calls, ['signUp:me@test.invalid']);
    expect(find.text('Check your email and confirm the account to sign in.'), findsOneWidget);
  });

  testWidgets('Google button signs in', (tester) async {
    final (_, fake) = await boot(tester);
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(fake.calls, ['google']);
  });
}
