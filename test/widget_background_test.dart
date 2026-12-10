import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Models/app_data.dart';
import 'package:you_and_me/Services/storage_service.dart';
import 'package:you_and_me/Services/widget_background.dart';

void main() {
  final now = DateTime(2026, 12, 9, 8);

  Future<AppController> saved({String dynamicId = 'dyn', String locale = ''}) async {
    SharedPreferences.setMockInitialValues({});
    final data = AppData.seeded()
      ..settings.dynamicId = dynamicId
      ..settings.locale = locale;
    await StorageService().save(data);
    return AppController(StorageService());
  }

  test('with the app closed it syncs first and then builds the widgets for today', () async {
    final app = await saved();
    var synced = 0;
    final data = await backgroundRefresh(
        app: app, sync: () async => synced++, signedIn: true, languageCode: 'es', now: now);
    expect(synced, 1);
    expect(data.widgets['day'], '2026-12-09');
    expect(data.widgets['tasks_title'], isNotEmpty);
  });

  test('signed out or without a dynamic it does not touch the network', () async {
    for (final (signedIn, id) in [(false, 'dyn'), (true, '')]) {
      final app = await saved(dynamicId: id);
      var synced = 0;
      await backgroundRefresh(app: app, sync: () async => synced++, signedIn: signedIn, languageCode: 'es', now: now);
      expect(synced, 0);
    }
  });

  test('a failing or stuck sync still gives the widgets what the phone knows', () async {
    final failing = await backgroundRefresh(
        app: await saved(), sync: () => throw Exception('offline'), signedIn: true, languageCode: 'es', now: now);
    expect(failing.widgets['day'], '2026-12-09');

    final stuck = await backgroundRefresh(
        app: await saved(),
        sync: () => Completer<void>().future,
        patience: const Duration(milliseconds: 50),
        signedIn: true,
        languageCode: 'es',
        now: now);
    expect(stuck.widgets['day'], '2026-12-09');
  });

  test('the language chosen in the app wins over the phone language', () async {
    final english = await backgroundRefresh(
        app: await saved(locale: 'en'), sync: () async {}, signedIn: false, languageCode: 'es', now: now);
    final spanish = await backgroundRefresh(
        app: await saved(), sync: () async {}, signedIn: false, languageCode: 'es', now: now);
    expect(english.widgets['tasks_title'], isNot(spanish.widgets['tasks_title']));
  });
}
