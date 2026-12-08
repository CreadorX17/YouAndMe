import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Controllers/auth_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Services/home_widgets.dart';
import 'package:you_and_me/Screens/widgets_screen.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/app.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

import 'fake_auth.dart';
import 'fake_dynamics.dart';
import 'fake_sync_remote.dart';

class FakeWidgets implements HomeWidgets {
  Map<String, String> shown = const {};
  String? launch;
  final pinned = <String>[];
  void Function(String route)? open;

  @override
  bool get available => true;
  @override
  Future<void> update(Map<String, String> data) async => shown = data;
  @override
  Future<bool> pin(String id) async {
    pinned.add(id);
    return true;
  }

  @override
  Future<String?> takeLaunch() async => launch;
  @override
  set onOpen(void Function(String route)? handler) => open = handler;
}

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final now = DateTime(2026, 12, 8, 10);

  AppController couple({String active = 'sub'}) {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'sub', name: 'Luna', role: MemberRole.pet),
    ]);
    c.data.tasks
      ..clear()
      ..add(TaskItem(title: 'Informe secreto', assigneeId: 'sub', dueMinutes: 18 * 60))
      ..add(TaskItem(title: 'Agua', assigneeId: 'sub'));
    c.data.rewards
      ..clear()
      ..add(Reward(title: 'Paseo', cost: 20));
    c.data.checkIns.add(CheckIn(memberId: 'sub', mood: 4, energy: 2, note: 'Nota privada', at: now));
    c.data.scenes.add(Scene(title: 'Noche especial', date: DateTime(2026, 12, 11)));
    c.settings
      ..activeMemberId = active
      ..onboarded = true;
    return c;
  }

  test('by default no names, titles or notes reach the home screen', () {
    for (final who in ['sub', 'dom']) {
      final all = widgetData(couple(active: who), es, signedIn: true, now: now).values.join(' | ');
      for (final secret in ['Informe secreto', 'Agua', 'Paseo', 'Nota privada', 'Noche especial', 'Luna', 'Tay']) {
        expect(all.contains(secret), isFalse, reason: '$secret as $who');
      }
    }
  });

  test('each widget gets its content, with details only if asked', () {
    final c = couple();
    var d = widgetData(c, es, signedIn: true, now: now);
    expect(d['tasks_value'], 'Pendientes: 2');
    expect(d['tasks_detail'], 'Hasta las 18:00');
    expect(d['next_deadline'], '${DateTime(2026, 12, 8, 18).millisecondsSinceEpoch}');
    expect(d['progress_value'], '0 / 2');
    expect(d['reward_progress'], '0');
    expect(d['review_detail'], 'Solo para quien guía');
    expect(d['subMood_detail'], 'Solo para quien guía');
    expect(int.parse(d['countdown_epochDay']!) - DateTime.utc(2026, 12, 8).millisecondsSinceEpoch ~/ 86400000, 3);

    c.setWidgetDetails(true);
    d = widgetData(c, es, signedIn: true, now: now);
    expect(d['tasks_detail'], '• Informe secreto · 18:00\n• Agua');
    expect(d['next_value'], 'Informe secreto');
    expect(d['countdown_detail'], 'Noche especial');
  });

  test('the master sees the sub mood and what waits for review', () {
    final c = couple(active: 'dom');
    final d = widgetData(c, es, signedIn: true, now: now);
    expect(d['subMood_value'], '🙂');
    expect(d['subMood_detail'], 'Energía 2/5 · 08/12 10:00');
    expect(d['review_value'], '0');
  });

  test('signed out, nothing of the couple stays on the home screen', () {
    final d = widgetData(couple(), es, signedIn: false, now: now);
    expect(d['tasks_value'], '');
    expect(d['tasks_detail'], 'Abre YouAndMe');
    expect(d['subMood_value'], '');
  });

  test('only known screens can be opened from outside', () {
    expect(isWidgetRoute('/checkin?mood=2'), isTrue);
    expect(isWidgetRoute('/tasks'), isTrue);
    expect(isWidgetRoute('/settings'), isFalse);
    expect(isWidgetRoute('/auth'), isFalse);
  });

  testWidgets('tapping a face opens the check-in with that mood', (tester) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = couple()..settings.locale = 'es';
    final widgets = FakeWidgets()..launch = '/checkin?mood=2';
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
      homeWidgets: widgets,
    ));
    await tester.pumpAndSettle();

    expect(widgets.shown['tasks_title'], 'Tareas');
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.ensureVisible(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(c.checkInsOf('sub').first.mood, 2);
  });

  testWidgets('the previews fit a narrow phone with very large text', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final details in [false, true]) {
      final c = couple()..setWidgetDetails(details);
      await tester.pumpWidget(ChangeNotifierProvider<AppController>.value(
        value: c,
        child: MaterialApp(
          theme: AppTheme.build(c.settings.seed, Brightness.light),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WidgetsScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      for (var i = 0; i < 20; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      expect(find.byTooltip('Añadir Cuenta atrás'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('"More" offers the widgets and adds the chosen one', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = couple()..settings.locale = 'es';
    final widgets = FakeWidgets();
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
      homeWidgets: widgets,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Más'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Widgets'));
    await tester.pumpAndSettle();
    // vista previa sin nombres hasta que se piden
    expect(find.textContaining('Preparar el desayuno'), findsNothing);
    await tester.tap(find.byTooltip('Añadir Tareas'));
    await tester.pumpAndSettle();
    expect(widgets.pinned, ['tasks']);

    await tester.tap(find.text('Mostrar nombres y notas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Preparar el desayuno'), findsWidgets);
  });
}
