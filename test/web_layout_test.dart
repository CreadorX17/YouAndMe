import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Navigation/app_router.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/app.dart';

import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';

/// En pantalla ancha (web / PC) aparece la barra lateral con todos los módulos; en el móvil no.
void main() {
  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    final dom = Member(name: 'Tay', role: MemberRole.handler, title: 'dominant');
    final pet = Member(name: 'Luna', role: MemberRole.pet, species: 'puppy', petName: 'Lunita');
    c.data.members.addAll([dom, pet]);
    c.settings
      ..activeMemberId = dom.id
      ..onboarded = true
      ..dynamicName = 'Nuestra dinámica';
    c.addTask(TaskItem(title: 'Pasear', assigneeId: pet.id, points: 5));
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('wide screens show the sidebar on every screen without errors', (tester) async {
    await pump(tester, const Size(1440, 900));
    expect(find.text('Modules'), findsOneWidget);
    final broken = <String>[];
    for (final r in [Routes.home, Routes.tasks, Routes.train, Routes.summary, Routes.rewards, Routes.settings, Routes.diary, Routes.calendar]) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
      await tester.pumpAndSettle();
      final e = tester.takeException();
      if (e != null) broken.add('$r → ${e.toString().split('\n').first}');
      expect(find.text('Modules'), findsOneWidget, reason: r);
    }
    expect(broken, isEmpty);
  });

  testWidgets('phones do not get the sidebar', (tester) async {
    await pump(tester, const Size(390, 800));
    expect(find.text('Modules'), findsNothing);
  });
}
