import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../Models/app_data.dart';
import '../Models/entities.dart';
import '../Models/member.dart';
import '../Models/util.dart';
import '../Services/storage_service.dart';

/// Motivos por los que una acción no se realiza. La UI los traduce.
enum ActionError { pausedRed, pausedYellow, insufficient, notAllowed, notAgreed }

class LevelInfo {
  const LevelInfo(this.level, this.progress, this.xp, this.xpForNext);
  final int level;
  final double progress; // 0..1 hacia el siguiente nivel
  final int xp, xpForNext;
}

/// Estado global de la app. Toda la lógica de negocio vive aquí (las pantallas solo pintan).
class AppController extends ChangeNotifier {
  AppController(this._storage, {AppData? initial}) {
    if (initial != null) {
      data = initial;
      loaded = true;
    }
  }

  static const int xpPerLevel = 100;

  final StorageService _storage;
  AppData data = AppData.seeded();
  bool loaded = false;
  bool locked = false;
  bool get lockEnabled => data.settings.pinHash != null || data.settings.biometric;
  int _externalScreens = 0;

  Settings get settings => data.settings;
  bool get needsSetup => !settings.onboarded;

  // ───────────── ciclo de vida ─────────────
  Future<void> load() async {
    data = await _storage.load();
    locked = lockEnabled;
    loaded = true;
    processMissed();
    notifyListeners();
  }

  /// Sustituye los datos por los que resultan de sincronizar con la pareja.
  void applyRemote(AppData next) {
    data = next;
    notifyListeners();
    _storage.save(data);
  }

  void commit() {
    notifyListeners();
    _storage.save(data);
  }

  // ───────────── personalización ─────────────
  String? get localeCode => settings.locale.isEmpty ? null : settings.locale;
  void setLocale(String code) {
    settings.locale = code;
    commit();
  }

  void setSeed(int seed) {
    settings.seed = seed;
    commit();
  }

  void setFontStyle(String style) {
    settings.fontStyle = style;
    commit();
  }

  /// Mascota que se está viendo (solo en esta sesión del Dom). Nulo = la primera.
  String? focusPetId;

  void setFocusPet(String id) {
    focusPetId = id;
    notifyListeners();
  }

  void setTextSize(String size) {
    settings.textSize = size;
    commit();
  }

  void setThemeMode(String mode) {
    settings.themeMode = mode;
    commit();
  }

  void rename({String? dynamicName, String? points, String? handler, String? pet}) {
    if (dynamicName != null) settings.dynamicName = dynamicName;
    void t(String k, String? v) {
      if (v == null) return;
      v.trim().isEmpty ? settings.terms.remove(k) : settings.terms[k] = v.trim();
    }

    t('points', points);
    t('handler', handler);
    t('pet', pet);
    commit();
  }

  void setSafewords({required String red, required String yellow}) {
    settings.safeword = red.trim();
    settings.safewordYellow = yellow.trim();
    commit();
  }

  // ───────────── miembros ─────────────
  List<Member> get members => data.members;

  Member? memberById(String id) {
    for (final m in data.members) {
      if (m.id == id) return m;
    }
    return null;
  }

  String nameOf(String id) => memberById(id)?.display ?? '—';

  Member? get activeMember {
    final m = memberById(settings.activeMemberId);
    return m ?? (data.members.isEmpty ? null : data.members.first);
  }

  /// Solo quien guía (Handler / switch) crea tareas y fija puntos.
  bool get activeIsHandler => activeMember?.isHandlerLike ?? false;

  List<Member> get petLike => data.members.where((m) => m.isPetLike).toList();

  void setActiveMember(String id) {
    settings.activeMemberId = id;
    commit();
  }

  void addMember(Member m) {
    data.members.add(m);
    if (settings.activeMemberId.isEmpty) settings.activeMemberId = m.id;
    commit();
  }

  void updateMember(Member m) => commit();

  void removeMember(String id) {
    data.members.removeWhere((m) => m.id == id);
    data.ledger.removeWhere((e) => e.memberId == id);
    data.trainingLogs.removeWhere((e) => e.memberId == id);
    data.checkIns.removeWhere((e) => e.memberId == id);
    data.journal.removeWhere((e) => e.authorId == id);
    data.messages.removeWhere((e) => e.authorId == id);
    data.consentAnswers.remove(id);
    for (final t in data.tasks) {
      if (t.assigneeId == id) t.assigneeId = '';
    }
    if (settings.activeMemberId == id) settings.activeMemberId = '';
    commit();
  }

  /// Termina la configuración inicial con las personas y recompensas de ejemplo ya traducidas.
  /// Guarda el vínculo de esta cuenta con una dinámica del servidor.
  void linkDynamic(String id) {
    settings.dynamicId = id;
    commit();
  }

