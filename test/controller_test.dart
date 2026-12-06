import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Models/util.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Widgets/app_scope.dart';

AppController build() {
  final c = AppController(StorageService(), initial: AppData.seeded());
  final handler = Member(name: 'Dom', role: MemberRole.handler);
  final pet = Member(name: 'Pup', role: MemberRole.pet);
  c.data.members.addAll([handler, pet]);
  c.settings.activeMemberId = handler.id;
  c.settings.onboarded = true;
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppController c;
  late Member pet;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    c = build();
    pet = c.members.last;
  });

  test('completing a task awards points', () {
    final t = TaskItem(title: 'Walk', assigneeId: pet.id, points: 5);
    c.addTask(t);
    expect(c.completeTask(t), isNull);
    expect(c.balance(pet.id), 5);
  });

  test('task needing approval pays only after review', () {
    final t = TaskItem(title: 'Photo', assigneeId: pet.id, points: 3, requiresApproval: true);
    c.addTask(t);
    c.completeTask(t);
    expect(c.balance(pet.id), 0);
    c.reviewCompletion(t, t.completions.first, true);
    expect(c.balance(pet.id), 3);
  });

  test('pet can only propose tasks, without penalty', () {
    c.setActiveMember(pet.id);
    final t = TaskItem(title: 'Idea', assigneeId: pet.id, penalty: 9);
    c.addTask(t);
    expect(t.proposed, isTrue);
    expect(t.penalty, 0);
    expect(t.isDueOn(DateTime.now()), isFalse);
  });

  test('missed mandatory task is penalized once', () {
    final t = TaskItem(
        title: 'Bed', assigneeId: pet.id, points: 2, penalty: 4, createdAt: DateTime.now().subtract(const Duration(days: 5)));
    c.data.tasks.add(t);
    c.settings.lastPenaltyDay = dayKey(DateTime.now().subtract(const Duration(days: 2)));
    c.processMissed();
    expect(c.balance(pet.id), -8);
    c.processMissed();
    expect(c.balance(pet.id), -8);
  });

  test('paused days are forgiven', () {
    final t = TaskItem(
        title: 'Bed', assigneeId: pet.id, penalty: 4, createdAt: DateTime.now().subtract(const Duration(days: 5)));
    c.data.tasks.add(t);
    c.settings.lastPenaltyDay = dayKey(DateTime.now().subtract(const Duration(days: 2)));
    c.setPause('yellow');
    c.processMissed();
    expect(c.balance(pet.id), 0);
  });

  test('extra tasks never penalize', () {
    final t = TaskItem(
        title: 'Trick', assigneeId: pet.id, extra: true, penalty: 4, createdAt: DateTime.now().subtract(const Duration(days: 5)));
    c.data.tasks.add(t);
    c.settings.lastPenaltyDay = dayKey(DateTime.now().subtract(const Duration(days: 2)));
    c.processMissed();
    expect(c.balance(pet.id), 0);
  });

  test('red pause blocks completing and redeeming', () {
    final t = TaskItem(title: 'x', assigneeId: pet.id);
    c.addTask(t);
    c.setPause('red');
    expect(c.completeTask(t), ActionError.pausedRed);
  });

  test('redeem needs enough points', () {
    final r = Reward(title: 'Treat', cost: 5);
    expect(c.redeem(pet.id, r), ActionError.insufficient);
    c.addLedger(pet.id, 10, 'gift');
    expect(c.redeem(pet.id, r), isNull);
    expect(c.balance(pet.id), 5);
  });

  test('forgive refunds the penalty', () {
    final t = TaskItem(
        title: 'Bed', assigneeId: pet.id, penalty: 4, createdAt: DateTime.now().subtract(const Duration(days: 5)));
    c.data.tasks.add(t);
    c.settings.lastPenaltyDay = dayKey(DateTime.now().subtract(const Duration(days: 1)));
    c.processMissed();
    expect(c.balance(pet.id), -4);
    c.forgive(t, t.completions.first);
    expect(c.balance(pet.id), 0);
  });

  test('export never includes the PIN', () {
    c.setPin('1234');
    expect(c.exportJson().contains(c.settings.pinHash!), isFalse);
    expect(c.tryUnlock('0000'), isFalse);
    expect(c.tryUnlock('1234'), isTrue);
  });

  test('only the author edits a note; unsharing replaces it with a private copy', () {
    c.setActiveMember(pet.id);
    final e = JournalEntry(authorId: pet.id, title: 'a', text: 'x');
    c.addJournal(e);
    c.editJournal(e, title: 'b', text: 'y', shared: true);
    expect((e.title, e.text, e.shared), ('b', 'y', true));
    expect(c.journalFor(c.members.first.id).map((x) => x.title), ['b']);

    c.editJournal(e, title: 'b', text: 'z', shared: false);
    final mine = c.data.journal.single;
    expect((mine.title, mine.text, mine.shared), ('b', 'z', false));
    expect(mine.id, isNot(e.id)); // el borrado de la compartida viaja como tumba
    expect(c.journalFor(c.members.first.id), isEmpty);

    c.setActiveMember(c.members.first.id);
    c.editJournal(mine, title: 'hack', text: 'hack');
    expect(mine.title, 'b');
  });

  test('recurrence: daily, weekly, monthly and once are due on the right days', () {
    final daily = TaskItem(title: 'd', recurrence: 'daily');
    final weekly = TaskItem(title: 'w', recurrence: 'weekly', weekdays: [1, 4]);
    final monthly = TaskItem(title: 'm', recurrence: 'monthly', monthDay: 31);
    final once = TaskItem(title: 'o', recurrence: 'once', dueDay: DateTime(2027, 3, 9));
    expect(daily.isDueOn(DateTime(2027, 3, 10)), true);
    expect(weekly.isDueOn(DateTime(2027, 3, 8)), true); // lunes
    expect(weekly.isDueOn(DateTime(2027, 3, 9)), false);
    expect(monthly.isDueOn(DateTime(2027, 3, 31)), true);
    expect(monthly.isDueOn(DateTime(2027, 4, 30)), true); // abril no tiene 31
    expect(monthly.isDueOn(DateTime(2027, 4, 29)), false);
    expect(monthly.isDueOn(DateTime(2028, 2, 29)), true); // bisiesto
    expect(once.isDueOn(DateTime(2027, 3, 9)), true);
    expect(once.isDueOn(DateTime(2027, 3, 10)), false);
    expect(TaskItem.fromJson(monthly.toJson()).monthDay, 31);
  });

  test('mood of a day is the average of the check-ins of that day', () {
    final day = DateTime(2027, 3, 9, 10);
    expect(c.moodOnDay(pet.id, day), isNull);
    c.addCheckIn(CheckIn(memberId: pet.id, mood: 1, at: day));
    c.addCheckIn(CheckIn(memberId: pet.id, mood: 4, at: day.add(const Duration(hours: 5))));
    c.addCheckIn(CheckIn(memberId: pet.id, mood: 5, at: day.add(const Duration(days: 1))));
    expect(c.moodOnDay(pet.id, day), 3); // (1+4)/2 = 2.5 → 3
    expect(c.moodOnDay(pet.id, day.add(const Duration(days: 1))), 5);
    expect(c.moodOnDay(c.members.first.id, day), isNull);
  });

  test('only the dom adjusts points by hand, up or down', () {
    expect(c.adjustPoints(pet.id, 10, 'Buen trabajo'), true);
    expect(c.adjustPoints(pet.id, -4, ''), true);
    expect(c.balance(pet.id), 6);
    expect(c.ledgerOf(pet.id).map((e) => e.kind).toSet(), {'manual'});
    expect(c.adjustPoints(pet.id, 0, 'nada'), false);
    c.setActiveMember(pet.id);
    expect(c.adjustPoints(pet.id, 50, 'trampa'), false);
    expect(c.balance(pet.id), 6);
  });

  test('text size is a device setting that survives saving', () {
    expect(c.settings.textSize, 'normal');
    c.setTextSize('large');
    expect(Settings.fromJson(c.settings.toJson()).textSize, 'large');
  });

  test('the dom chooses which pet to look at when there are several', () {
    final second = Member(name: 'Milo', role: MemberRole.pet);
    c.data.members.add(second);
    expect(c.focusPet?.id, pet.id); // por defecto, la primera
    c.setFocusPet(second.id);
    expect(c.focusPet?.id, second.id);
    c.setFocusPet('no-existe');
    expect(c.focusPet?.id, pet.id); // un id viejo vuelve a la primera
    c.setFocusPet(second.id);
    c.setActiveMember(pet.id);
    expect(c.focusPet?.id, pet.id); // quien es mascota se ve a sí misma
  });

  test('undoing a training log removes the log and the points it gave', () {
    final cmd = Command(name: 'Sit', points: 3);
    c.addCommand(cmd);
    expect(c.logTraining(cmd, pet.id, 2), isNull);
    expect(c.balance(pet.id), 3);
    c.undoTraining(c.data.trainingLogs.last, cmd);
    expect(c.balance(pet.id), 0);
    expect(c.data.trainingLogs, isEmpty);
    // un intento fallido no daba puntos: deshacerlo no toca el saldo
    c.addLedger(pet.id, 5, 'otro');
    expect(c.logTraining(cmd, pet.id, 0), isNull);
    c.undoTraining(c.data.trainingLogs.last, cmd);
    expect(c.balance(pet.id), 5);
  });

  test('undoing a redeem gives the points back', () {
    final r = Reward(title: 'Peli', cost: 4);
    c.addReward(r);
    c.addLedger(pet.id, 10, 'base');
    expect(c.redeem(pet.id, r), isNull);
    expect(c.balance(pet.id), 6);
    c.undoRedeem(pet.id, r);
    expect(c.balance(pet.id), 10);
    c.undoRedeem(pet.id, r); // sin canje que deshacer: no cambia nada
    expect(c.balance(pet.id), 10);
  });

  test('private journal entries are hidden from the other person', () {
    final dom = c.members.first;
    c.addJournal(JournalEntry(authorId: pet.id, title: 'secret', text: 'x'));
    c.addJournal(JournalEntry(authorId: pet.id, title: 'open', text: 'y', shared: true));
    expect(c.journalFor(dom.id).map((e) => e.title), ['open']);
    expect(c.journalFor(pet.id).length, 2);
  });

  test('only the author can delete a journal entry', () {
    final e = JournalEntry(authorId: pet.id, title: 't', text: 'x');
    c.addJournal(e);
    c.deleteJournal(e); // active member is the handler
    expect(c.data.journal.length, 1);
    c.setActiveMember(pet.id);
    c.deleteJournal(e);
    expect(c.data.journal, isEmpty);
  });

  test('consent status combines everyone, and any no wins', () {
    final item = ConsentItem(label: 'Collar', category: 'general');
    c.addConsentItem(item);
    expect(c.consentStatus(item.id), 'pending');
    c.setConsent(c.members.first.id, item.id, 2);
    expect(c.consentStatus(item.id), 'pending');
    c.setConsent(pet.id, item.id, 1);
    expect(c.consentStatus(item.id), 'maybe');
    c.setConsent(pet.id, item.id, 0);
    expect(c.consentStatus(item.id), 'no');
    c.setConsent(pet.id, item.id, 2);
    expect(c.consentStatus(item.id), 'yes');
  });

  test('editing a rule bumps its version and asks for acceptance again', () {
    final r = Rule(title: 'Greeting', text: 'v1');
    expect(c.addRule(r), isNull);
    c.acceptRule(r, pet.id);
    expect(c.pendingRulesFor(pet.id), isEmpty);
    c.editRule(r, title: 'Greeting', text: 'v2');
    expect(r.version, 2);
    expect(r.history.single.text, 'v1');
    expect(c.pendingRulesFor(pet.id), [r]);
  });

  test('only the handler can write rules', () {
    c.setActiveMember(pet.id);
    expect(c.addRule(Rule(title: 'x', text: 'y')), ActionError.notAllowed);
  });

  test('compliance ignores today until everything due is done', () {
    final t = TaskItem(title: 'x', assigneeId: pet.id, createdAt: DateTime.now().subtract(const Duration(days: 3)));
    c.data.tasks.add(t);
    expect(c.complianceSeries(pet.id, 2).last, isNull);
    c.completeTask(t);
    expect(c.complianceSeries(pet.id, 2).last, 100);
  });

  test('pet reward suggestions stay pending until the handler sets a cost', () {
    c.setActiveMember(pet.id);
    c.addReward(Reward(title: 'Massage'));
    expect(c.activeRewards, isEmpty);
    expect(c.rewardProposals.length, 1);
    c.setActiveMember(c.members.first.id);
    c.acceptRewardProposal(c.rewardProposals.first, cost: 9);
    expect(c.activeRewards.single.cost, 9);
  });

  test('a consequence is applied only if agreed beforehand and never while paused', () {
    final cons = Consequence(title: 'No dessert', penalty: 3);
    c.addConsequence(cons);
    expect(c.applyConsequence(cons, pet.id), ActionError.notAgreed);
    c.setConsequenceAgreement(cons, pet.id, agree: true);
    c.setPause('yellow');
    expect(c.applyConsequence(cons, pet.id), ActionError.pausedYellow);
    c.resume();
    expect(c.applyConsequence(cons, pet.id), isNull);
    expect(c.balance(pet.id), -3);
  });

  test('pet cannot apply consequences and its suggestions carry no penalty', () {
    c.setActiveMember(pet.id);
    final cons = Consequence(title: 'Idea', penalty: 9);
    c.addConsequence(cons);
    expect(cons.proposed, isTrue);
    expect(cons.penalty, 0);
    expect(c.applyConsequence(cons, pet.id), ActionError.notAllowed);
  });

  test('gear needs cleaning when never cleaned or after two weeks', () {
    final g = GearItem(name: 'Collar');
    expect(c.needsCleaning(g), isTrue);
    c.markCleaned(g);
    expect(c.needsCleaning(g), isFalse);
    expect(c.needsCleaning(g, now: DateTime.now().add(const Duration(days: 15))), isTrue);
  });

  test('scenes split into upcoming and past and cannot be completed on red', () {
    final soon = Scene(title: 'Soon', date: DateTime.now().add(const Duration(days: 2)));
    final old = Scene(title: 'Old', date: DateTime.now().subtract(const Duration(days: 3)));
    c.addScene(soon);
    c.addScene(old);
    expect(c.upcomingScenes().map((s) => s.title), ['Soon']);
    expect(c.pastScenes().map((s) => s.title), ['Old']);
    c.setPause('red');
    expect(c.completeScene(soon, rating: 5), ActionError.pausedRed);
    c.resume();
    expect(c.completeScene(soon, rating: 9), isNull);
    expect(soon.rating, 5);
    expect(c.upcomingScenes(), isEmpty);
  });

  test('calendar lists scenes and one-off tasks of a day but not cancelled scenes', () {
    final day = DateTime.now().add(const Duration(days: 4));
    final s = Scene(title: 'A', date: day);
    c.addScene(s);
    c.data.tasks.add(TaskItem(title: 'Once', assigneeId: pet.id, recurrence: 'once', dueDay: day));
    expect(c.scenesOn(day).length, 1);
    expect(c.onceTasksOn(day).length, 1);
    c.cancelScene(s);
    expect(c.scenesOn(day), isEmpty);
  });

  test('deleting a task reports its image so storage can be cleaned', () {
    final gone = <String>[];
    c.onImageOrphaned = gone.add;
    final withImg = TaskItem(title: 'A', assigneeId: pet.id, imagePath: 'dyn/a.jpg');
    final noImg = TaskItem(title: 'B', assigneeId: pet.id);
    c.addTask(withImg);
    c.addTask(noImg);
    c.deleteTask(noImg.id);
    expect(gone, isEmpty);
    c.deleteTask(withImg.id);
    expect(gone, ['dyn/a.jpg']);
  });

  group('deadlines', () {
    final base = dateOnly(DateTime.now());
    DateTime at(int h, [int m = 0]) => DateTime(base.year, base.month, base.day, h, m);
    TaskItem order({int penalty = 4}) => TaskItem(
        title: 'Order',
        assigneeId: pet.id,
        penalty: penalty,
        dueMinutes: 20 * 60,
        createdAt: base.subtract(const Duration(days: 1)));

    setUp(() => c.settings.lastPenaltyDay = dayKey(base));

    test('a deadline in the future costs nothing', () {
      c.data.tasks.add(order());
      c.processMissed(now: at(19, 59));
      expect(c.balance(pet.id), 0);
    });

    test('an overdue deadline is penalized once, right at its time', () {
      final t = order();
      c.data.tasks.add(t);
      c.processMissed(now: at(20, 1));
      expect(c.balance(pet.id), -4);
      c.processMissed(now: at(21));
      expect(c.balance(pet.id), -4);
      // y al cambiar de día no se descuenta otra vez
      c.processMissed(now: at(8).add(const Duration(days: 1)));
      expect(c.balance(pet.id), -4);
    });

    test('a task done before the deadline is not penalized', () {
      final t = order();
      c.data.tasks.add(t);
      c.completeTask(t);
      c.processMissed(now: at(21));
      expect(c.balance(pet.id), t.points); // solo los puntos, sin descuento
    });

    test('a deadline passed during a pause is forgiven even after resuming', () {
      c.data.tasks.add(order());
      c.setPause('yellow');
      c.processMissed(now: at(20, 30));
      c.resume();
      c.processMissed(now: at(22));
      c.processMissed(now: at(8).add(const Duration(days: 1)));
      expect(c.balance(pet.id), 0);
    });

    test('tasks without a deadline wait for the end of the day', () {
      c.data.tasks.add(TaskItem(title: 'Plain', assigneeId: pet.id, penalty: 4, createdAt: base.subtract(const Duration(days: 1))));
      c.processMissed(now: at(23, 30));
      expect(c.balance(pet.id), 0);
    });

    test('the deadline survives a JSON round trip', () {
      final t = order();
      expect(TaskItem.fromJson(t.toJson()).dueMinutes, 20 * 60);
      expect(TaskItem(title: 'x').dueMinutes, -1);
      expect(TaskItem.fromJson(TaskItem(title: 'x').toJson()).hasDeadline, isFalse);
    });
  });

  group('chat', () {
    test('messages are ordered, trimmed and never empty', () {
      c.sendMessage('  hola  ');
      c.sendMessage('   ');
      expect(c.chat.map((m) => m.text), ['hola']);
    });

    test('only the author deletes a message', () {
      c.sendMessage('mío');
      final m = c.chat.single;
      c.setActiveMember(pet.id);
      c.deleteMessage(m);
      expect(c.chat, hasLength(1));
      c.setActiveMember(c.members.first.id);
      c.deleteMessage(m);
      expect(c.chat, isEmpty);
    });

    test('unread counts only messages from others since the chat was last opened', () {
      final dom = c.members.first;
      c.sendMessage('de Dom');
      expect(c.unreadMessages, 0);
      c.setActiveMember(pet.id);
      expect(c.unreadMessages, 1);
      c.markChatSeen();
      expect(c.unreadMessages, 0);
      c.data.messages.add(ChatMessage(authorId: dom.id, text: 'otra', at: DateTime.now().add(const Duration(seconds: 5))));
      expect(c.unreadMessages, 1);
    });

    test('chat stays open during a red pause', () {
      c.setPause('red');
      c.sendMessage('estás bien?');
      expect(c.chat, hasLength(1));
    });

    test('removing a member removes their messages', () {
      c.setActiveMember(pet.id);
      c.sendMessage('adiós');
      c.removeMember(pet.id);
      expect(c.chat, isEmpty);
    });
  });
}
