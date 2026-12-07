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
      c.addScene(Scene(title: 'Tarde de juegos con una escena de nombre bastante largo', participants: [dom.id, pet.id], plan: 'Plan ' * 20));
      c.addRule(Rule(title: 'Norma sobre los horarios de la tarde', text: 'Un texto de norma bastante largo ' * 6));
      c.addGear(GearItem(name: 'Correa de cuero con nombre largo', type: 'leash', ownerId: pet.id, favorite: true));
      c.addTask(TaskItem(title: 'Orden con plazo y un título bastante largo', description: 'Una descripción larga de la orden para ver que se parte bien ' * 3, assigneeId: pet.id, penalty: 2, dueMinutes: 20 * 60, requiresPhoto: true));
      c.addCommand(Command(name: 'Sentado', cue: 'Una pista más larga de lo normal', points: 2));
      c.logTraining(c.data.commands.first, pet.id, 2);
      c.sendMessage('Un mensaje de chat bastante largo para comprobar que se parte en varias líneas ' * 3);
      c.addConsentItem(ConsentItem(label: 'Un tema de consentimiento con un nombre largo', category: 'General'));
      c.addConsequence(Consequence(title: 'Una consecuencia pactada de nombre largo', penalty: 3));
      c.addScene(Scene(title: 'Pasada', status: 'done', rating: 4, log: 'Salió muy bien', date: DateTime.now().subtract(const Duration(days: 3))));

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
        Routes.gear, Routes.scenes, Routes.calendar, Routes.checkin, Routes.chat,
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

  Future<void> phone(WidgetTester tester, double scale) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    SharedPreferences.setMockInitialValues({});
  }

  testWidgets('sign in, sign up and setup fit at text scale 2.0', (tester) async {
    await phone(tester, 2.0);
    final c = AppController(StorageService());
    await c.load();
    final auth = AuthController(FakeAuthService(false));
    await tester.pumpWidget(YouAndMeApp(controller: c, auth: auth, dynamics: FakeDynamicsService(), sync: syncFor(c)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // inicio de sesión
    await tester.scrollUntilVisible(find.text('Create account'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // registro
  });

  testWidgets('setup fits at text scale 2.0, creating and joining', (tester) async {
    await phone(tester, 2.0);
    final c = AppController(StorageService());
    await c.load();
    await tester.pumpWidget(YouAndMeApp(
        controller: c, auth: AuthController(FakeAuthService(true)), dynamics: FakeDynamicsService(), sync: syncFor(c)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Join with a code'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Join with a code'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the task form sheet fits at text scale 2.0', (tester) async {
    await phone(tester, 2.0);
    final c = AppController(StorageService(), initial: AppData.seeded());
    final dom = Member(name: 'Tay', role: MemberRole.handler);
    final pet = Member(name: 'Luna', role: MemberRole.pet);
    c.data.members.addAll([dom, pet]);
    c.settings
      ..activeMemberId = dom.id
      ..onboarded = true;
    c.addTask(TaskItem(title: 'Pasear', assigneeId: pet.id));
    await tester.pumpWidget(YouAndMeApp(
        controller: c, auth: AuthController(FakeAuthService(true)), dynamics: FakeDynamicsService(), sync: syncFor(c)));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.tasks);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Tab).at(1)); // «Todas»: ahí se editan
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget); // la hoja de edición de verdad se abrió
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // también los botones del final (Eliminar, Cancelar, Guardar)
  });
}
