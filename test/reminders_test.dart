import 'package:flutter/material.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/app.dart';
import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Models/util.dart';
import 'package:you_and_me/Services/reminders.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

class FakeReminders implements ReminderScheduler {
  FakeReminders({this.allowed = true});
  final bool allowed;
  int asked = 0;
  List<Reminder> last = const [];

  @override
  bool get available => true;
  @override
  Future<bool> permission({required bool ask}) async {
    if (ask) asked++;
    return allowed;
  }

  @override
  Future<void> schedule(List<Reminder> items, String channelName) async => last = items;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final es = lookupAppLocalizations(const Locale('es'));
  final now = DateTime(2026, 12, 8, 10); // martes

  AppController sub({bool on = true, bool details = false}) {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'sub', name: 'Luna', role: MemberRole.pet),
    ]);
    c.data.tasks
      ..clear()
      ..add(TaskItem(title: 'Informe secreto', assigneeId: 'sub', dueMinutes: 18 * 60))
      ..add(TaskItem(title: 'Agua', assigneeId: 'sub'))
      ..add(TaskItem(title: 'Ajena', assigneeId: 'dom', dueMinutes: 18 * 60));
    c.settings
      ..activeMemberId = 'sub'
      ..onboarded = true
      ..remindTasks = on
      ..widgetDetails = details;
    return c;
  }

  test('off by default: nothing is scheduled', () {
    expect(upcomingReminders(sub(on: false), es, now: now), isEmpty);
  });

  test('one hour before the deadline and a summary at 9:00, only for my tasks', () {
    final items = upcomingReminders(sub(), es, now: now, days: 1);
    expect(items.map((r) => r.at), [DateTime(2026, 12, 8, 17)]); // el resumen de las 9:00 ya pasó
    expect(items.single.body, 'Una tarea vence en 1 hora.');

    final next = upcomingReminders(sub(), es, now: now, days: 2);
    expect(next.map((r) => r.at), [DateTime(2026, 12, 8, 17), DateTime(2026, 12, 9, 9), DateTime(2026, 12, 9, 17)]);
    expect(next[1].body, 'Hoy tienes 2 tareas pendientes.');
  });

  test('names reach the notification only with details on', () {
    final hidden = upcomingReminders(sub(), es, now: now, days: 2).map((r) => '${r.title} ${r.body}').join();
    expect(hidden.contains('Informe'), isFalse);
    final shown = upcomingReminders(sub(details: true), es, now: now, days: 1).single;
    expect(shown.body, '«Informe secreto» vence a las 18:00.');
  });

  test('the choices of the person change what is scheduled', () {
    final c = sub();
    c.settings
      ..remindBeforeMinutes = 30
      ..remindDaily = false;
    final items = upcomingReminders(c, es, now: now, days: 1);
    expect(items.map((r) => r.at), [DateTime(2026, 12, 8, 17, 30)]);
    expect(items.single.body, 'Una tarea vence en 30 minutos.');

    c.settings
      ..remindBefore = false
      ..remindDaily = true
      ..remindDailyMinutes = 20 * 60;
    expect(upcomingReminders(c, es, now: now, days: 1).map((r) => r.at), [DateTime(2026, 12, 8, 20)]);
  });

  test('finished tasks and a paused game send nothing', () {
    final c = sub();
    c.settings.remindDaily = false;
    final task = c.data.tasks.first;
    task.completions.add(Completion(day: dayKey(now), status: 'approved'));
    expect(upcomingReminders(c, es, now: now, days: 1), isEmpty);

    final paused = sub()..settings.remindDaily = false;
    paused.settings.pause = PauseState(level: 'red', at: now);
    expect(upcomingReminders(paused, es, now: now, days: 1), isEmpty);
  });

  Future<void> openSettings(WidgetTester tester, AppController c, FakeReminders fake) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    c.settings.locale = 'es';
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
      reminders: fake,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes y seguridad'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Recordatorios de tareas'), 300, scrollable: find.byType(Scrollable).first);
  }

  testWidgets('turning reminders on asks permission, then shows the choices and schedules', (tester) async {
    final c = sub(on: false);
    final fake = FakeReminders();
    await openSettings(tester, c, fake);
    expect(fake.last, isEmpty);

    await tester.tap(find.text('Recordatorios de tareas'));
    await tester.pumpAndSettle();
    expect(fake.asked, 1);
    expect(c.settings.remindTasks, isTrue);
    expect(find.text('Antes de la hora límite'), findsOneWidget);
    expect(find.text('Resumen del día'), findsOneWidget);
    expect(fake.last, isNotEmpty);

    await tester.tap(find.text('30 minutos'));
    await tester.pumpAndSettle();
    expect(c.settings.remindBeforeMinutes, 30);
  });

  testWidgets('without permission the reminders stay off', (tester) async {
    final c = sub(on: false);
    await openSettings(tester, c, FakeReminders(allowed: false));
    await tester.tap(find.text('Recordatorios de tareas'));
    await tester.pumpAndSettle();
    expect(c.settings.remindTasks, isFalse);
    expect(find.text('Activa los avisos de YouAndMe en los ajustes del móvil.'), findsOneWidget);
  });
}
