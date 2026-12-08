import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'Controllers/app_controller.dart';
import 'Controllers/auth_controller.dart';
import 'Services/auth_service.dart';
import 'Services/biometric_service.dart';
import 'Services/dynamics_service.dart';
import 'Services/home_widgets.dart';
import 'Services/proof_service.dart';
import 'Services/push_service.dart';
import 'Services/storage_service.dart';
import 'Services/sync_engine.dart';
import 'Services/sync_remote.dart';
import 'Services/task_image_service.dart';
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
    controller: controller,
    auth: AuthController(authService),
    dynamics: SupabaseDynamicsService(sb.Supabase.instance.client),
    images: SupabaseTaskImageService(sb.Supabase.instance.client),
    proofs: ProofKit(SupabaseProofStorage(sb.Supabase.instance.client)),
    sync: SyncEngine(controller, SupabaseSyncRemote(sb.Supabase.instance.client)),
  ));
}