  /// Entrar con una cuenta que ya tiene dinámica: los datos llegan al sincronizar por primera vez.
  void restoreFromDynamic({required String dynamicId, required String dynamicName, required String memberId, required String locale}) {
    data = AppData.seeded();
    settings
      ..dynamicId = dynamicId
      ..dynamicName = dynamicName
      ..activeMemberId = memberId
      ..locale = locale
      ..onboarded = true
      ..lastPenaltyDay = dayKey(DateTime.now());
    commit();
  }

  void completeSetup({
    required String dynamicName,
    required List<Member> people,
    required List<Reward> starterRewards,
    required String locale,
    required String safewordRed,
    required String safewordYellow,
    String dynamicId = '',
  }) {
    settings.dynamicId = dynamicId;
    settings.dynamicName = dynamicName.trim();
    settings.locale = locale;
    settings.safeword = safewordRed;
    settings.safewordYellow = safewordYellow;
    data.members
      ..clear()
      ..addAll(people);
    data.rewards
      ..clear()
      ..addAll(starterRewards);
    settings.activeMemberId = people.isEmpty ? '' : people.first.id;
    settings.onboarded = true;
    settings.lastPenaltyDay = dayKey(DateTime.now());
    commit();
  }

  // ───────────── semáforo / pausa ─────────────
  PauseState? get pause => settings.pause;
  bool get isRed => pause?.level == 'red';
  bool get isPaused => pause != null;

  /// Cualquier persona puede pausar al instante. Reanudar es una decisión consciente.
  void setPause(String level, {String note = ''}) {
    settings.pause = PauseState(level: level, byId: activeMember?.id ?? '', note: note);
    commit();
  }

  void resume() {
    // Los plazos que vencieron durante la pausa quedan perdonados antes de reanudar.
    processMissed();
    settings.pause = null;
    commit();
  }

  /// Rojo bloquea casi todo; amarillo bloquea solo lo "estricto" (correcciones/descuentos).
  ActionError? blocked({bool strict = false}) {
    if (pause == null) return null;
    if (isRed) return ActionError.pausedRed;
    return strict ? ActionError.pausedYellow : null;
  }

  // ───────────── puntos ─────────────
  int balance(String memberId) => data.ledger.where((e) => e.memberId == memberId).fold(0, (a, e) => a + e.delta);

  int earned(String memberId, {DateTime? since}) => data.ledger
      .where((e) => e.memberId == memberId && e.delta > 0 && (since == null || !e.at.isBefore(since)))
      .fold(0, (a, e) => a + e.delta);

  int penalized(String memberId, {DateTime? since}) => data.ledger
      .where((e) => e.memberId == memberId && e.kind == 'penalty' && (since == null || !e.at.isBefore(since)))
      .fold(0, (a, e) => a + e.delta.abs());

  /// Nivel según los puntos ganados en total (100 por nivel).
  LevelInfo level(String memberId) {
    final xp = earned(memberId);
    final lvl = xp ~/ xpPerLevel + 1;
    final into = xp % xpPerLevel;
    return LevelInfo(lvl, into / xpPerLevel, into, xpPerLevel);
  }

  List<LedgerEntry> ledgerOf(String memberId) =>
      data.ledger.where((e) => e.memberId == memberId).toList()..sort((a, b) => b.at.compareTo(a.at));

  /// Ajuste manual del Dom: sube o baja los puntos de alguien sin pasar por una tarea.
  /// Devuelve false si quien llama no es Dom o la cantidad no vale.
  bool adjustPoints(String memberId, int delta, String reason) {
    if (!activeIsHandler || delta == 0) return false;
    addLedger(memberId, delta.clamp(-9999, 9999), reason.trim().isEmpty ? 'Ajuste' : reason.trim());
    return true;
  }

  void addLedger(String memberId, int delta, String reason, {String kind = 'manual', String category = ''}) {
    if (memberId.isEmpty || delta == 0) return;
    data.ledger.add(LedgerEntry(memberId: memberId, delta: delta, reason: reason, kind: kind, category: category));
    commit();
  }

  // ───────────── tareas ─────────────
  /// Quien guía crea tareas activas. Quien obedece solo propone (queda pendiente del Dom).
  void addTask(TaskItem t) {
    if (!activeIsHandler) {
      t.proposed = true;
      t.penalty = 0;
    }
    if (t.recurrence == 'once') t.dueDay ??= dateOnly(DateTime.now());
    data.tasks.add(t);
    commit();
  }

  /// Se llama con la ruta de una imagen que ya no usa ninguna tarea, para borrarla del almacenamiento.
  void Function(String path)? onImageOrphaned;

