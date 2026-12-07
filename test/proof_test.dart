import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Models/entities.dart';
import 'package:you_and_me/Models/member.dart';
import 'package:you_and_me/Screens/tasks_screen.dart';
import 'package:you_and_me/Services/proof_crypto.dart';
import 'package:you_and_me/Services/proof_service.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/sync_codec.dart';
import 'package:you_and_me/Services/sync_engine.dart';
import 'package:you_and_me/Services/sync_remote.dart';
import 'package:you_and_me/Services/task_image_service.dart';
import 'package:you_and_me/Theme/app_theme.dart';
import 'package:you_and_me/l10n/app_localizations.dart';

import 'fake_sync_remote.dart';

class MemoryProofStorage implements ProofStorage {
  final files = <String, Uint8List>{};
  @override
  Future<String> upload(String dynamicId, Uint8List sealed) async {
    final path = '$dynamicId/${files.length}.bin';
    files[path] = sealed;
    return path;
  }

  @override
  Future<Uint8List> download(String path) async => files[path]!;
  @override
  Future<void> remove(String path) async => files.remove(path);
  @override
  Future<void> purge(String dynamicId) async {}
}

/// Cada "móvil" de la prueba guarda su propia clave.
Future<ProofCrypto> newDevice() async {
  SharedPreferences.setMockInitialValues({});
  final c = ProofCrypto();
  await c.identity();
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final photo = Uint8List.fromList(List.generate(500, (i) => i % 251));

  test('only the chosen devices can open a photo', () async {
    final dom = await newDevice();
    final stranger = await newDevice();
    final id = await dom.identity();
    final sealed = await stranger.seal(photo, {id.deviceId: id.publicKey}, 'p1');

    expect(base64Encode(sealed.bytes).contains(base64Encode(photo).substring(0, 40)), isFalse);
    expect(await dom.open(sealed.bytes, sealed.keys, 'p1'), photo);
    expect(await stranger.open(sealed.bytes, sealed.keys, 'p1'), isNull);
    expect(await dom.open(sealed.bytes, sealed.keys, 'otra'), isNull, reason: 'bound to its proof id');
    final tampered = Uint8List.fromList(sealed.bytes)..[20] ^= 1;
    expect(await dom.open(tampered, sealed.keys, 'p1'), isNull);
  });

  test('the key of a device survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final a = await ProofCrypto().identity();
    final b = await ProofCrypto().identity();
    expect(b.deviceId, a.deviceId);
    expect(b.publicKey, a.publicKey);
  });

  AppController couple({required bool asPet}) {
    final c = AppController(StorageService(), initial: AppData.seeded());
    c.data.members.addAll([
      Member(id: 'dom', name: 'Tay', role: MemberRole.handler, title: 'dominant'),
      Member(id: 'pet', name: 'Luna', role: MemberRole.pet, species: 'puppy'),
    ]);
    c.settings
      ..activeMemberId = asPet ? 'pet' : 'dom'
      ..dynamicId = 'dyn';
    return c;
  }

  test('a photo task always waits for review and keeps its data through sync', () async {
    SharedPreferences.setMockInitialValues({});
    final c = couple(asPet: true);
    final t = TaskItem(title: 'Foto', assigneeId: 'pet', requiresPhoto: true, points: 4);
    c.addTask(t);
    final kit = ProofKit(MemoryProofStorage());
    expect(c.partnerCanReceiveProof, isFalse);
    final id = await (await newDevice()).identity();
    c.addDeviceKey(DeviceKey(id: 'dom:${id.deviceId}', authorId: 'dom', deviceId: id.deviceId, publicKey: id.publicKey));
    expect(c.partnerCanReceiveProof, isTrue);

    expect(await kit.send(c, t, DateTime.now(), photo), isNull);
    final done = t.completionOn(DateTime.now())!;
    expect(done.status, 'pending');
    expect(c.balance('pet'), 0);

    final copy = SyncCodec.assemble(SyncCodec.flatten(c.data), base: AppData.seeded());
    expect(copy.tasks.single.requiresPhoto, isTrue);
    expect(copy.proofs.single.completionId, done.id);
    expect(copy.proofs.single.keys.keys, [id.deviceId]);
    expect(copy.deviceKeys.single.publicKey, id.publicKey);

    expect(c.proofOf(done), isNotNull);
    c.purgeExpiredProofs(now: DateTime.now().add(const Duration(hours: 25)));
    expect(c.data.proofs, isEmpty);
  });

  test('a red pause blocks sending and leaves no file behind', () async {
    SharedPreferences.setMockInitialValues({});
    final c = couple(asPet: true);
    final t = TaskItem(title: 'Foto', assigneeId: 'pet', requiresPhoto: true);
    c.addTask(t);
    c.setPause('red');
    final storage = MemoryProofStorage();
    expect(await ProofKit(storage).send(c, t, DateTime.now(), photo), isNotNull);
    expect(storage.files, isEmpty);
    expect(c.data.proofs, isEmpty);
  });

  test('records from a newer app version are left alone', () async {
    SharedPreferences.setMockInitialValues({});
    final c = couple(asPet: true);
    final remote = FakeSyncRemote();
    remote.rows['somethingNew/1'] = RemoteRecord('somethingNew', '1', const {'a': 1}, FakeSyncRemote.stamp(1), false);
    final engine = SyncEngine(c, remote, debounce: null, pollEvery: null);
    addTearDown(engine.dispose);
    await engine.syncNow();
    await engine.syncNow();
    expect(remote.rows['somethingNew/1']!.deleted, isFalse);
  });

  testWidgets('the pet takes the photo, confirms it and it goes to review', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final c = couple(asPet: true);
    c.data.tasks.add(TaskItem(title: 'Foto del día', assigneeId: 'pet', requiresPhoto: true));
    final storage = MemoryProofStorage();
    final kit = ProofKit(storage, capture: () async => photo);
    await tester.runAsync(() async {
      final id = await kit.crypto.identity();
      c.addDeviceKey(DeviceKey(id: 'dom:d', authorId: 'dom', deviceId: 'd', publicKey: id.publicKey));
    });

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: c),
        Provider<ProofKit>.value(value: kit),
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

    await tester.tap(find.byTooltip('Hacer la foto de prueba'));
    await tester.pumpAndSettle();
    expect(find.text('¿Enviar esta foto?'), findsOneWidget);
    await tester.tap(find.text('Enviar'));
    // el cifrado es trabajo real: hay que dejarle correr fuera del reloj simulado
    for (var i = 0; i < 20 && c.data.proofs.isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(c.data.proofs, hasLength(1));
    expect(storage.files, hasLength(1));
    expect(find.byTooltip('Ver foto'), findsOneWidget);
  });
}
