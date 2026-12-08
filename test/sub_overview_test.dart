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

void main() {
  Future<void> open(WidgetTester tester, {required bool asSub}) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'sub', name: 'Luna', role: MemberRole.pet),
    ]);
    c.data.checkIns.add(CheckIn(memberId: 'sub', mood: 2, headspace: 'low', note: 'Día pesado'));
    c.settings
      ..activeMemberId = asSub ? 'sub' : 'dom'
      ..locale = 'es'
      ..onboarded = true;
    await tester.pumpWidget(
        YouAndMeApp(controller: c, auth: AuthController(FakeAuthService(true)), dynamics: FakeDynamicsService(), sync: syncFor(c)));
    await tester.pumpAndSettle();
  }

  testWidgets('the master sees how the sub is doing, their check-ins and stats', (tester) async {
    await open(tester, asSub: false);
    expect(find.text('Cómo está Luna'), findsOneWidget);
    expect(find.textContaining('Día pesado'), findsOneWidget);

    await tester.tap(find.text('Ver check-ins'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Día pesado'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing, reason: 'nobody checks in for someone else');
    await tester.tap(find.text('Míos'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.textContaining('Día pesado'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver estadísticas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Luna'), findsWidgets);
  });

  testWidgets('the sub is told the check-ins are visible and gets no overview card', (tester) async {
    await open(tester, asSub: true);
    expect(find.text('Ver estadísticas'), findsNothing);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.checkin);
    await tester.pumpAndSettle();
    expect(find.text('Quien te guía puede ver tus check-ins.'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
  });
}