  void deleteTask(String id) {
    final path = data.tasks.where((t) => t.id == id).map((t) => t.imagePath).firstOrNull ?? '';
    data.tasks.removeWhere((t) => t.id == id);
    commit();
    if (path.isNotEmpty) onImageOrphaned?.call(path);
  }

  void acceptProposal(TaskItem t, {required int points, required int penalty, bool extra = false}) {
    t
      ..proposed = false
      ..points = points
      ..penalty = extra ? 0 : penalty
      ..extra = extra;
    commit();
  }

  List<TaskItem> get proposals => data.tasks.where((t) => t.proposed).toList();

  List<TaskItem> tasksOn(String memberId, DateTime day, {required bool extra}) => data.tasks
      .where((t) => t.assigneeId == memberId && t.extra == extra && t.isDueOn(day))
      .toList();

  /// Marca una tarea como hecha. Devuelve el motivo del bloqueo o null.
  ActionError? completeTask(TaskItem t, {String note = '', DateTime? day}) {
    final b = blocked();
    if (b != null) return b;
    final d = day ?? DateTime.now();
    if (t.completionOn(d) != null) return null;
    // si ya se había marcado como no cumplida, se devuelve el descuento al cumplirla tarde
    t.completions.removeWhere((c) => c.day == dayKey(d) && (c.status == 'rejected'));
    final c = Completion(day: dayKey(d), note: note, status: t.needsReview ? 'pending' : 'approved');
    t.completions.add(c);
    if (!t.needsReview) _award(t);
    commit();
    return null;
  }

  void _award(TaskItem t) {
    data.ledger.add(LedgerEntry(
      memberId: t.assigneeId,
      delta: t.points,
      reason: t.title,
      kind: t.extra ? 'extra' : 'task',
      category: t.category,
    ));
  }

  void undoCompletion(TaskItem t, Completion c) {
    if (c.status == 'approved' && t.points != 0) {
      data.ledger.add(LedgerEntry(
          memberId: t.assigneeId, delta: -t.points, reason: t.title, kind: 'manual', category: t.category));
    }
    t.completions.removeWhere((x) => x.id == c.id);
    commit();
  }

  void reviewCompletion(TaskItem t, Completion c, bool approve) {
    if (c.status != 'pending') return;
    c.status = approve ? 'approved' : 'rejected';
    if (approve) _award(t);
    commit();
  }

  // ───────── pruebas en foto ─────────

  void addDeviceKey(DeviceKey k) {
    if (data.deviceKeys.any((x) => x.id == k.id && x.publicKey == k.publicKey)) return;
    data.deviceKeys
      ..removeWhere((x) => x.id == k.id)
      ..add(k);
    commit();
  }

  /// Borra la clave de un dispositivo propio que ya no se usa.
  void removeDeviceKey(DeviceKey k) {
    if (k.authorId != activeMember?.id) return;
    data.deviceKeys.removeWhere((x) => x.id == k.id);
    commit();
  }

  void setKeyTrusted(String publicKey, bool trusted) {
    trusted ? settings.trustedKeys.add(publicKey) : settings.trustedKeys.remove(publicKey);
    commit();
  }

  /// Solo avisa a quien ya usa la verificación: si algún destinatario no está comprobado.
  bool hasUnverifiedRecipient(String thisDeviceKey) =>
      settings.trustedKeys.isNotEmpty &&
      proofRecipients().any((k) => k.publicKey != thisDeviceKey && !settings.trustedKeys.contains(k.publicKey));

  /// Dispositivos que podrán abrir una prueba mía: los míos y los de quien guía.
  List<DeviceKey> proofRecipients() {
    final me = activeMember?.id;
    return data.deviceKeys.where((k) {
      final m = memberById(k.authorId);
      return m != null && (m.id == me || m.isHandlerLike);
    }).toList();
  }

  bool get partnerCanReceiveProof => proofRecipients().any((k) => k.authorId != activeMember?.id);

  /// Marca la tarea como hecha con su prueba. Devuelve el motivo del bloqueo o null.
  ActionError? submitProof(TaskItem t, Proof p, {DateTime? day}) {
    final error = completeTask(t, day: day);
    if (error != null) return error;
    final c = t.completionOn(day ?? DateTime.now());
    if (c == null) return ActionError.notAllowed;
    p.completionId = c.id;
    data.proofs.add(p);
    commit();
    return null;
  }

  Proof? proofOf(Completion c) => data.proofs.where((p) => p.completionId == c.id && !p.expired()).lastOrNull;

  /// Solo quien la envió puede borrar su foto.
  void deleteProof(Proof p) {
    if (p.authorId != activeMember?.id) return;
    data.proofs.removeWhere((x) => x.id == p.id);
    commit();
  }

