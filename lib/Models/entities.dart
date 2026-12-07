import 'util.dart';

// ───────────────────────── Tareas y rituales ─────────────────────────

class Completion {
  Completion({String? id, required this.day, this.status = 'pending', this.note = '', DateTime? at})
      : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id;
  final String day; // yyyy-MM-dd
  String status; // pending | approved | rejected
  String note;
  final DateTime at;

  Map<String, dynamic> toJson() =>
      {'id': id, 'day': day, 'status': status, 'note': note, 'at': at.toIso8601String()};
  factory Completion.fromJson(Map<String, dynamic> j) => Completion(
      id: jStr(j, 'id'),
      day: jStr(j, 'day'),
      status: jStr(j, 'status', 'pending'),
      note: jStr(j, 'note'),
      at: jDate(j, 'at'));
}

class TaskItem {
  TaskItem({
    String? id,
    required this.title,
    this.description = '',
    this.category = 'routine',
    this.assigneeId = '',
    this.recurrence = 'daily', // once | daily | weekly | monthly
    this.weekdays = const [],
    this.monthDay = 0,
    this.imagePath = '',
    this.points = 1,
    this.extra = false, // true = opcional con bonus
    this.penalty = 0, // GPP que se descuentan si una obligatoria no se cumple
    this.requiresApproval = false,
    this.active = true,
    this.proposed = false, // propuesta de quien obedece, pendiente del Dom
    this.dueDay,
    this.dueMinutes = -1,
    this.requiresPhoto = false,
    DateTime? createdAt,
    List<Completion>? completions,
  })  : id = id ?? newId(),
        createdAt = createdAt ?? DateTime.now(),
        completions = completions ?? [];

  final String id;
  String title;
  String description;
  String category;
  String assigneeId;
  String recurrence;
  List<int> weekdays; // 1=lunes … 7=domingo
  String imagePath; // ruta en Supabase Storage; vacío = sin imagen
  int monthDay; // mensual: día del mes (1-31); 0 = el día en que se creó
  int points;
  bool extra;
  int penalty;
  bool requiresApproval;
  bool active;
  bool proposed;
  DateTime? dueDay;
  bool requiresPhoto; // pide una foto como prueba (siempre se revisa)
  int dueMinutes; // hora límite del día en minutos desde medianoche (0–1439); -1 = sin hora límite
  final DateTime createdAt;
  List<Completion> completions;

  bool get mandatory => !extra;
  bool get needsReview => requiresApproval || requiresPhoto;
  bool get hasDeadline => dueMinutes >= 0 && dueMinutes < 24 * 60;

  /// Momento exacto en que vence la tarea ese día, o null si no tiene hora límite.
  DateTime? deadlineOn(DateTime d) =>
      hasDeadline ? DateTime(d.year, d.month, d.day, dueMinutes ~/ 60, dueMinutes % 60) : null;

  bool isDueOn(DateTime d) {
    if (!active || proposed) return false;
    switch (recurrence) {
      case 'once':
        return dueDay != null && dayKey(dueDay!) == dayKey(d);
      case 'weekly':
        return weekdays.contains(d.weekday);
      case 'monthly':
        // En los meses más cortos toca el último día (el 31 cae el 28, 29 o 30).
        final target = monthDay > 0 ? monthDay : createdAt.day;
        return d.day == target.clamp(1, DateTime(d.year, d.month + 1, 0).day);
      default:
        return true;
    }
  }

  /// Próximo día (de hoy en adelante) en que toca; en las de una sola vez, su fecha aunque ya pasara.
  /// Solo esa próxima vez se puede adelantar: así no se acumulan puntos marcando semanas futuras.
  DateTime? nextDueDay(DateTime from) {
    if (!active || proposed) return null;
    if (recurrence == 'once') return dueDay == null ? null : dateOnly(dueDay!);
    for (var i = 0; i <= 62; i++) {
      final d = DateTime(from.year, from.month, from.day + i);
      if (isDueOn(d)) return d;
    }
    return null;
  }

  /// Cumplida (aprobada o pendiente de revisión) ese día.
  Completion? completionOn(DateTime d) {
    final k = dayKey(d);
    for (final c in completions) {
      if (c.day == k && (c.status == 'approved' || c.status == 'pending')) return c;
    }
    return null;
  }

