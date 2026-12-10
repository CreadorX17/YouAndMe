import 'dart:async';
import 'dart:ui';

import '../Controllers/app_controller.dart';
import '../l10n/app_localizations.dart';
import 'home_widgets.dart';

/// Contenido de los widgets cuando la app está cerrada: carga lo guardado, se pone al día con la pareja
/// (si hay sesión y conexión) y calcula lo mismo que calcularía la app abierta.
/// [sync] es la sincronización; si falla o tarda, se usa lo que hay en el móvil.
Future<Map<String, String>> backgroundWidgetData({
  required AppController app,
  required Future<void> Function() sync,
  required bool signedIn,
  required String languageCode,
  Duration patience = const Duration(seconds: 30),
  DateTime? now,
}) async {
  await app.load();
  if (signedIn && app.settings.dynamicId.isNotEmpty) {
    try {
      await sync().timeout(patience);
    } catch (_) {
      // sin conexión: se pinta lo último que se sabe
    }
  }
  final code = app.localeCode ?? languageCode;
  final l = lookupAppLocalizations(Locale(code == 'es' ? 'es' : 'en'));
  return widgetData(app, l, signedIn: signedIn, now: now);
}
