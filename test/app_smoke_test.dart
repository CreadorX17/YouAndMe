import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/app.dart';

import 'fake_auth.dart';

void main() {
  testWidgets('first run shows setup and completing it opens home', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(YouAndMeApp(controller: c, auth: AuthController(FakeAuthService(true))));
    await tester.pumpAndSettle();
    expect(find.byType(FilledButton), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.needsSetup, isFalse);
    expect(find.byType(NavigationRail), findsOneWidget);
  });

  testWidgets('setup stores the chosen dom title and pet kind', (tester) async {
    tester.view.physicalSize = const Size(900, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(YouAndMeApp(controller: c, auth: AuthController(FakeAuthService(true))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daddy'));
    await tester.pump();
    await tester.tap(find.text('Pet'));
    await tester.pump();
    await tester.tap(find.text('Bunny'));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(c.members[0].title, 'daddy');
    expect(c.members[0].isHandlerLike, isTrue);
    expect(c.members[1].species, 'bunny');
    expect(c.members[1].isPetLike, isTrue);
  });
}
