import 'package:flutter/material.dart';

import 'Controllers/app_controller.dart';
import 'Controllers/auth_controller.dart';
import 'Services/auth_service.dart';
import 'Services/storage_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authService = await SupabaseAuthService.init();
  final controller = AppController(StorageService());
  await controller.load();
  runApp(YouAndMeApp(controller: controller, auth: AuthController(authService)));
}
