import 'dart:async';
import 'dart:ui';

import '../Controllers/app_controller.dart';
import '../l10n/app_localizations.dart';
import 'home_widgets.dart';
import 'reminders.dart';

/// Lo que se calcula con la app cerrada: los widgets y los recordatorios de tareas.
class BackgroundResult {
  const BackgroundResult(this.widgets, this.reminders, this.channelName);
  final Map<String, String> widgets;
  final List<Reminder> reminders;
  final String channelName;
}

/// Contenido de los widgets y avisos cuando la app está cerrada: carga lo guardado, se pone al día con la pareja
/// (si hay sesión y conexión) y calcula lo mismo que calcularía la app abierta.
/// [sync] es la sincronización; si falla o tarda, se usa lo que hay en el móvil.
Future<BackgroundResult> backgroundRefresh({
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
  return BackgroundResult(
    widgetData(app, l, signedIn: signedIn, now: now),
    signedIn ? upcomingReminders(app, l, now: now) : const [],
    l.reminderChannel,
  );
}
