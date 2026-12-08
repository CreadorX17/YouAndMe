import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../Controllers/app_controller.dart';
import '../Models/entities.dart';
import '../Models/util.dart';
import '../Navigation/app_router.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/mood_calendar.dart';
import '../l10n/app_localizations.dart';

/// Widgets de la pantalla de inicio. La app calcula los textos y Android solo los pinta.
abstract class HomeWidgets {
  bool get available;
  Future<void> update(Map<String, String> data);

  /// Pide al sistema poner ese widget en la pantalla de inicio. False si el lanzador no lo permite.
  Future<bool> pin(String id);

  /// Pantalla pedida al tocar un widget con la app cerrada (una sola vez).
  Future<String?> takeLaunch();

  /// Toques con la app ya abierta.
  set onOpen(void Function(String route)? handler);
}

class NoHomeWidgets implements HomeWidgets {
  @override
  bool get available => false;
  @override
  Future<void> update(Map<String, String> data) async {}
  @override
  Future<bool> pin(String id) async => false;
  @override
  Future<String?> takeLaunch() async => null;
  @override
  set onOpen(void Function(String route)? handler) {}
}

class AndroidHomeWidgets implements HomeWidgets {
  static const _channel = MethodChannel('youandme/widgets');

  static HomeWidgets create() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? AndroidHomeWidgets() : NoHomeWidgets();

  @override
  bool get available => true;

  @override
  Future<void> update(Map<String, String> data) => _safe(() => _channel.invokeMethod<void>('update', data));

  @override
  Future<bool> pin(String id) async => await _safe(() => _channel.invokeMethod<bool>('pin', id)) ?? false;

  @override
  Future<String?> takeLaunch() => _safe(() => _channel.invokeMethod<String>('takeLaunch'));

  @override
  set onOpen(void Function(String route)? handler) => _channel.setMethodCallHandler(handler == null
      ? null
      : (call) async {
          if (call.method == 'open') handler(call.arguments as String);
        });

  Future<T?> _safe<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } catch (_) {
      return null; // un fallo en los widgets nunca afecta a la app
    }
  }
}

/// Solo se abren pantallas conocidas: el toque llega desde fuera de la app.
bool isWidgetRoute(String route) {
  final uri = Uri.tryParse(route);
  return uri != null &&
      const [Routes.tasks, Routes.checkin, Routes.summary, Routes.rewards, Routes.calendar].contains(uri.path);
}

