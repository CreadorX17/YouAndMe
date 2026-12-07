import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Models/util.dart';
import 'package:you_and_me/Screens/tasks_screen.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/task_image_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

void main() {
  final now = DateTime.now();
  DateTime inDays(int n) => DateTime(now.year, now.month, now.day + n);

  test('next due day: once keeps its date, weekly looks ahead', () {
    final once = TaskItem(title: 'a', recurrence: 'once', dueDay: inDays(-3));
    expect(dayKey(once.nextDueDay(now)!), dayKey(inDays(-3)));
    final weekly = TaskItem(title: 'b', recurrence: 'weekly', weekdays: [inDays(4).weekday]);
    expect(dayKey(weekly.nextDueDay(now)!), dayKey(inDays(4)));
    expect(TaskItem(title: 'c', recurrence: 'weekly').nextDueDay(now), isNull);
  });

  Future<(AppController, Member)> pumpAll(WidgetTester tester, {required bool asPet, required List<TaskItem> Function(String) tasks}) async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    final dom = Member(name: 'Tay', role: MemberRole.handler, title: 'dominant');
    final pet = Member(name: 'Luna', role: MemberRole.pet, species: 'puppy');
    c.data.members.addAll([dom, pet]);
    c.settings.activeMemberId = asPet ? pet.id : dom.id;
    c.data.tasks.addAll(tasks(pet.id));
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: c),
        Provider<TaskImageService>.value(value: OfflineTaskImageService()),
      ],
      child: MaterialApp(
        theme: AppTheme.build(0xFFBDA8EE, Brightness.light),
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TasksScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();
    return (c, pet);
  }

  testWidgets('the pet sees the due date and can mark a task before it', (tester) async {
    final (c, _) = await pumpAll(tester, asPet: true, tasks: (id) => [
          TaskItem(title: 'Informe', description: 'Cuéntame tu semana', assigneeId: id, recurrence: 'once', dueDay: inDays(5), dueMinutes: 20 * 60, penalty: 3),
        ]);
    expect(find.text('Cuéntame tu semana'), findsOneWidget);
    expect(find.textContaining('Para el '), findsOneWidget);
    expect(find.textContaining('Hasta las '), findsOneWidget);

    await tester.tap(find.byTooltip('Marcar como hecha'));
    await tester.pumpAndSettle();
    final t = c.data.tasks.last;
    expect(t.completionOn(inDays(5)), isNotNull);
    c.processMissed(now: inDays(7));
    expect(t.missedOn(inDays(5)), isFalse, reason: 'done early is never penalised');
  });

  testWidgets('a one-off task that already expired cannot be marked', (tester) async {
    await pumpAll(tester, asPet: true, tasks: (id) => [
          TaskItem(title: 'Vieja', assigneeId: id, recurrence: 'once', dueDay: inDays(-2)),
        ]);
    expect(find.textContaining('Venció el '), findsOneWidget);
    expect(find.byTooltip('Marcar como hecha'), findsNothing);
  });

  testWidgets('the dom keeps the edit list, now with the time limit', (tester) async {
    await pumpAll(tester, asPet: false, tasks: (id) => [
          TaskItem(title: 'Agua', assigneeId: id, dueMinutes: 21 * 60),
        ]);
    expect(find.byIcon(Icons.edit_outlined), findsWidgets);
    expect(find.byTooltip('Marcar como hecha'), findsNothing);
    expect(find.textContaining('Hasta las '), findsOneWidget);
  });
}
