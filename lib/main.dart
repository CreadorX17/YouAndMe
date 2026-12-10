import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'Controllers/app_controller.dart';
import 'Controllers/auth_controller.dart';
import 'Services/auth_service.dart';
import 'Services/biometric_service.dart';
import 'Services/dynamics_service.dart';
import 'Services/home_widgets.dart';
import 'Services/proof_service.dart';
import 'Services/reminders.dart';
import 'Services/push_service.dart';
import 'Services/storage_service.dart';
import 'Services/sync_engine.dart';
import 'Services/sync_remote.dart';
import 'Services/task_image_service.dart';
import 'Services/widget_background.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = await SupabaseAuthService.init();
  final controller = AppController(StorageService());
  await controller.load();
  final push = await FirebasePushService.create(sb.Supabase.instance.client);
  runApp(YouAndMeApp(
    watchDeadlines: true,
    push: push,
    biometrics: DeviceBiometricService.create(),
    homeWidgets: AndroidHomeWidgets.create(),
    reminders: AndroidReminderScheduler.create(),
    controller: controller,
    auth: AuthController(authService),
    dynamics: SupabaseDynamicsService(sb.Supabase.instance.client),
    images: SupabaseTaskImageService(sb.Supabase.instance.client),
    proofs: ProofKit(SupabaseProofStorage(sb.Supabase.instance.client)),
    sync: SyncEngine(controller, SupabaseSyncRemote(sb.Supabase.instance.client)),
  ));
}

/// Lo arranca Android (sin pantalla) cuando la app está cerrada, para poner los widgets al día.
/// [args] lleva el idioma del móvil.
@pragma('vm:entry-point')
Future<void> widgetsBackground(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('youandme/widgets_background');
  try {
    final auth = await SupabaseAuthService.init();
    final controller = AppController(StorageService());
    final sync = SyncEngine(controller, SupabaseSyncRemote(sb.Supabase.instance.client), debounce: null, pollEvery: null);
    final result = await backgroundRefresh(
      app: controller,
      sync: sync.syncNow,
      signedIn: auth.isSignedIn,
      languageCode: args.isEmpty ? 'en' : args.first,
    );
    await channel.invokeMethod<void>('update', result.widgets);
    await channel.invokeMethod<void>('reminders', reminderPayload(result.reminders, result.channelName));
    sync.dispose();
  } catch (_) {
    // un fallo aquí no debe molestar: los widgets conservan lo último que mostraban
  } finally {
    await channel.invokeMethod<void>('done');
  }
}