/// Contenido de los nueve widgets. Sin [Settings.widgetDetails] no salen nombres, títulos ni notas:
/// la pantalla de inicio se ve sin huella ni PIN.
Map<String, String> widgetData(AppController app, AppLocalizations l, {required bool signedIn, DateTime? now}) {
  final at = now ?? DateTime.now();
  final today = dateOnly(at);
  final out = <String, String>{'day': dayKey(today), 'stale': l.widgetStale, 'open': l.widgetOpen};

  void put(String id, String title, {String value = '', String detail = '', double? progress, String route = ''}) {
    out['${id}_title'] = title;
    out['${id}_value'] = value;
    out['${id}_detail'] = detail;
    out['${id}_progress'] = progress == null ? '' : '${(progress.clamp(0, 1) * 100).round()}';
    out['${id}_route'] = route;
  }

  final titles = {
    'tasks': l.widgetTasks,
    'next': l.widgetNext,
    'checkin': l.widgetCheckin,
    'points': l.widgetPoints,
    'reward': l.widgetReward,
    'subMood': l.widgetSubMood,
    'review': l.widgetReview,
    'progress': l.widgetProgress,
    'countdown': l.widgetCountdown,
  };
  final pet = app.focusPet;
  if (!signedIn || app.needsSetup || app.activeMember == null) {
    for (final e in titles.entries) {
      put(e.key, e.value, detail: l.widgetOpen);
    }
    return out;
  }

  final details = app.settings.widgetDetails;
  final unit = app.settings.terms['points'] ?? l.pointsAbbr;
  String time(TaskItem t) => fmtTime(t.deadlineOn(today)!);

  // ── tareas de hoy, siguiente y progreso ──
  final all = pet == null
      ? <TaskItem>[]
      : [...app.tasksOn(pet.id, today, extra: false), ...app.tasksOn(pet.id, today, extra: true)];
  final pending = all.where((t) => t.completionOn(today) == null && !t.missedOn(today) && !t.excusedOn(today)).toList()
    ..sort((a, b) => (a.hasDeadline ? a.dueMinutes : 24 * 60).compareTo(b.hasDeadline ? b.dueMinutes : 24 * 60));

  final lines = details
      ? [for (final t in pending.take(4)) '• ${t.title}${t.hasDeadline ? ' · ${time(t)}' : ''}']
      : [for (final t in pending.where((t) => t.hasDeadline).take(4)) l.widgetUntil(time(t))];
  put('tasks', titles['tasks']!,
      value: pending.isEmpty ? (all.isEmpty ? l.widgetNoTasks : l.widgetAllDone) : l.widgetPending(pending.length),
      detail: lines.join('\n'),
      route: Routes.tasks);

  final next = pending.firstOrNull;
  put('next', titles['next']!,
      value: next == null ? l.widgetAllDone : (details ? next.title : l.widgetPending(pending.length)),
      detail: next == null ? '' : (next.hasDeadline ? l.widgetUntil(time(next)) : l.widgetNoDeadline),
      route: Routes.tasks);
  out['next_deadline'] = next?.deadlineOn(today)?.millisecondsSinceEpoch.toString() ?? '';
  out['next_late'] = l.widgetLate;

  final mandatory = all.where((t) => t.mandatory).toList();
  final done = mandatory.where((t) => t.completionOn(today) != null).length;
  put('progress', titles['progress']!,
      value: mandatory.isEmpty ? l.widgetNoTasks : '$done / ${mandatory.length}',
      progress: mandatory.isEmpty ? null : done / mandatory.length,
      route: Routes.tasks);

  // ── check-in rápido ──
  put('checkin', titles['checkin']!, route: Routes.checkin);

  // ── puntos y premio ──
  if (pet == null) {
    put('points', titles['points']!, detail: l.homeNoPets);
    put('reward', titles['reward']!, detail: l.homeNoPets);
  } else {
    final balance = app.balance(pet.id);
    final level = app.level(pet.id);
    put('points', titles['points']!,
        value: l.ptsAmount(balance, unit),
        detail: l.homeLevel(level.level),
        progress: level.progress,
        route: Routes.summary);

    final rewards = app.data.rewards.where((r) => !r.proposed && r.cost > 0).toList()..sort((a, b) => a.cost.compareTo(b.cost));
    final goal = rewards.where((r) => r.cost > balance).firstOrNull ?? rewards.lastOrNull;
    if (goal == null) {
      put('reward', titles['reward']!, detail: l.widgetNoRewards, route: Routes.rewards);
    } else {
      put('reward', titles['reward']!,
          value: details ? '${goal.emoji} ${goal.title}' : goal.emoji,
          detail: goal.cost > balance ? l.missingPoints(goal.cost - balance) : l.widgetRewardReady,
          progress: balance / goal.cost,
          route: Routes.rewards);
    }
  }

  // ── solo para quien guía ──
  final watched = app.watchedSub;
  if (watched == null) {
    put('subMood', titles['subMood']!, detail: l.widgetHandlerOnly);
  } else {
    final c = app.checkInsOf(watched.id).firstOrNull;
    put('subMood', titles['subMood']!,
        value: c == null ? '' : moodFaces[(c.mood - 1).clamp(0, 4)],
        detail: c == null
            ? l.widgetNoCheckin
            : [
                '${l.energyLabel} ${c.energy}/5 · ${two(c.at.day)}/${two(c.at.month)} ${fmtTime(c.at)}',
                if (details) watched.display,
                if (details && c.note.isNotEmpty) c.note,
              ].join('\n'),
        route: Routes.checkin);
  }

  if (!app.activeIsHandler) {
    put('review', titles['review']!, detail: l.widgetHandlerOnly);
  } else {
    final reviews = app.pendingReviews.length;
    final proposals = app.proposals.length;
    put('review', titles['review']!,
        value: '${reviews + proposals}',
        detail: reviews + proposals == 0
            ? l.widgetAllDone
            : [if (reviews > 0) l.homePendingReviews(reviews), if (proposals > 0) l.homeProposals(proposals)].join('\n'),
        route: Routes.tasks);
  }

  // ── cuenta atrás: la próxima escena o tarea de una sola vez ──
  final events = <(DateTime, String)>[
    for (final s in app.upcomingScenes(now: at)) (dateOnly(s.date), s.title),
    for (final t in app.data.tasks)
      if (!t.proposed && t.active && t.recurrence == 'once' && t.dueDay != null && !dateOnly(t.dueDay!).isBefore(today))
        if (t.completionOn(t.dueDay!) == null) (dateOnly(t.dueDay!), t.title),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final event = events.firstOrNull;
  put('countdown', titles['countdown']!,
      detail: event == null ? l.widgetNoEvents : (details ? event.$2 : '${two(event.$1.day)}/${two(event.$1.month)}'),
      route: Routes.calendar);
  // Android calcula los días que faltan, así el número no se queda viejo.
  out['countdown_epochDay'] =
      event == null ? '' : '${DateTime.utc(event.$1.year, event.$1.month, event.$1.day).millisecondsSinceEpoch ~/ 86400000}';
  out['countdown_today'] = l.widgetToday;
  out['countdown_tomorrow'] = l.widgetTomorrow;
  out['countdown_in'] = l.widgetInDays;
  return out;
}
