import '../Controllers/app_controller.dart';
import '../Models/app_data.dart';
import '../Models/entities.dart';
import '../Models/member.dart';
import '../Models/util.dart';
import '../l10n/app_localizations.dart';
import 'home_widgets.dart';
import 'storage_service.dart';

/// Datos inventados para las vistas previas, pasados por el mismo cálculo que los reales.
/// El controlador es de usar y tirar: no se guarda nada.
Map<String, String> widgetSampleData(AppLocalizations l,
    {required bool details, Map<String, String> terms = const {}, DateTime? now}) {
  final at = now ?? DateTime.now();
  final today = dateOnly(at);
  DateTime ago(int days, [int hour = 10]) => DateTime(today.year, today.month, today.day - days, hour, 15);

  final data = AppData.seeded();
  data.members.addAll([
    Member(id: 'guide', name: 'Alex', role: MemberRole.handler, title: 'dominant'),
    Member(id: 'sub', name: 'Sam', role: MemberRole.pet),
  ]);
  TaskItem task(String title, {int minutes = -1, int points = 10}) =>
      TaskItem(title: title, assigneeId: 'sub', dueMinutes: minutes, points: points, createdAt: ago(10));

  final breakfast = task(l.widgetSampleTask1, minutes: 21 * 60);
  final read = task(l.widgetSampleTask2, minutes: 18 * 60);
  final water = task(l.widgetSampleTask3)..completions.add(Completion(day: dayKey(today), status: 'approved'));
  // una semana casi redonda, con una prueba esperando revisión
  for (final t in [breakfast, read, water]) {
    for (var i = 1; i <= 6; i++) {
      if (i == 5 && t != water) continue;
      t.completions.add(Completion(day: dayKey(ago(i)), status: i == 1 && t == read ? 'pending' : 'approved'));
    }
  }
  data.tasks
    ..clear()
    ..addAll([breakfast, read, water]);
  data.rewards
    ..clear()
    ..add(Reward(title: l.widgetSampleReward, emoji: '🎬', cost: 160));
  data.ledger
    ..clear()
    ..addAll([
      for (final (days, delta) in [(6, 15), (5, 25), (4, 10), (3, 30), (2, 15), (1, 20), (0, 15)])
        LedgerEntry(memberId: 'sub', delta: delta, reason: '', kind: 'task', at: ago(days, 0)),
    ]);
  data.checkIns
    ..clear()
    ..addAll([
      for (final (days, mood) in [(0, 4), (1, 5), (2, 3), (4, 4), (5, 2), (6, 4)])
        CheckIn(memberId: 'sub', mood: mood, energy: 4, at: ago(days, 0)),
    ]);
  data.scenes
    ..clear()
    ..add(Scene(title: l.widgetSampleScene, date: DateTime(today.year, today.month, today.day + 5)));
  data.tasks.add(TaskItem(title: l.widgetSampleTask3, assigneeId: 'sub', proposed: true));
  data.settings
    ..activeMemberId = 'guide'
    ..onboarded = true
    ..widgetDetails = details
    ..terms.addAll(terms);

  return widgetData(AppController(StorageService(), initial: data), l, signedIn: true, now: at)
    // la cuenta atrás del ejemplo corre a cualquier hora
    ..['next_deadline'] = '${at.add(const Duration(hours: 1, minutes: 28)).millisecondsSinceEpoch}';
}