  bool missedOn(DateTime d) => completions.any((c) => c.day == dayKey(d) && c.status == 'missed');

  /// Plazo perdonado por una pausa: ese día no se descuenta.
  bool excusedOn(DateTime d) => completions.any((c) => c.day == dayKey(d) && c.status == 'excused');

  /// Días consecutivos (de los días en que tocaba) con tarea cumplida.
  int streak(DateTime today) {
    var n = 0;
    var d = dateOnly(today);
    for (var i = 0; i < 400; i++) {
      if (isDueOn(d)) {
        if (completionOn(d) != null) {
          n++;
        } else if (i != 0) {
          break;
        }
      }
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'assigneeId': assigneeId,
        'recurrence': recurrence,
        'weekdays': weekdays,
        'monthDay': monthDay,
        'imagePath': imagePath,
        'points': points,
        'extra': extra,
        'penalty': penalty,
        'requiresApproval': requiresApproval,
        'active': active,
        'proposed': proposed,
        'dueDay': dueDay?.toIso8601String(),
        'dueMinutes': dueMinutes,
        'requiresPhoto': requiresPhoto,
        'createdAt': createdAt.toIso8601String(),
        'completions': completions.map((c) => c.toJson()).toList(),
      };
  factory TaskItem.fromJson(Map<String, dynamic> j) => TaskItem(
        id: jStr(j, 'id'),
        title: jStr(j, 'title'),
        description: jStr(j, 'description'),
        category: jStr(j, 'category', 'routine'),
        assigneeId: jStr(j, 'assigneeId'),
        recurrence: jStr(j, 'recurrence', 'daily'),
        weekdays: ((j['weekdays'] as List?) ?? const []).map((e) => (e as num).toInt()).toList(),
        monthDay: jInt(j, 'monthDay'),
        imagePath: jStr(j, 'imagePath'),
        points: jInt(j, 'points', 1),
        extra: jBool(j, 'extra'),
        penalty: jInt(j, 'penalty'),
        requiresApproval: jBool(j, 'requiresApproval'),
        active: jBool(j, 'active', true),
        proposed: jBool(j, 'proposed'),
        dueDay: jDateN(j, 'dueDay'),
        dueMinutes: jInt(j, 'dueMinutes', -1),
        requiresPhoto: j['requiresPhoto'] == true,
        createdAt: jDate(j, 'createdAt'),
        completions: jList(j, 'completions', Completion.fromJson),
      );
}

// ───────────────────────── Puntos ─────────────────────────

class LedgerEntry {
  LedgerEntry({
    String? id,
    required this.memberId,
    required this.delta,
    required this.reason,
    this.kind = 'manual', // task | extra | training | penalty | redeem | manual
    this.category = '',
    DateTime? at,
  })  : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id;
  final String memberId;
  final int delta;
  final String reason;
  final String kind;
  final String category;
  final DateTime at;
  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'delta': delta,
        'reason': reason,
        'kind': kind,
        'category': category,
        'at': at.toIso8601String()
      };
  factory LedgerEntry.fromJson(Map<String, dynamic> j) => LedgerEntry(
      id: jStr(j, 'id'),
      memberId: jStr(j, 'memberId'),
      delta: jInt(j, 'delta'),
      reason: jStr(j, 'reason'),
      kind: jStr(j, 'kind', 'manual'),
      category: jStr(j, 'category'),
      at: jDate(j, 'at'));
}

/// Comentario corto sobre un premio o una consecuencia.
class Note {
  Note({String? id, required this.authorId, required this.text, DateTime? at})
      : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id, authorId, text;
  final DateTime at;
  Map<String, dynamic> toJson() => {'id': id, 'authorId': authorId, 'text': text, 'at': at.toIso8601String()};
  factory Note.fromJson(Map<String, dynamic> j) =>
      Note(id: jStr(j, 'id'), authorId: jStr(j, 'authorId'), text: jStr(j, 'text'), at: jDate(j, 'at'));
}

