import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../Controllers/app_controller.dart';
import '../Models/entities.dart';
import '../Models/util.dart';
import '../Navigation/app_router.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/mood_calendar.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

/// Widgets de la pantalla de inicio. La app calcula los textos y Android solo los pinta.
abstract class HomeWidgets {
  bool get available;
  Future<void> update(Map<String, String> data);

  /// Imagen (PNG) del widget tal como lo pinta Android con esos datos. Null si no se puede.
  Future<Uint8List?> preview(String id, Map<String, String> data, int width, int height);

  /// Pide al sistema poner ese widget en la pantalla de inicio. False si el lanzador no lo permite.
  Future<bool> pin(String id);

  /// Pantalla pedida al tocar un widget con la app cerrada (una sola vez).
  Future<String?> takeLaunch();

  /// Toques con la app ya abierta.
  set onOpen(void Function(String route)? handler);

  /// Android pide poner los widgets al día mientras la app está en segundo plano.
  set onRefresh(Future<void> Function()? handler);
}

class NoHomeWidgets implements HomeWidgets {
  @override
  bool get available => false;
  @override
  Future<void> update(Map<String, String> data) async {}
  @override
  Future<Uint8List?> preview(String id, Map<String, String> data, int width, int height) async => null;
  @override
  Future<bool> pin(String id) async => false;
  @override
  Future<String?> takeLaunch() async => null;
  @override
  set onOpen(void Function(String route)? handler) {}
  @override
  set onRefresh(Future<void> Function()? handler) {}
}

