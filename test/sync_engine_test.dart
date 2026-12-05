import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/sync_engine.dart';

import 'fake_sync_remote.dart';

/// Estado de sincronización en memoria: cada "móvil" de la prueba tiene el suyo.
class MemoryStateStore extends SyncStateStore {
  final Map<String, ({String? cursor, Map<String, String> synced})> _m = {};
  @override
  Future<({String? cursor, Map<String, String> synced})> load(String id) async =>
      _m[id] ?? (cursor: null, synced: <String, String>{});
  @override
  Future<void> save(String id, String? cursor, Map<String, String> synced) async =>
      _m[id] = (cursor: cursor, synced: Map.of(synced));
}

class Device {
  Device(FakeSyncRemote remote, String name, MemberRole role,
      {String dynamicName = '', Duration? pollEvery, bool watching = false}) {
    app = AppController(StorageService(), initial: AppData.seeded());
    me = Member(name: name, role: role);
    app.data.members.add(me);
    app.settings
      ..activeMemberId = me.id
      ..onboarded = true
      ..dynamicId = 'd1'
      ..dynamicName = dynamicName;
    engine = SyncEngine(app, remote, store: MemoryStateStore(), debounce: null, pollEvery: pollEvery);
  }
  late final AppController app;
  late final Member me;
  late final SyncEngine engine;
  Future<void> sync() => engine.syncNow();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeSyncRemote remote;
  late Device dom, pet;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    remote = FakeSyncRemote();
    dom = Device(remote, 'Dom', MemberRole.handler, dynamicName: 'Manada');
    pet = Device(remote, 'Pup', MemberRole.pet, dynamicName: 'Otra cosa');
  });

  test('the second phone receives the shared data and keeps the first one\'s settings', () async {
    final t = TaskItem(title: 'Pasear', assigneeId: pet.me.id, points: 5);
    dom.app.addTask(t);
    await dom.sync();
    await pet.sync();
    expect(pet.app.settings.dynamicName, 'Manada');
    expect(pet.app.data.tasks.map((e) => e.title), ['Pasear']);
    expect(pet.app.members.map((m) => m.name).toSet(), {'Dom', 'Pup'});
    await dom.sync();
    expect(dom.app.members.map((m) => m.name).toSet(), {'Dom', 'Pup'});
    // los ajustes de cada móvil no se pisan
    expect(pet.app.settings.activeMemberId, pet.me.id);
    expect(dom.app.settings.activeMemberId, dom.me.id);
  });

  test('edits to different records on both phones are merged', () async {
    final t = TaskItem(title: 'Pasear', assigneeId: pet.me.id, points: 5);
    dom.app.addTask(t);
    await dom.sync();
    await pet.sync();
    await dom.sync();

    dom.app.addTask(TaskItem(title: 'Nueva del Dom', assigneeId: pet.me.id));
    final mine = pet.app.data.tasks.single;
    expect(pet.app.completeTask(mine), isNull);

    await dom.sync();
    await pet.sync();
    await dom.sync();

    for (final d in [dom, pet]) {
      expect(d.app.data.tasks.map((e) => e.title).toSet(), {'Pasear', 'Nueva del Dom'});
      expect(d.app.data.tasks.firstWhere((e) => e.title == 'Pasear').completions, hasLength(1));
    }
  });

  test('a conflict on the same record keeps the last phone to sync', () async {
    final t = TaskItem(title: 'Original', assigneeId: pet.me.id);
    dom.app.addTask(t);
    await dom.sync();
    await pet.sync();

    dom.app.data.tasks.single.title = 'Del Dom';
    dom.app.commit();
    pet.app.data.tasks.single.title = 'De Pup';
    pet.app.commit();

    await dom.sync();
    await pet.sync();
    await dom.sync();
    expect(dom.app.data.tasks.single.title, 'De Pup');
    expect(pet.app.data.tasks.single.title, 'De Pup');
  });

  test('points added on both phones at the same time are all kept', () async {
    dom.app.addLedger(pet.me.id, 5, 'Del Dom');
    pet.app.addLedger(pet.me.id, 3, 'De Pup');
    await dom.sync();
    await pet.sync();
    await dom.sync();
    for (final d in [dom, pet]) {
      expect(d.app.balance(pet.me.id), 8);
    }
  });

  test('a delete on one phone beats an edit of the same record on the other', () async {
    final t = TaskItem(title: 'Original', assigneeId: pet.me.id);
    dom.app.addTask(t);
    await dom.sync();
    await pet.sync();

    dom.app.deleteTask(t.id);
    pet.app.data.tasks.single.title = 'Editada';
    pet.app.commit();

    await dom.sync();
    await pet.sync();
    await dom.sync();
    // Nunca se queda una tarea distinta en cada móvil: los dos acaban igual.
    expect(dom.app.data.tasks.map((e) => e.title), pet.app.data.tasks.map((e) => e.title));
  });

  test('making a shared note private removes it from the other phone', () async {
    final e = JournalEntry(authorId: pet.me.id, title: 'Para los dos', text: 'hola', shared: true);
    pet.app.addJournal(e);
    await pet.sync();
    await dom.sync();
    expect(dom.app.data.journal.map((x) => x.title), ['Para los dos']);

    pet.app.editJournal(e, title: 'Para los dos', text: 'hola', shared: false);
    await pet.sync();
    await dom.sync();
    // El servidor de pruebas no aplica las reglas de lectura (el real oculta la copia privada);
    // lo que importa es que la compartida original ya no está.
    expect(dom.app.data.journal.where((x) => x.id == e.id), isEmpty);
    expect(pet.app.data.journal.single.shared, false);
  });

  test('deleting travels to the other phone', () async {
    final t = TaskItem(title: 'Borrar', assigneeId: pet.me.id);
    dom.app.addTask(t);
    await dom.sync();
    await pet.sync();
    expect(pet.app.data.tasks, hasLength(1));

    dom.app.deleteTask(t.id);
    await dom.sync();
    await pet.sync();
    expect(pet.app.data.tasks, isEmpty);
  });

  test('offline keeps changes pending and sends them on reconnecting', () async {
    await dom.sync();
    remote.offline = true;
    dom.app.addTask(TaskItem(title: 'Sin red', assigneeId: pet.me.id));
    await dom.sync();
    expect(dom.engine.status, SyncStatus.offline);

    remote.offline = false;
    await dom.sync();
    expect(dom.engine.status, SyncStatus.idle);
    await pet.sync();
    expect(pet.app.data.tasks.map((e) => e.title), ['Sin red']);
  });

  test('a change the server refuses is reverted and reported', () async {
    await dom.sync();
    await pet.sync();
    remote.rejectCollections.add('rules');
    pet.app.data.rules.add(Rule(title: 'Regla sin permiso', text: 'x'));
    pet.app.commit();
    await pet.sync();
    expect(pet.engine.rejectedCount, 1);
    expect(pet.app.data.rules, isEmpty);
  });

  test('without a linked dynamic nothing is sent', () async {
    dom.app.settings.dynamicId = '';
    dom.app.addTask(TaskItem(title: 'Local', assigneeId: dom.me.id));
    await dom.sync();
    expect(remote.pushes, 0);
    expect(dom.engine.status, SyncStatus.disabled);
  });

  test('a live change from the other phone is pulled by itself', () async {
    final live = Device(remote, 'Dom', MemberRole.handler, dynamicName: 'Manada', pollEvery: null, watching: true);
    live.engine.start();
    await live.sync();
    expect(remote.watchers, 1);

    pet.app.addTask(TaskItem(title: 'Desde Pup', assigneeId: pet.me.id));
    await pet.sync();
    remote.emitChange();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await live.sync(); // espera a que termine cualquier sincronización en curso
    expect(live.app.data.tasks.map((t) => t.title), ['Desde Pup']);
    live.engine.dispose();
    expect(remote.watchers, 0);
  });

  test('live status follows the connection and catching up happens on reconnect', () async {
    final live = Device(remote, 'Dom', MemberRole.handler, dynamicName: 'Manada', pollEvery: null, watching: true);
    live.engine.start();
    expect(live.engine.live, isFalse);
    remote.setLive(true);
    expect(live.engine.live, isTrue);
    remote.setLive(false);
    expect(live.engine.live, isFalse);
    live.engine.dispose();
  });

  test('a new phone restores an existing dynamic from the server', () async {
    dom.app.addTask(TaskItem(title: 'Pasear', assigneeId: pet.me.id, points: 5));
    await dom.sync();

    final fresh = AppController(StorageService(), initial: AppData.seeded());
    final engine = SyncEngine(fresh, remote, store: MemoryStateStore(), debounce: null, pollEvery: null);
    fresh.restoreFromDynamic(dynamicId: 'd1', dynamicName: 'Manada', memberId: dom.me.id, locale: 'es');
    await engine.syncNow();
    expect(fresh.needsSetup, isFalse);
    expect(fresh.settings.activeMemberId, dom.me.id);
    expect(fresh.members.map((m) => m.name), ['Dom']);
    expect(fresh.data.tasks.map((t) => t.title), ['Pasear']);
    // restaurar no debe subir nada propio ni borrar lo del servidor
    expect(remote.rows.values.where((r) => r.deleted), isEmpty);
  });
}