  /// Retira mis pruebas caducadas (el servidor hace lo mismo por su cuenta).
  void purgeExpiredProofs({DateTime? now}) {
    final before = data.proofs.length;
    data.proofs.removeWhere((p) => p.authorId == activeMember?.id && p.expired(now));
    if (data.proofs.length != before) commit();
  }

  List<(TaskItem, Completion)> get pendingReviews => [
        for (final t in data.tasks)
          for (final c in t.completions)
            if (c.status == 'pending') (t, c),
      ];

  /// Descuenta GPP por obligatorias no cumplidas: las de días ya terminados y las de hoy cuya hora límite
  /// ya pasó. Los días y plazos en pausa quedan perdonados. Se puede llamar muchas veces sin duplicar descuentos.
  void processMissed({DateTime? now}) {
    final at = now ?? DateTime.now();
    final today = dateOnly(at);
    final last = DateTime.tryParse(settings.lastPenaltyDay);
    if (last == null) {
      settings.lastPenaltyDay = dayKey(today);
      return;
    }
    var d = dateOnly(last);
    var changed = false;
    while (d.isBefore(today)) {
      if (!isPaused) {
        for (final t in data.tasks) {
          if (_skipPenalty(t, d)) continue;
          _penalize(t, d, DateTime(d.year, d.month, d.day, 23, 59));
        }
      }
      d = d.add(const Duration(days: 1));
      changed = true;
    }
    // Plazos de hoy: vencen a su hora, sin esperar al final del día.
    var changedToday = false;
    for (final t in data.tasks) {
      final deadline = t.deadlineOn(today);
      if (deadline == null || at.isBefore(deadline) || _skipPenalty(t, today)) continue;
      if (isPaused) {
        t.completions.add(Completion(id: 'excused:${t.id}:${dayKey(today)}', day: dayKey(today), status: 'excused'));
      } else {
        _penalize(t, today, deadline);
      }
      changedToday = true;
    }
    if (changed) settings.lastPenaltyDay = dayKey(today);
    if (changed || changedToday) commit();
  }

  /// Una tarea no se descuenta si es extra, no tiene descuento, no tenía dueño, aún no existía,
  /// no tocaba ese día o ya está cumplida, descontada o perdonada.
  bool _skipPenalty(TaskItem t, DateTime d) =>
      t.extra ||
      t.penalty <= 0 ||
      t.assigneeId.isEmpty ||
      dateOnly(t.createdAt).isAfter(d) ||
      !t.isDueOn(d) ||
      t.completionOn(d) != null ||
      t.missedOn(d) ||
      t.excusedOn(d);

  void _penalize(TaskItem t, DateTime d, DateTime when) {
    // ids fijos: si dos móviles calculan el mismo descuento, al fusionar queda uno solo
    final penaltyId = 'penalty:${t.id}:${dayKey(d)}';
    t.completions.add(Completion(id: 'missed:${t.id}:${dayKey(d)}', day: dayKey(d), status: 'missed'));
    if (data.ledger.any((e) => e.id == penaltyId)) return;
    data.ledger.add(LedgerEntry(
      id: penaltyId,
      memberId: t.assigneeId,
      delta: -t.penalty,
      reason: t.title,
      kind: 'penalty',
      category: t.category,
      at: when,
    ));
  }

  /// Perdona un descuento ya aplicado (solo quien guía).
  void forgive(TaskItem t, Completion c) {
    if (c.status != 'missed') return;
    t.completions.removeWhere((x) => x.id == c.id);
    data.ledger.add(LedgerEntry(
        memberId: t.assigneeId, delta: t.penalty, reason: t.title, kind: 'manual', category: t.category));
    commit();
  }

  // ───────────── recompensas ─────────────
  /// Quien guía crea premios con su coste. Quien obedece solo los sugiere.
  void addReward(Reward r) {
    r.authorId = activeMember?.id ?? '';
    if (!activeIsHandler) r.proposed = true;
    data.rewards.add(r);
    commit();
  }

  List<Reward> get activeRewards => data.rewards.where((r) => !r.proposed).toList();
  List<Reward> get rewardProposals => data.rewards.where((r) => r.proposed).toList();

  void acceptRewardProposal(Reward r, {required int cost}) {
    if (!activeIsHandler) return;
    r
      ..proposed = false
      ..cost = cost;
    commit();
  }

  /// Solo quien guía cambia un premio ya creado.
  void editReward(Reward r, {required String title, required int cost, required String emoji}) {
    if (!activeIsHandler) return;
    r
      ..title = title
      ..cost = cost
      ..emoji = emoji;
    commit();
  }

  void addRewardNote(Reward r, String text) {
    final me = activeMember;
    if (me == null || text.trim().isEmpty) return;
    r.notes.add(Note(authorId: me.id, text: text.trim()));
    commit();
  }

