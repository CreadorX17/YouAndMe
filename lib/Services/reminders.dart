import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../Controllers/app_controller.dart';
import '../Models/util.dart';
import '../Navigation/app_router.dart';
import '../l10n/app_localizations.dart';

/// Un aviso que Android lanzará a su hora, aunque la app esté cerrada.
class Reminder {
  const Reminder(this.at, this.title, this.body);
  final DateTime at;
  final String title, body;

  @override
  bool operator ==(Object other) => other is Reminder && other.at == at && other.title == title && other.body == body;
  @override
  int get hashCode => Object.hash(at, title, body);
}

/// Los avisos de las próximas horas para la persona activa, según lo que haya elegido en Ajustes.
/// Sin [Settings.widgetDetails] el texto no lleva nombres de tareas: solo cuántas y cuándo.
List<Reminder> upcomingReminders(AppController app, AppLocalizations l, {DateTime? now, int days = 3}) {
  final s = app.settings;
  final me = app.activeMember?.id;
  if (!s.remindTasks || me == null || app.isPaused) return const [];
  final at = now ?? DateTime.now();
  final today = dateOnly(at);
  final out = <Reminder>[];

  String lead(int minutes) =>
      minutes % 60 == 0 ? l.reminderHours(minutes ~/ 60) : l.reminderMinutes(minutes);
  String clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  for (var i = 0; i < days; i++) {
    final day = DateTime(today.year, today.month, today.day + i);
    final pending = [
      for (final t in app.data.tasks)
        if (t.assigneeId == me && t.isDueOn(day) && t.completionOn(day) == null) t,
    ];
    if (s.remindBefore) {
      for (final t in pending) {
        final deadline = t.deadlineOn(day);
        if (deadline == null) continue;
        final when = deadline.subtract(Duration(minutes: s.remindBeforeMinutes));
        if (!when.isAfter(at)) continue;
        out.add(Reminder(
          when,
          l.reminderBeforeTitle,
          s.widgetDetails
              ? l.reminderBeforeNamed(t.title, clock(t.dueMinutes))
              : l.reminderBeforeGeneric(lead(s.remindBeforeMinutes)),
        ));
      }
    }
    if (s.remindDaily) {
      final when = DateTime(day.year, day.month, day.day, s.remindDailyMinutes ~/ 60, s.remindDailyMinutes % 60);
      final count = pending.where((t) => t.mandatory).length;
      if (when.isAfter(at) && count > 0) out.add(Reminder(when, l.reminderDailyTitle, l.reminderDaily(count)));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(60).toList(); // Android admite un número limitado de alarmas por app
}

/// Avisos locales: el móvil los lanza a su hora sin necesidad de internet ni del servidor.
abstract class ReminderScheduler {
  bool get available;

  /// Si la app puede mostrar avisos; con [ask] pide el permiso si falta.
  Future<bool> permission({required bool ask});

  /// Sustituye todos los avisos programados por estos.
  Future<void> schedule(List<Reminder> items, String channelName);
}

class NoReminderScheduler implements ReminderScheduler {
  @override
  bool get available => false;
  @override
  Future<bool> permission({required bool ask}) async => false;
  @override
  Future<void> schedule(List<Reminder> items, String channelName) async {}
}

/// Datos que entiende la parte de Android.
List<Map<String, Object>> reminderPayload(List<Reminder> items, String channelName) => [
      for (final r in items)
        {
          'at': r.at.millisecondsSinceEpoch,
          'title': r.title,
          'body': r.body,
          'channel': channelName,
          'route': Routes.tasks,
        },
    ];

class AndroidReminderScheduler implements ReminderScheduler {
  static const _channel = MethodChannel('youandme/reminders');

  static ReminderScheduler create() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? AndroidReminderScheduler() : NoReminderScheduler();

  @override
  bool get available => true;

  @override
  Future<bool> permission({required bool ask}) async {
    try {
      return await _channel.invokeMethod<bool>('permission', ask) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> schedule(List<Reminder> items, String channelName) async {
    try {
      await _channel.invokeMethod<void>('schedule', reminderPayload(items, channelName));
    } catch (_) {
      // los avisos nunca deben afectar al resto de la app
    }
  }
}