class AndroidHomeWidgets implements HomeWidgets {
  AndroidHomeWidgets() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'open') _onOpen?.call(call.arguments as String);
      if (call.method == 'refresh') await _onRefresh?.call();
    });
  }

  static const _channel = MethodChannel('youandme/widgets');
  void Function(String route)? _onOpen;
  Future<void> Function()? _onRefresh;

  static HomeWidgets create() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? AndroidHomeWidgets() : NoHomeWidgets();

  @override
  bool get available => true;

  @override
  Future<void> update(Map<String, String> data) => _safe(() => _channel.invokeMethod<void>('update', data));

  @override
  Future<Uint8List?> preview(String id, Map<String, String> data, int width, int height) => _safe(() =>
      _channel.invokeMethod<Uint8List>('preview', {'id': id, 'data': data, 'width': width, 'height': height}));

  @override
  Future<bool> pin(String id) async => await _safe(() => _channel.invokeMethod<bool>('pin', id)) ?? false;

  @override
  Future<String?> takeLaunch() => _safe(() => _channel.invokeMethod<String>('takeLaunch'));

  @override
  set onOpen(void Function(String route)? handler) => _onOpen = handler;

  @override
  set onRefresh(Future<void> Function()? handler) => _onRefresh = handler;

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

  void put(String id, String title,
      {String value = '',
      String detail = '',
      double? progress,
      String chip = '',
      String foot = '',
      String foot2 = '',
      String route = ''}) {
    out['${id}_title'] = title;
    out['${id}_chip'] = chip;
    out['${id}_foot'] = foot;
    out['${id}_foot2'] = foot2;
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

  final week = [for (var i = 6; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
  out['week_days'] = week.map((d) => weekdayLetter(l, d.weekday)).join(',');

  // ── tareas de hoy, siguiente y progreso ──
  final all = pet == null
      ? <TaskItem>[]
      : [...app.tasksOn(pet.id, today, extra: false), ...app.tasksOn(pet.id, today, extra: true)];
  final pending = all.where((t) => t.completionOn(today) == null && !t.missedOn(today) && !t.excusedOn(today)).toList()
    ..sort((a, b) => (a.hasDeadline ? a.dueMinutes : 24 * 60).compareTo(b.hasDeadline ? b.dueMinutes : 24 * 60));
  final finished = all.where((t) => t.completionOn(today) != null).toList();

  final rows = [...pending, ...finished].take(3).toList();
  for (var i = 0; i < rows.length; i++) {
    final t = rows[i];
    out['tasks_r${i + 1}_text'] = details ? t.title : l.widgetTask;
    out['tasks_r${i + 1}_time'] = t.hasDeadline ? time(t) : '';
    out['tasks_r${i + 1}_done'] = t.completionOn(today) != null ? '1' : '';
  }
  final more = pending.length + finished.length - rows.length;
  put('tasks', titles['tasks']!,
      value: rows.isEmpty ? l.widgetNoTasks : '',
      progress: rows.isEmpty ? null : finished.length / (pending.length + finished.length),
      chip: rows.isEmpty ? '' : '${finished.length}/${pending.length + finished.length}',
      foot: more > 0 ? l.widgetMore(more) : (rows.isNotEmpty && pending.isEmpty ? l.widgetAllDone : ''),
      route: Routes.tasks);

  final next = pending.firstOrNull;
  put('next', titles['next']!,
      value: next == null ? l.widgetAllDone : (details ? next.title : l.widgetPending(pending.length)),
      detail: next == null ? '' : (next.hasDeadline ? l.widgetUntil(time(next)) : l.widgetNoDeadline),
      chip: next != null && next.hasDeadline ? time(next) : '',
      foot: next == null ? '' : '+${l.ptsAmount(next.points, unit)}',
      foot2: next != null && details && pending.length > 1 ? l.widgetMore(pending.length - 1) : '',
      route: Routes.tasks);
  out['next_deadline'] = next?.deadlineOn(today)?.millisecondsSinceEpoch.toString() ?? '';
  out['next_late'] = l.widgetLate;

  final mandatory = all.where((t) => t.mandatory).toList();
  final done = mandatory.where((t) => t.completionOn(today) != null).length;
  final series = pet == null ? <double?>[] : app.complianceSeries(pet.id, 60, now: at);
  var streak = 0;
  for (final day in series.reversed) {
    if (day == null) continue;
    if (day < 100) break;
    streak++;
  }
  put('progress', titles['progress']!,
      value: mandatory.isEmpty ? '' : '$done/${mandatory.length}',
      detail: mandatory.isEmpty ? l.widgetNoTasks : '',
      progress: mandatory.isEmpty ? null : done / mandatory.length,
      chip: streak > 1 ? '🔥 $streak' : '',
      route: Routes.tasks);
  out['progress_week'] = series.length < 7
      ? ''
      : series.sublist(series.length - 7).map((v) => v == null ? -1 : v.round()).join(',');

  // ── check-in rápido ──
  final mine = app.activeMember == null ? null : app.checkInsOf(app.activeMember!.id).firstOrNull;
  final mineToday = mine != null && dateOnly(mine.at) == today ? mine : null;
  put('checkin', titles['checkin']!,
      chip: mineToday == null ? '' : '✓ ${fmtTime(mineToday.at)}', route: Routes.checkin);
  out['checkin_mood'] = mineToday == null ? '' : '${mineToday.mood}';

  // ── puntos y premio ──
  if (pet == null) {
    put('points', titles['points']!, detail: l.homeNoPets);
    put('reward', titles['reward']!, detail: l.homeNoPets);
  } else {
    final balance = app.balance(pet.id);
    final level = app.level(pet.id);
    final earnedToday = app.earned(pet.id, since: today);
    put('points', titles['points']!,
        value: l.ptsAmount(balance, unit),
        detail: l.widgetToLevel(level.xpForNext - level.xp, level.level + 1),
        progress: level.progress,
        chip: l.homeLevel(level.level),
        foot: earnedToday > 0 ? l.widgetEarnedToday(earnedToday) : '',
        route: Routes.summary);
    final ledger = app.ledgerOf(pet.id);
    out['points_bars'] = [
      for (final d in week)
        ledger.where((e) => e.delta > 0 && dateOnly(e.at) == d).fold(0, (a, e) => a + e.delta),
    ].join(',');

    final rewards = app.data.rewards.where((r) => !r.proposed && r.cost > 0).toList()..sort((a, b) => a.cost.compareTo(b.cost));
    final goal = rewards.where((r) => r.cost > balance).firstOrNull ?? rewards.lastOrNull;
    if (goal == null) {
      put('reward', titles['reward']!, detail: l.widgetNoRewards, route: Routes.rewards);
    } else {
      final ratio = (balance / goal.cost).clamp(0.0, 1.0);
      put('reward', titles['reward']!,
          value: details ? goal.title : '',
          detail: goal.cost > balance ? l.missingPoints(goal.cost - balance) : l.widgetRewardReady,
          progress: ratio,
          chip: '${(ratio * 100).floor()}%',
          foot: '${balance.clamp(0, goal.cost)} / ${l.ptsAmount(goal.cost, unit)}',
          route: Routes.rewards);
      out['reward_emoji'] = goal.emoji;
    }
  }

  // ── solo para quien guía ──
  final watched = app.watchedSub;
  if (watched == null) {
    put('subMood', titles['subMood']!, detail: l.widgetHandlerOnly);
  } else {
    final history = app.checkInsOf(watched.id);
    final c = history.firstOrNull;
    if (c == null) {
      put('subMood', titles['subMood']!, detail: l.widgetNoCheckin, route: Routes.checkin);
    } else {
      final mood = (c.mood - 1).clamp(0, 4);
      put('subMood', titles['subMood']!,
          value: moodFaces[mood],
          detail: details ? [watched.display, if (c.note.isNotEmpty) c.note].join(' · ') : '',
          chip: dateOnly(c.at) == today ? fmtTime(c.at) : '${two(c.at.day)}/${two(c.at.month)}',
          foot: [l.widgetMood1, l.widgetMood2, l.widgetMood3, l.widgetMood4, l.widgetMood5][mood],
          foot2: l.energyLabel,
          route: Routes.checkin);
      out['subMood_energy'] = '${c.energy}';
      // el último de cada día
      out['subMood_week'] = [
        for (final d in week) history.where((e) => dateOnly(e.at) == d).firstOrNull?.mood ?? 0,
      ].join(',');
    }
  }

  if (!app.activeIsHandler) {
    put('review', titles['review']!, detail: l.widgetHandlerOnly);
  } else {
    final reviews = app.pendingReviews.length;
    final proposals = app.proposals.length;
    put('review', titles['review']!,
        value: '${reviews + proposals}',
        detail: reviews + proposals == 0 ? l.widgetAllDone : '',
        foot: reviews > 0 ? l.homePendingReviews(reviews) : '',
        foot2: proposals > 0 ? l.homeProposals(proposals) : '',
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
      detail: event == null ? l.widgetNoEvents : (details ? event.$2 : ''),
      route: Routes.calendar);
  out['countdown_month'] = event == null ? '' : l.widgetMonths.split(',')[event.$1.month - 1];
  out['countdown_num'] = event == null ? '' : '${event.$1.day}';
  // Android calcula los días que faltan, así el número no se queda viejo.
  out['countdown_epochDay'] =
      event == null ? '' : '${DateTime.utc(event.$1.year, event.$1.month, event.$1.day).millisecondsSinceEpoch ~/ 86400000}';
  out['countdown_today'] = l.widgetToday;
  out['countdown_tomorrow'] = l.widgetTomorrow;
  out['countdown_in'] = l.widgetInDays;
  return out;
}
