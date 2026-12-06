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
  Future<AppController> openChat(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(StorageService(), initial: AppData.seeded());
    final dom = Member(name: 'Tay', role: MemberRole.handler, title: 'dominant');
    final pet = Member(name: 'Luna', role: MemberRole.pet, species: 'puppy', petName: 'Lunita');
    c.data.members.addAll([dom, pet]);
    c.settings
      ..activeMemberId = dom.id
      ..onboarded = true;
    c.data.messages.add(ChatMessage(authorId: pet.id, text: 'Buenos días', at: DateTime.now().subtract(const Duration(minutes: 5))));
    await tester.pumpWidget(YouAndMeApp(
      controller: c,
      auth: AuthController(FakeAuthService(true)),
      dynamics: FakeDynamicsService(),
      sync: syncFor(c),
    ));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.chat);
    await tester.pumpAndSettle();
    return c;
  }

  testWidgets('shows the history, marks it read and sends a new message', (tester) async {
    final c = await openChat(tester);
    expect(find.text('Buenos días'), findsOneWidget);
    expect(find.text('Lunita'), findsOneWidget, reason: 'name of the other person above their message');
    expect(c.unreadMessages, 0, reason: 'opening the chat marks the messages as read');

    await tester.enterText(find.byType(TextField), '  Hola, pequeña  ');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Hola, pequeña'), findsOneWidget);
    expect(c.chat.last.text, 'Hola, pequeña');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('an empty message is not sent', (tester) async {
    final c = await openChat(tester);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(c.chat, hasLength(1));
  });

  testWidgets('long press deletes only my own messages, after confirming', (tester) async {
    final c = await openChat(tester);
    await tester.enterText(find.byType(TextField), 'Mío');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Buenos días'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing, reason: 'someone else message cannot be deleted');

    await tester.longPress(find.text('Mío'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')));
    await tester.pumpAndSettle();
    expect(c.chat.map((m) => m.text), ['Buenos días']);
  });

  testWidgets('the chat stays usable during a red pause', (tester) async {
    final c = await openChat(tester);
    c.setPause('red');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '¿Estás bien?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(c.chat.last.text, '¿Estás bien?');
  });
}