class Reward {
  Reward({
    String? id,
    required this.title,
    this.description = '',
    this.emoji = '🦴',
    this.cost = 5,
    this.proposed = false,
    this.authorId = '',
    List<Note>? notes,
  })  : id = id ?? newId(),
        notes = notes ?? [];
  final String id;
  String title, description, emoji;
  int cost;
  bool proposed; // sugerido por quien obedece, pendiente de que el Dom ponga el coste
  String authorId;
  List<Note> notes;
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'emoji': emoji,
        'cost': cost,
        'proposed': proposed,
        'authorId': authorId,
        'notes': notes.map((n) => n.toJson()).toList(),
      };
  factory Reward.fromJson(Map<String, dynamic> j) => Reward(
      id: jStr(j, 'id'),
      title: jStr(j, 'title'),
      description: jStr(j, 'description'),
      emoji: jStr(j, 'emoji', '🦴'),
      cost: jInt(j, 'cost', 5),
      proposed: jBool(j, 'proposed'),
      authorId: jStr(j, 'authorId'),
      notes: jList(j, 'notes', Note.fromJson));
}

/// Corrección acordada de antemano (nunca improvisada). Solo se aplica si la persona la aceptó.
class Consequence {
  Consequence({
    String? id,
    required this.title,
    this.description = '',
    this.penalty = 0,
    this.intensity = 1,
    this.proposed = false,
    this.authorId = '',
    List<String>? agreedBy,
    List<Note>? notes,
  })  : id = id ?? newId(),
        agreedBy = agreedBy ?? [],
        notes = notes ?? [];
  final String id;
  String title, description;
  int penalty; // puntos que se restan (0 = ninguno)
  int intensity; // 1 suave – 3 fuerte
  bool proposed; // sugerida por quien obedece
  String authorId;
  List<String> agreedBy; // personas que la aceptaron de antemano
  List<Note> notes;
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'penalty': penalty,
        'intensity': intensity,
        'proposed': proposed,
        'authorId': authorId,
        'agreedBy': agreedBy,
        'notes': notes.map((n) => n.toJson()).toList(),
      };
  factory Consequence.fromJson(Map<String, dynamic> j) => Consequence(
      id: jStr(j, 'id'),
      title: jStr(j, 'title'),
      description: jStr(j, 'description'),
      penalty: jInt(j, 'penalty'),
      intensity: jInt(j, 'intensity', 1),
      proposed: jBool(j, 'proposed'),
      authorId: jStr(j, 'authorId'),
      agreedBy: jStrList(j, 'agreedBy'),
      notes: jList(j, 'notes', Note.fromJson));
}

// ───────────────────────── Entrenamiento ─────────────────────────

class Command {
  Command({
    String? id,
    required this.name,
    this.cue = '',
    this.description = '',
    this.category = 'Básico',
    this.points = 1,
    this.memberIds = const [],
  }) : id = id ?? newId();
  final String id;
  String name, cue, description, category;
  int points; // puntos por cada logro
  List<String> memberIds; // vacío = todos
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cue': cue,
        'description': description,
        'category': category,
        'points': points,
        'memberIds': memberIds
      };
  factory Command.fromJson(Map<String, dynamic> j) => Command(
      id: jStr(j, 'id'),
      name: jStr(j, 'name'),
      cue: jStr(j, 'cue'),
      description: jStr(j, 'description'),
      category: jStr(j, 'category', 'Básico'),
      points: jInt(j, 'points', 1),
      memberIds: jStrList(j, 'memberIds'));
}

class TrainingLog {
  TrainingLog(
      {String? id, required this.commandId, required this.memberId, required this.result, this.note = '', DateTime? at})
      : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id, commandId, memberId;
  final int result; // 0 falló · 1 a medias · 2 logrado
  final String note;
  final DateTime at;
  Map<String, dynamic> toJson() => {
        'id': id,
        'commandId': commandId,
        'memberId': memberId,
        'result': result,
        'note': note,
        'at': at.toIso8601String()
      };
  factory TrainingLog.fromJson(Map<String, dynamic> j) => TrainingLog(
      id: jStr(j, 'id'),
      commandId: jStr(j, 'commandId'),
      memberId: jStr(j, 'memberId'),
      result: jInt(j, 'result'),
      note: jStr(j, 'note'),
      at: jDate(j, 'at'));
}

// ───────────────────────── Protocolos / contrato ─────────────────────────

class RuleVersion {
  RuleVersion({required this.version, required this.text, DateTime? at}) : at = at ?? DateTime.now();
  final int version;
  final String text;
  final DateTime at;
  Map<String, dynamic> toJson() => {'version': version, 'text': text, 'at': at.toIso8601String()};
  factory RuleVersion.fromJson(Map<String, dynamic> j) =>
      RuleVersion(version: jInt(j, 'version', 1), text: jStr(j, 'text'), at: jDate(j, 'at'));
}

