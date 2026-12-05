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

/// Recorre las pantallas en un móvil pequeño con el texto muy grande: nada debe desbordarse.
void main() {
  for (final scale in [1.5, 2.0]) {
    testWidgets('no screen overflows at text scale $scale on a small phone', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      SharedPreferences.setMockInitialValues({});
      final c = AppController(StorageService(), initial: AppData.seeded());
      final dom = Member(name: 'Tay', role: MemberRole.handler, title: 'dominant');
      final pet = Member(name: 'Luna', role: MemberRole.pet, species: 'puppy', petName: 'Lunita');
      c.data.members.addAll([dom, pet]);
      c.settings
        ..activeMemberId = dom.id
        ..onboarded = true
        ..dynamicName = 'Nuestra dinámica';
      c.addTask(TaskItem(title: 'Pasear a Luna por el parque antes de cenar', assigneeId: pet.id, points: 5, penalty: 2));
      c.addTask(TaskItem(title: 'Ordenar', assigneeId: pet.id, recurrence: 'monthly', monthDay: 3, extra: true));
      c.addReward(Reward(title: 'Una película elegida por ti', cost: 10));
      c.addLedger(pet.id, 12, 'Buen trabajo con la correa');
      c.addJournal(JournalEntry(authorId: dom.id, title: 'Primera nota', text: 'Un texto largo ' * 12, shared: true));
      c.addCheckIn(CheckIn(memberId: pet.id, mood: 4));

      await tester.pumpWidget(YouAndMeApp(
        controller: c,
        auth: AuthController(FakeAuthService(true)),
        dynamics: FakeDynamicsService(),
        sync: syncFor(c),
      ));
      await tester.pumpAndSettle();

      final routes = [
        Routes.home, Routes.tasks, Routes.train, Routes.more, Routes.summary, Routes.rewards, Routes.settings,
        Routes.safety, Routes.profiles, Routes.diary, Routes.consent, Routes.rules, Routes.consequences,
        Routes.gear, Routes.scenes, Routes.calendar, Routes.checkin,
      ];
      final broken = <String>[];
      for (final r in routes) {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
        await tester.pumpAndSettle();
        final e = tester.takeException();
        if (e != null) broken.add('$r → ${e.toString().split('\n').first}');
      }
      expect(broken, isEmpty);
    });
  }
}