  // ───────────── consecuencias pactadas ─────────────
  /// Quien guía las crea ya con puntos e intensidad. Quien obedece solo las sugiere (sin descuento).
  void addConsequence(Consequence c) {
    c.authorId = activeMember?.id ?? '';
    if (!activeIsHandler) {
      c.proposed = true;
      c.penalty = 0;
    }
    data.consequences.add(c);
    commit();
  }

  List<Consequence> get consequenceProposals => data.consequences.where((c) => c.proposed).toList();

  void acceptConsequenceProposal(Consequence c, {required int penalty, required int intensity}) {
    if (!activeIsHandler) return;
    c
      ..proposed = false
      ..penalty = penalty
      ..intensity = intensity;
    commit();
  }

  /// Solo quien guía. Si cambia lo pactado (texto, puntos o intensidad) hay que volver a aceptarlo:
  /// nadie queda comprometido a algo distinto de lo que aceptó. Devuelve true si se retiraron aceptaciones.
  bool editConsequence(Consequence c,
      {required String title, required String description, required int penalty, required int intensity}) {
    if (!activeIsHandler) return false;
    final changed = c.title != title || c.description != description || c.penalty != penalty || c.intensity != intensity;
    if (!changed) return false;
    final hadAgreement = c.agreedBy.isNotEmpty;
    c
      ..title = title
      ..description = description
      ..penalty = penalty
      ..intensity = intensity
      ..agreedBy = [];
    commit();
    return hadAgreement;
  }

  void deleteConsequence(String id) {
    data.consequences.removeWhere((c) => c.id == id);
    commit();
  }

  void addConsequenceNote(Consequence c, String text) {
    final me = activeMember;
    if (me == null || text.trim().isEmpty) return;
    c.notes.add(Note(authorId: me.id, text: text.trim()));
    commit();
  }

  /// Solo cada persona acepta por sí misma una consecuencia (o retira su aceptación).
  void setConsequenceAgreement(Consequence c, String memberId, {required bool agree}) {
    agree ? (c.agreedBy.contains(memberId) ? null : c.agreedBy.add(memberId)) : c.agreedBy.remove(memberId);
    commit();
  }

  /// Aplica una consecuencia: solo quien guía, solo si la persona la aceptó antes y nunca en pausa.
  ActionError? applyConsequence(Consequence c, String memberId) {
    if (!activeIsHandler) return ActionError.notAllowed;
    final b = blocked(strict: true);
    if (b != null) return b;
    if (c.proposed || !c.agreedBy.contains(memberId)) return ActionError.notAgreed;
    if (c.penalty > 0) {
      data.ledger.add(LedgerEntry(memberId: memberId, delta: -c.penalty, reason: c.title, kind: 'penalty'));
    }
    commit();
    return null;
  }

  void deleteReward(String id) {
    data.rewards.removeWhere((r) => r.id == id);
    commit();
  }

  ActionError? redeem(String memberId, Reward r) {
    final b = blocked();
    if (b != null) return b;
    if (balance(memberId) < r.cost) return ActionError.insufficient;
    data.ledger.add(LedgerEntry(memberId: memberId, delta: -r.cost, reason: r.title, kind: 'redeem'));
    commit();
    return null;
  }

  /// Deshace el último canje de ese premio y devuelve los puntos.
  void undoRedeem(String memberId, Reward r) {
    final i = data.ledger.lastIndexWhere(
        (e) => e.kind == 'redeem' && e.memberId == memberId && e.reason == r.title && e.delta == -r.cost);
    if (i < 0) return;
    data.ledger.removeAt(i);
    commit();
  }

  // ───────────── entrenamiento ─────────────
  List<Command> commandsFor(String memberId) =>
      data.commands.where((c) => c.memberIds.isEmpty || c.memberIds.contains(memberId)).toList();

  void addCommand(Command c) {
    data.commands.add(c);
    commit();
  }

  void deleteCommand(String id) {
    data.commands.removeWhere((c) => c.id == id);
    data.trainingLogs.removeWhere((l) => l.commandId == id);
    commit();
  }

  /// 0..1 según los últimos 5 intentos (con pocos intentos el máximo está limitado).
  double mastery(String commandId, String memberId) {
    final logs = data.trainingLogs.where((l) => l.commandId == commandId && l.memberId == memberId).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    if (logs.isEmpty) return 0;
    final recent = logs.take(5).toList();
    final score = recent.fold(0, (a, l) => a + l.result);
    final cap = (recent.length / 5).clamp(0.2, 1.0);
    return (score / (recent.length * 2)) * cap;
  }