class Rule {
  Rule({
    String? id,
    required this.title,
    required this.text,
    this.category = 'General',
    this.version = 1,
    List<String>? appliesTo,
    List<String>? acceptedBy,
    List<RuleVersion>? history,
  })  : id = id ?? newId(),
        appliesTo = appliesTo ?? [],
        acceptedBy = acceptedBy ?? [],
        history = history ?? [];
  final String id;
  String title, text, category;
  int version;
  List<String> appliesTo; // miembros que deben aceptar (vacío = todos)
  List<String> acceptedBy;
  List<RuleVersion> history;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'text': text,
        'category': category,
        'version': version,
        'appliesTo': appliesTo,
        'acceptedBy': acceptedBy,
        'history': history.map((h) => h.toJson()).toList(),
      };
  factory Rule.fromJson(Map<String, dynamic> j) => Rule(
      id: jStr(j, 'id'),
      title: jStr(j, 'title'),
      text: jStr(j, 'text'),
      category: jStr(j, 'category', 'General'),
      version: jInt(j, 'version', 1),
      appliesTo: jStrList(j, 'appliesTo'),
      acceptedBy: jStrList(j, 'acceptedBy'),
      history: jList(j, 'history', RuleVersion.fromJson));
}

// ───────────────────────── Check-in y diario ─────────────────────────

class CheckIn {
  CheckIn({
    String? id,
    required this.memberId,
    this.mood = 3,
    this.energy = 3,
    this.headspace = 'Normal',
    this.needs = const [],
    this.note = '',
    DateTime? at,
  })  : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id, memberId;
  final int mood, energy;
  final String headspace, note;
  final List<String> needs;
  final DateTime at;
  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'mood': mood,
        'energy': energy,
        'headspace': headspace,
        'needs': needs,
        'note': note,
        'at': at.toIso8601String()
      };
  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
      id: jStr(j, 'id'),
      memberId: jStr(j, 'memberId'),
      mood: jInt(j, 'mood', 3),
      energy: jInt(j, 'energy', 3),
      headspace: jStr(j, 'headspace', 'Normal'),
      needs: jStrList(j, 'needs'),
      note: jStr(j, 'note'),
      at: jDate(j, 'at'));
}

class JournalEntry {
  JournalEntry({String? id, required this.authorId, required this.title, required this.text, this.shared = false, DateTime? at})
      : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id, authorId;
  String title, text;
  bool shared;
  final DateTime at;
  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'title': title,
        'text': text,
        'shared': shared,
        'at': at.toIso8601String()
      };
  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
      id: jStr(j, 'id'),
      authorId: jStr(j, 'authorId'),
      title: jStr(j, 'title'),
      text: jStr(j, 'text'),
      shared: jBool(j, 'shared'),
      at: jDate(j, 'at'));
}

// ───────────────────────── Chat ─────────────────────────

/// Mensaje del chat de la dinámica: lo ven todas las personas del grupo. No se edita; quien lo escribe puede borrarlo.
class ChatMessage {
  ChatMessage({String? id, required this.authorId, required this.text, DateTime? at})
      : id = id ?? newId(),
        at = at ?? DateTime.now();
  final String id, authorId, text;
  final DateTime at;
  Map<String, dynamic> toJson() => {'id': id, 'authorId': authorId, 'text': text, 'at': at.toIso8601String()};
  factory ChatMessage.fromJson(Map<String, dynamic> j) =>
      ChatMessage(id: jStr(j, 'id'), authorId: jStr(j, 'authorId'), text: jStr(j, 'text'), at: jDate(j, 'at'));
}

// ───────────────────────── Consentimiento ─────────────────────────

class ConsentItem {
  ConsentItem({String? id, required this.label, required this.category}) : id = id ?? newId();
  final String id;
  String label, category;
  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'category': category};
  factory ConsentItem.fromJson(Map<String, dynamic> j) =>
      ConsentItem(id: jStr(j, 'id'), label: jStr(j, 'label'), category: jStr(j, 'category', 'General'));
}

// ───────────────────────── Escenas / sesiones ─────────────────────────

