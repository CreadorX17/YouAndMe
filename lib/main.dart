import 'package:flutter/material.dart';

import 'Controllers/app_controller.dart';
import 'Services/storage_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(StorageService());
  await controller.load();
  runApp(YouAndMeApp(controller: controller));
}