  ActionError? logTraining(Command c, String memberId, int result, {String note = ''}) {
    final b = blocked();
    if (b != null) return b;
    data.trainingLogs.add(TrainingLog(commandId: c.id, memberId: memberId, result: result, note: note));
    if (result == 2 && c.points > 0) {
      data.ledger.add(LedgerEntry(
          memberId: memberId, delta: c.points, reason: c.name, kind: 'training', category: 'training'));
    }
    commit();
    return null;
  }

  /// Deshace el último registro de entrenamiento: quita el registro y los puntos que dio.
  void undoTraining(TrainingLog log, Command c) {
    data.trainingLogs.removeWhere((x) => x.id == log.id);
    if (log.result == 2 && c.points > 0) {
      final i = data.ledger.lastIndexWhere(
          (e) => e.kind == 'training' && e.memberId == log.memberId && e.reason == c.name && e.delta == c.points);
      if (i >= 0) data.ledger.removeAt(i);
    }
    commit();
  }

  // ───────────── estadísticas para el resumen ─────────────
  /// Saldo acumulado al final de cada uno de los últimos [days] días.
  List<int> balanceSeries(String memberId, int days, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final entries = data.ledger.where((e) => e.memberId == memberId).toList();
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final end = today.subtract(Duration(days: i)).add(const Duration(days: 1));
          return entries.where((e) => e.at.isBefore(end)).fold(0, (a, e) => a + e.delta);
        }(),
    ];
  }

  /// % de obligatorias cumplidas por día (null si ese día no tocaba ninguna). Más antiguo primero.
  List<double?> complianceSeries(String memberId, int days, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final tasks = data.tasks.where((t) => t.assigneeId == memberId && t.mandatory).toList();
    return [
      for (var i = days - 1; i >= 0; i--)
        () {
          final d = today.subtract(Duration(days: i));
          final due = tasks.where((t) => !dateOnly(t.createdAt).isAfter(d) && t.isDueOn(d)).toList();
          if (due.isEmpty) return null;
          final done = due.where((t) => t.completionOn(d) != null).length;
          // hoy todavía no ha terminado: no cuenta como fallo hasta cumplirlo todo
          if (i == 0 && done < due.length) return null;
          return done * 100 / due.length;
        }(),
    ];
  }

  /// Puntos ganados por categoría en el periodo.
  Map<String, int> earnedByCategory(String memberId, {DateTime? since}) {
    final out = <String, int>{};
    for (final e in data.ledger) {
      if (e.memberId != memberId || e.delta <= 0) continue;
      if (since != null && e.at.isBefore(since)) continue;
      final k = e.category.isEmpty ? 'other' : e.category;
      out[k] = (out[k] ?? 0) + e.delta;
    }
    return out;
  }

  int extrasDone(String memberId, {DateTime? since}) => data.ledger
      .where((e) => e.memberId == memberId && e.kind == 'extra' && (since == null || !e.at.isBefore(since)))
      .length;

  int extrasOffered(String memberId, int days, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    var n = 0;
    for (final t in data.tasks.where((t) => t.assigneeId == memberId && t.extra)) {
      for (var i = 0; i < days; i++) {
        final d = today.subtract(Duration(days: i));
        if (!dateOnly(t.createdAt).isAfter(d) && t.isDueOn(d)) n++;
      }
    }
    return n;
  }

  // ───────────── check-in y diario ─────────────
  void addCheckIn(CheckIn c) {
    data.checkIns.add(c);
    commit();
  }

  /// Ánimo (1-5) de un día: media de los check-in de esa persona ese día, o null si no hubo.
  int? moodOnDay(String memberId, DateTime day) {
    final k = dayKey(day);
    final list = data.checkIns.where((c) => c.memberId == memberId && dayKey(c.at) == k).toList();
    if (list.isEmpty) return null;
    return (list.fold(0, (a, c) => a + c.mood) / list.length).round().clamp(1, 5);
  }

  List<CheckIn> checkInsOf(String memberId) =>
      data.checkIns.where((c) => c.memberId == memberId).toList()..sort((a, b) => b.at.compareTo(a.at));

  /// Las notas privadas solo las ve quien las escribió; las compartidas, todas las personas.
  List<JournalEntry> journalFor(String viewerId) =>
      data.journal.where((e) => e.authorId == viewerId || e.shared).toList()..sort((a, b) => b.at.compareTo(a.at));

  void addJournal(JournalEntry e) {
    data.journal.add(e);
    commit();
  }

  /// Solo la autora o el autor edita su nota. Al hacer privada una nota compartida se borra
  /// la compartida (el borrado sí llega al móvil de la otra persona) y queda una copia privada
  /// con otro id: la base de datos no puede avisar de que una fila dejó de ser visible.
  void editJournal(JournalEntry e, {required String title, required String text, bool? shared}) {
    if (e.authorId != activeMember?.id) return;
    if (shared == false && e.shared) {
      data.journal.removeWhere((x) => x.id == e.id);
      data.journal.add(JournalEntry(authorId: e.authorId, title: title, text: text, shared: false, at: e.at));
    } else {
      e.title = title;
      e.text = text;
      if (shared != null) e.shared = shared;
    }
    commit();
  }

  void deleteJournal(JournalEntry e) {
    if (e.authorId != activeMember?.id) return;
    data.journal.removeWhere((x) => x.id == e.id);
    commit();
  }


  // ───────────── chat ─────────────
  /// Mensajes de la dinámica, del más antiguo al más reciente. Los ven todas las personas del grupo.
  List<ChatMessage> get chat => [...data.messages]..sort((a, b) => a.at.compareTo(b.at));

  /// Envía un mensaje como la persona activa. El chat sigue abierto durante una pausa: hablar nunca se bloquea.
  void sendMessage(String text) {
    final me = activeMember;
    final t = text.trim();
    if (me == null || t.isEmpty) return;
    data.messages.add(ChatMessage(authorId: me.id, text: t));
    settings.chatSeen[me.id] = DateTime.now().toIso8601String();
    commit();
  }

  /// Solo quien lo escribió puede borrar un mensaje.
  void deleteMessage(ChatMessage m) {
    if (m.authorId != activeMember?.id) return;
    data.messages.removeWhere((x) => x.id == m.id);
    commit();
  }

  /// Mensajes de otras personas posteriores a la última vez que se abrió el chat en este dispositivo.
  int get unreadMessages {
    final me = activeMember?.id;
    final seen = DateTime.tryParse(settings.chatSeen[me] ?? '');
    return data.messages.where((m) => m.authorId != me && (seen == null || m.at.isAfter(seen))).length;
  }

  void markChatSeen() {
    final me = activeMember?.id;
    if (me == null || unreadMessages == 0) return;
    settings.chatSeen[me] = DateTime.now().toIso8601String();
    commit();
  }

  // ───────────── consentimiento ─────────────
  void addConsentItem(ConsentItem i) {
    data.consentItems.add(i);
    commit();
  }

  void deleteConsentItem(String id) {
    data.consentItems.removeWhere((i) => i.id == id);
    for (final a in data.consentAnswers.values) {
      a.remove(id);
    }
    commit();
  }

  /// 0 no · 1 quizá · 2 sí. Solo cada persona responde por sí misma.
  void setConsent(String memberId, String itemId, int level) {
    (data.consentAnswers[memberId] ??= {})[itemId] = level;
    commit();
  }

  int? consentOf(String memberId, String itemId) => data.consentAnswers[memberId]?[itemId];

  /// Resultado conjunto: 'no' si alguien dijo no, 'pending' si falta alguien, 'maybe' o 'yes'.
  String consentStatus(String itemId) {
    final levels = [for (final m in data.members) consentOf(m.id, itemId)];
    if (levels.isEmpty) return 'pending';
    if (levels.contains(0)) return 'no';
    if (levels.contains(null)) return 'pending';
    return levels.contains(1) ? 'maybe' : 'yes';
  }

  // ───────────── protocolos y contrato ─────────────
  /// Solo quien guía redacta o cambia protocolos.
  ActionError? addRule(Rule r) {
    if (!activeIsHandler) return ActionError.notAllowed;
    data.rules.add(r);
    commit();
    return null;
  }

  /// Si cambia el texto sube la versión, se guarda la anterior y todas las personas deben volver a aceptar.
  ActionError? editRule(Rule r, {required String title, required String text}) {
    if (!activeIsHandler) return ActionError.notAllowed;
    if (text != r.text) {
      r.history.add(RuleVersion(version: r.version, text: r.text));
      r.version += 1;
      r.acceptedBy = [];
    }
    r
      ..title = title
      ..text = text;
    commit();
    return null;
  }

  void deleteRule(String id) {
    if (!activeIsHandler) return;
    data.rules.removeWhere((r) => r.id == id);
    commit();
  }

  void acceptRule(Rule r, String memberId) {
    if (!r.acceptedBy.contains(memberId)) {
      r.acceptedBy.add(memberId);
      commit();
    }
  }

  List<Rule> pendingRulesFor(String memberId) => data.rules.where((r) => !r.acceptedBy.contains(memberId)).toList();

  // ───────────── accesorios ─────────────
  static const int cleanEveryDays = 14;

  void addGear(GearItem g) {
    data.gear.add(g);
    commit();
  }

  void deleteGear(String id) {
    data.gear.removeWhere((g) => g.id == id);
    commit();
  }

  void markCleaned(GearItem g, {DateTime? now}) {
    g.lastCleaned = now ?? DateTime.now();
    commit();
  }

  bool needsCleaning(GearItem g, {DateTime? now}) {
    final last = g.lastCleaned;
    if (last == null) return true;
    return dateOnly(now ?? DateTime.now()).difference(dateOnly(last)).inDays >= cleanEveryDays;
  }

  // ───────────── escenas ─────────────
  void addScene(Scene s) {
    data.scenes.add(s);
    commit();
  }

  void deleteScene(String id) {
    data.scenes.removeWhere((s) => s.id == id);
    commit();
  }

  /// Marca la escena como hecha con su valoración y cómo fue. No se puede con la pausa roja.
  ActionError? completeScene(Scene s, {required int rating, String log = ''}) {
    if (isRed) return ActionError.pausedRed;
    s
      ..status = 'done'
      ..rating = rating.clamp(0, 5)
      ..log = log;
    commit();
    return null;
  }

  void cancelScene(Scene s) {
    s.status = 'cancelled';
    commit();
  }

  void setAftercareDone(Scene s, bool done) {
    s.aftercareDone = done;
    commit();
  }

  /// Escenas ordenadas por fecha: próximas (planificadas desde hoy) y pasadas.
  List<Scene> upcomingScenes({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    return data.scenes.where((s) => s.status == 'planned' && !dateOnly(s.date).isBefore(today)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<Scene> pastScenes({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    return data.scenes.where((s) => s.status != 'planned' || dateOnly(s.date).isBefore(today)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ───────────── calendario ─────────────
  List<Scene> scenesOn(DateTime d) =>
      data.scenes.where((s) => s.status != 'cancelled' && dayKey(s.date) == dayKey(d)).toList();

  /// Tareas puntuales (de una sola vez) con fecha ese día.
  List<TaskItem> onceTasksOn(DateTime d) =>
      data.tasks.where((t) => !t.proposed && t.recurrence == 'once' && t.dueDay != null && dayKey(t.dueDay!) == dayKey(d)).toList();

  // ───────────── seguridad de la app ─────────────
  void setPin(String? pin) {
    if (pin == null) {
      settings.pinHash = null;
      settings.pinSalt = null;
      if (!settings.biometric) locked = false;
    } else {
      final salt = PinService.newSalt();
      settings.pinSalt = salt;
      settings.pinHash = PinService.hash(pin, salt);
    }
    commit();
  }

  bool tryUnlock(String pin) {
    if (settings.pinHash == null || PinService.hash(pin, settings.pinSalt ?? '') == settings.pinHash) {
      locked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  void lockNow() {
    if (lockEnabled && !locked && _externalScreens == 0) {
      locked = true;
      notifyListeners();
    }
  }

  void setBiometric(bool on) {
    settings.biometric = on;
    if (!lockEnabled) locked = false;
    commit();
  }

  void setWidgetDetails(bool on) {
    settings.widgetDetails = on;
    commit();
  }

  void unlockWithBiometrics() {
    if (!settings.biometric) return;
    locked = false;
    notifyListeners();
  }

  /// Para la cámara o la galería: salir un momento a ellas no bloquea la app,
  /// pero si se tarda demasiado se bloquea al volver.
  Future<T> keepUnlocked<T>(Future<T> Function() action, {Duration limit = const Duration(minutes: 2)}) async {
    final start = DateTime.now();
    _externalScreens++;
    try {
      return await action();
    } finally {
      _externalScreens--;
      if (DateTime.now().difference(start) >= limit) lockNow();
    }
  }

  // ───────────── datos: exportar / importar / borrar ─────────────
  /// La copia nunca incluye el PIN.
  String exportJson() {
    final m = data.toJson();
    final s = Map<String, dynamic>.from(m['settings'] as Map)
      ..['pinHash'] = null
      ..['pinSalt'] = null
      ..['biometric'] = false
      ..['widgetDetails'] = false
      ..['trustedKeys'] = <String>[];
    m['settings'] = s;
    return const JsonEncoder.withIndent(' ').convert(m);
  }

  void importJson(String raw) {
    final parsed = AppData.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    final keepPin = (settings.pinHash, settings.pinSalt);
    final keepBiometric = settings.biometric;
    final keepWidgetDetails = settings.widgetDetails;
    final keepTrusted = settings.trustedKeys;
    data = parsed;
    data.settings.pinHash = keepPin.$1;
    data.settings.pinSalt = keepPin.$2;
    data.settings.biometric = keepBiometric;
    data.settings.widgetDetails = keepWidgetDetails;
    data.settings.trustedKeys = keepTrusted;
    commit();
  }

  Future<void> wipeAll() async {
    await _storage.wipe();
    data = AppData.seeded();
    locked = false;
    notifyListeners();
  }
}
