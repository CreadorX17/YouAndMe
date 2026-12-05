import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Screens/task_tile.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/task_image_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/Widgets/task_image.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

/// Servicio de imágenes de pruebas: la dirección se resuelve cuando el test lo decide.
class _ControlledImages implements TaskImageService {
  final url = Completer<String>();
  @override
  Future<String> upload(String dynamicId, PickedImage image) async => '$dynamicId/x.jpg';
  @override
  Future<String> urlFor(String path) => url.future;
  @override
  Future<void> remove(String path) async {}
}

Future<AppController> _pump(WidgetTester tester, TaskImageService images, TaskItem task) async {
  SharedPreferences.setMockInitialValues({});
  final c = AppController(StorageService(), initial: AppData.seeded());
  final pet = Member(name: 'Pup', role: MemberRole.pet);
  c.data.members.add(pet);
  c.settings
    ..activeMemberId = pet.id
    ..onboarded = true;
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: c),
      Provider<TaskImageService>.value(value: images),
    ],
    child: MaterialApp(
      theme: AppTheme.build(0xFFBDA8EE, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: Scaffold(body: TaskTile(task: task, day: DateTime.now())),
    ),
  ));
  return c;
}

void main() {
  test('the image path of a task survives saving and loading', () {
    final t = TaskItem(title: 'Foto', imagePath: 'dyn/abc.jpg');
    expect(TaskItem.fromJson(t.toJson()).imagePath, 'dyn/abc.jpg');
    expect(TaskItem.fromJson(TaskItem(title: 'Sin foto').toJson()).imagePath, '');
  });

  testWidgets('a task without image shows no thumbnail', (tester) async {
    await _pump(tester, _ControlledImages(), TaskItem(title: 'Pasear'));
    expect(find.byType(TaskImageView), findsNothing);
  });

  testWidgets('the thumbnail shows progress while it loads', (tester) async {
    await _pump(tester, _ControlledImages(), TaskItem(title: 'Pasear', imagePath: 'd/a.jpg'));
    expect(find.byType(TaskImageView), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('a failed thumbnail offers a retry', (tester) async {
    final images = _ControlledImages();
    await _pump(tester, images, TaskItem(title: 'Pasear', imagePath: 'd/a.jpg'));
    images.url.completeError(TaskImageException(TaskImageFailure.offline));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    expect(find.bySemanticsLabel('No se pudo cargar la imagen. Toca para reintentar.'), findsOneWidget);
  });

  testWidgets('marking a task done offers Undo, and undoing clears the completion', (tester) async {
    final t = TaskItem(title: 'Pasear', assigneeId: 'x', points: 4);
    final c = await _pump(tester, _ControlledImages(), t);
    c.data.tasks.add(t);
    await tester.tap(find.byIcon(Icons.check_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Deshacer'), findsOneWidget);
    expect(t.completions, hasLength(1));
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(t.completions, isEmpty);
  });
}
