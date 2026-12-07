import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Screens/consequences_screen.dart';
import 'package:you_and_me/Screens/rewards_screen.dart';
import 'package:you_and_me/Screens/tasks_screen.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/task_image_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

void main() {
  AppController couple({required bool asPet}) {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'pet', name: 'Luna', role: MemberRole.pet, species: 'puppy'),
    ]);
    c.settings.activeMemberId = asPet ? 'pet' : 'dom';
    return c;
  }

  Future<void> pump(WidgetTester tester, AppController c, Widget home) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
        home: home,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the master edits a reward and gives it any emoji', (tester) async {
    final c = couple(asPet: false);
    c.data.rewards
      ..clear()
      ..add(Reward(title: 'Paseo', cost: 5));
    await pump(tester, c, const RewardsScreen());

    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'O escribe cualquier otro'), '🍕🍕');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(c.data.rewards.single.emoji, '🍕', reason: 'only one symbol is kept');
    expect(find.text('🍕'), findsOneWidget);
  });

  testWidgets('the sub gets no edit buttons', (tester) async {
    final c = couple(asPet: true);
    c.data.rewards.add(Reward(title: 'Paseo', cost: 5));
    c.data.tasks.add(TaskItem(title: 'Agua', assigneeId: 'pet'));
    await pump(tester, c, const RewardsScreen());
    expect(find.byTooltip('Editar'), findsNothing);
    await pump(tester, c, const TasksScreen());
    expect(find.byTooltip('Editar'), findsNothing);
  });

  testWidgets('the master can edit a task from the today list', (tester) async {
    final c = couple(asPet: false);
    c.data.tasks.add(TaskItem(title: 'Agua', assigneeId: 'pet'));
    await pump(tester, c, const TasksScreen());
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Agua'), findsWidgets);
    expect(find.text('Guardar'), findsOneWidget);
  });

  test('changing an agreed consequence asks for agreement again', () {
    final c = couple(asPet: false);
    final cons = Consequence(title: 'Sin postre', penalty: 2, agreedBy: ['pet']);
    c.data.consequences.add(cons);

    expect(c.editConsequence(cons, title: 'Sin postre', description: '', penalty: 2, intensity: 1), isFalse);
    expect(cons.agreedBy, ['pet'], reason: 'nothing changed');

    expect(c.editConsequence(cons, title: 'Sin postre', description: '', penalty: 10, intensity: 1), isTrue);
    expect(cons.agreedBy, isEmpty);
    expect(c.applyConsequence(cons, 'pet'), ActionError.notAgreed);
  });

  testWidgets('the consequence list offers editing to the master', (tester) async {
    final c = couple(asPet: false);
    c.data.consequences.add(Consequence(title: 'Sin postre'));
    await pump(tester, c, const ConsequencesScreen());
    await tester.tap(find.byTooltip('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar consecuencia'), findsOneWidget);
  });
}
