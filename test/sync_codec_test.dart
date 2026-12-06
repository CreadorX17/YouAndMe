import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Models/util.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/sync_codec.dart';

AppController seeded() {
  final c = AppController(StorageService(), initial: AppData.seeded());
  final dom = Member(name: 'Dom', role: MemberRole.handler);
  final pet = Member(name: 'Pup', role: MemberRole.pet);
  c.data.members.addAll([dom, pet]);
  c.settings
    ..activeMemberId = dom.id
    ..onboarded = true
    ..dynamicName = 'Pack'
    ..safeword = 'Red';
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('flatten then assemble keeps tasks, completions, ledger and consent', () {
    final c = seeded();
    final pet = c.members.last;
    final t = TaskItem(title: 'Walk', assigneeId: pet.id, points: 5);
    c.addTask(t);
    c.completeTask(t);
    c.setConsent(pet.id, 'item1', 2);
    c.addJournal(JournalEntry(authorId: pet.id, title: 'Hi', text: 'x', shared: true));
    c.sendMessage('hola');

    final records = SyncCodec.flatten(c.data);
    expect(records.where((r) => r.collection == 'completions').length, 1);
    expect(records.firstWhere((r) => r.collection == 'tasks').data.containsKey('completions'), isFalse);

    final copy = SyncCodec.assemble(records, base: AppData());
    expect(copy.tasks.single.completions.length, 1);
    expect(copy.ledger.single.delta, 5);
    expect(copy.consentAnswers[pet.id]!['item1'], 2);
    expect(copy.journal.single.title, 'Hi');
    expect(copy.messages.single.text, 'hola');
    expect(copy.settings.dynamicName, 'Pack');
    expect(copy.members.length, 2);
  });

  test('device-only settings stay local when assembling', () {
    final c = seeded();
    final base = AppData()
      ..settings.pinHash = 'secret'
      ..settings.locale = 'en'
      ..settings.seed = 0xFF112233;
    final copy = SyncCodec.assemble(SyncCodec.flatten(c.data), base: base);
    expect(copy.settings.pinHash, 'secret');
    expect(copy.settings.locale, 'en');
    expect(copy.settings.seed, 0xFF112233);
    expect(copy.settings.safeword, 'Red');
    final json = jsonEncode(SyncCodec.flatten(c.data).map((r) => r.data).toList());
    expect(json.contains('pinHash'), isFalse);
  });

  test('pause state travels with the shared settings', () {
    final c = seeded();
    c.setPause('red');
    final copy = SyncCodec.assemble(SyncCodec.flatten(c.data), base: AppData());
    expect(copy.settings.pause?.level, 'red');
  });

  test('diff detects new, changed and deleted records', () {
    final c = seeded();
    final pet = c.members.last;
    final t = TaskItem(title: 'Walk', assigneeId: pet.id);
    c.addTask(t);
    final synced = SyncCodec.fingerprints(SyncCodec.flatten(c.data));
    expect(SyncCodec.diff(synced, SyncCodec.flatten(c.data)).isEmpty, isTrue);

    t.title = 'Long walk';
    final extra = Reward(title: 'Treat');
    c.addReward(extra);
    var d = SyncCodec.diff(synced, SyncCodec.flatten(c.data));
    expect(d.upserts.map((r) => r.key).toSet(), {'tasks/${t.id}', 'rewards/${extra.id}'});
    expect(d.deletes, isEmpty);

    c.deleteTask(t.id);
    d = SyncCodec.diff(synced, SyncCodec.flatten(c.data));
    expect(d.deletes, ['tasks/${t.id}']);
  });

  test('two devices computing the same missed task merge into one penalty', () {
    final shared = Member(name: 'Pup', role: MemberRole.pet);
    TaskItem task() => TaskItem(
        id: 'task1', title: 'Bed', assigneeId: shared.id, penalty: 4, createdAt: DateTime.now().subtract(const Duration(days: 5)));
    AppController device() {
      final c = AppController(StorageService(), initial: AppData.seeded());
      c.data.members.add(shared);
      c.data.tasks.add(task());
      c.settings.lastPenaltyDay = dayKey(DateTime.now().subtract(const Duration(days: 1)));
      c.processMissed();
      return c;
    }

    final a = device();
    final b = device();
    final merged = <String, SyncRecord>{
      for (final r in [...SyncCodec.flatten(a.data), ...SyncCodec.flatten(b.data)]) r.key: r,
    };
    final result = SyncCodec.assemble(merged.values, base: AppData());
    expect(result.ledger.where((e) => e.kind == 'penalty').length, 1);
    expect(result.tasks.single.completions.where((c) => c.status == 'missed').length, 1);
  });
}