class Scene {
  Scene({
    String? id,
    required this.title,
    DateTime? date,
    this.participants = const [],
    this.plan = '',
    this.intensity = 2,
    this.aftercarePlan = '',
    this.status = 'planned', // planned | done | cancelled
    this.log = '',
    this.rating = 0,
    this.aftercareDone = false,
  })  : id = id ?? newId(),
        date = date ?? DateTime.now();
  final String id;
  String title, plan, aftercarePlan, status, log;
  DateTime date;
  List<String> participants;
  int intensity, rating;
  bool aftercareDone;
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'participants': participants,
        'plan': plan,
        'intensity': intensity,
        'aftercarePlan': aftercarePlan,
        'status': status,
        'log': log,
        'rating': rating,
        'aftercareDone': aftercareDone,
      };
  factory Scene.fromJson(Map<String, dynamic> j) => Scene(
      id: jStr(j, 'id'),
      title: jStr(j, 'title'),
      date: jDate(j, 'date'),
      participants: jStrList(j, 'participants'),
      plan: jStr(j, 'plan'),
      intensity: jInt(j, 'intensity', 2),
      aftercarePlan: jStr(j, 'aftercarePlan'),
      status: jStr(j, 'status', 'planned'),
      log: jStr(j, 'log'),
      rating: jInt(j, 'rating'),
      aftercareDone: jBool(j, 'aftercareDone'));
}

// ───────────────────────── Equipo / accesorios ─────────────────────────

class GearItem {
  GearItem({String? id, required this.name, this.type = 'Otro', this.ownerId = '', this.notes = '', this.lastCleaned, this.favorite = false})
      : id = id ?? newId();
  final String id;
  String name, type, ownerId, notes;
  DateTime? lastCleaned;
  bool favorite;
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'ownerId': ownerId,
        'notes': notes,
        'lastCleaned': lastCleaned?.toIso8601String(),
        'favorite': favorite,
      };
  factory GearItem.fromJson(Map<String, dynamic> j) => GearItem(
      id: jStr(j, 'id'),
      name: jStr(j, 'name'),
      type: jStr(j, 'type', 'Otro'),
      ownerId: jStr(j, 'ownerId'),
      notes: jStr(j, 'notes'),
      lastCleaned: jDateN(j, 'lastCleaned'),
      favorite: jBool(j, 'favorite'));
}

/// Clave pública de un dispositivo, para cifrar las pruebas que puede abrir.
class DeviceKey {
  DeviceKey({required this.id, required this.authorId, required this.deviceId, required this.publicKey});
  final String id; // memberId:deviceId
  final String authorId;
  final String deviceId;
  final String publicKey;

  Map<String, dynamic> toJson() => {'id': id, 'authorId': authorId, 'deviceId': deviceId, 'publicKey': publicKey};
  factory DeviceKey.fromJson(Map<String, dynamic> j) => DeviceKey(
      id: jStr(j, 'id'), authorId: jStr(j, 'authorId'), deviceId: jStr(j, 'deviceId'), publicKey: jStr(j, 'publicKey'));
}

/// Prueba en foto de un cumplimiento. El archivo está cifrado y caduca a las 24 horas.
class Proof {
  Proof({
    String? id,
    required this.taskId,
    this.completionId = '',
    required this.authorId,
    required this.path,
    required this.keys,
    DateTime? at,
  })  : id = id ?? newId(),
        at = at ?? DateTime.now();

  static const lifetime = Duration(hours: 24);

  final String id;
  final String taskId;
  String completionId;
  final String authorId;
  final String path;
  final Map<String, Map<String, String>> keys;
  final DateTime at;

  bool expired([DateTime? now]) => (now ?? DateTime.now()).difference(at) >= lifetime;

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'completionId': completionId,
        'authorId': authorId,
        'path': path,
        'keys': keys,
        'at': at.toUtc().toIso8601String(),
      };
  factory Proof.fromJson(Map<String, dynamic> j) => Proof(
      id: jStr(j, 'id'),
      taskId: jStr(j, 'taskId'),
      completionId: jStr(j, 'completionId'),
      authorId: jStr(j, 'authorId'),
      path: jStr(j, 'path'),
      keys: {
        for (final e in ((j['keys'] as Map?) ?? const {}).entries) '${e.key}': Map<String, String>.from(e.value as Map),
      },
      at: jDate(j, 'at'));
}
