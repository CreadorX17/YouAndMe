import 'dart:convert';

import '../Models/app_data.dart';
import '../Models/entities.dart';
import '../Models/member.dart';

/// Un elemento sincronizable: colección + id + datos JSON.
class SyncRecord {
  const SyncRecord(this.collection, this.id, this.data);
  final String collection;
  final String id;
  final Map<String, dynamic> data;

  String get key => '$collection/$id';
}

/// Cambios locales pendientes de subir.
class SyncDiff {
  const SyncDiff(this.upserts, this.deletes);
  final List<SyncRecord> upserts;
  final List<String> deletes; // claves `colección/id`
  bool get isEmpty => upserts.isEmpty && deletes.isEmpty;
}

/// Convierte los datos de la app a registros planos (y al revés) para subirlos a la nube.
///
/// - Los cumplimientos de las tareas viajan como registros propios: así, si el Dom edita una tarea
///   mientras el sub la marca, no se pisan.
/// - Solo se sincronizan los ajustes compartidos; PIN, idioma, tema y color son de cada dispositivo.
abstract final class SyncCodec {
  static const collections = [
    'members',
    'tasks',
    'completions',
    'ledger',
    'rewards',
    'consequences',
    'commands',
    'trainingLogs',
    'rules',
    'checkIns',
    'journal',
    'consentItems',
    'consentAnswers',
    'scenes',
    'gear',
    'messages',
    'deviceKeys',
    'proofs',
    'settings',
  ];

  static const settingsId = 'main';

  static List<SyncRecord> flatten(AppData d) {
    final out = <SyncRecord>[];
    void add(String c, String id, Map<String, dynamic> data) => out.add(SyncRecord(c, id, data));

    for (final m in d.members) {
      add('members', m.id, m.toJson());
    }
    for (final t in d.tasks) {
      final j = t.toJson()..remove('completions');
      add('tasks', t.id, j);
      for (final c in t.completions) {
        add('completions', c.id, c.toJson()..['taskId'] = t.id);
      }
    }
    for (final e in d.ledger) {
      add('ledger', e.id, e.toJson());
    }
    for (final e in d.rewards) {
      add('rewards', e.id, e.toJson());
    }
    for (final e in d.consequences) {
      add('consequences', e.id, e.toJson());
    }
    for (final e in d.commands) {
      add('commands', e.id, e.toJson());
    }
    for (final e in d.trainingLogs) {
      add('trainingLogs', e.id, e.toJson());
    }
    for (final e in d.rules) {
      add('rules', e.id, e.toJson());
    }
    for (final e in d.checkIns) {
      add('checkIns', e.id, e.toJson());
    }
    for (final e in d.journal) {
      add('journal', e.id, e.toJson());
    }
    for (final e in d.consentItems) {
      add('consentItems', e.id, e.toJson());
    }
    for (final m in d.consentAnswers.entries) {
      for (final a in m.value.entries) {
        add('consentAnswers', '${m.key}:${a.key}', {'memberId': m.key, 'itemId': a.key, 'level': a.value});
      }
    }
    for (final e in d.scenes) {
      add('scenes', e.id, e.toJson());
    }
    for (final e in d.gear) {
      add('gear', e.id, e.toJson());
    }
    for (final e in d.messages) {
      add('messages', e.id, e.toJson());
    }
    for (final e in d.deviceKeys) {
      add('deviceKeys', e.id, e.toJson());
    }
    for (final e in d.proofs) {
      add('proofs', e.id, e.toJson());
    }
    final s = d.settings;
    add('settings', settingsId, {
      'dynamicName': s.dynamicName,
      'terms': s.terms,
      'safeword': s.safeword,
      'safewordYellow': s.safewordYellow,
      'pause': s.pause?.toJson(),
    });
    return out;
  }

  /// Reconstruye los datos a partir de los registros, conservando los ajustes propios de [base].
  static AppData assemble(Iterable<SyncRecord> records, {required AppData base}) {
    Map<String, Map<String, dynamic>> of(String c) => {
          for (final r in records)
            if (r.collection == c) r.id: r.data,
        };
    List<T> list<T>(String c, T Function(Map<String, dynamic>) f) {
      final m = of(c);
      final ids = m.keys.toList()..sort();
      return [for (final id in ids) f(m[id]!)];
    }

    final completions = of('completions');
    final tasks = list('tasks', TaskItem.fromJson);
    final byTask = <String, List<Completion>>{};
    for (final e in completions.entries) {
      byTask.putIfAbsent(e.value['taskId'] as String? ?? '', () => []).add(Completion.fromJson(e.value));
    }
    for (final t in tasks) {
      t.completions = (byTask[t.id] ?? [])..sort((a, b) => a.at.compareTo(b.at));
    }

    final answers = <String, Map<String, int>>{};
    for (final a in of('consentAnswers').values) {
      (answers[a['memberId'] as String] ??= {})[a['itemId'] as String] = (a['level'] as num).toInt();
    }

    final settings = base.settings;
    final sRec = of('settings')[settingsId];
    if (sRec != null) {
      settings
        ..dynamicName = sRec['dynamicName'] as String? ?? ''
        ..terms = Map<String, String>.from((sRec['terms'] as Map?) ?? const {})
        ..safeword = sRec['safeword'] as String? ?? ''
        ..safewordYellow = sRec['safewordYellow'] as String? ?? ''
        ..pause = sRec['pause'] == null ? null : PauseState.fromJson(Map<String, dynamic>.from(sRec['pause'] as Map));
    }

    return AppData(
      settings: settings,
      members: list('members', Member.fromJson),
      tasks: tasks,
      ledger: list('ledger', LedgerEntry.fromJson),
      rewards: list('rewards', Reward.fromJson),
      consequences: list('consequences', Consequence.fromJson),
      commands: list('commands', Command.fromJson),
      trainingLogs: list('trainingLogs', TrainingLog.fromJson),
      rules: list('rules', Rule.fromJson),
      checkIns: list('checkIns', CheckIn.fromJson),
      journal: list('journal', JournalEntry.fromJson),
      consentItems: list('consentItems', ConsentItem.fromJson),
      consentAnswers: answers,
      scenes: list('scenes', Scene.fromJson),
      gear: list('gear', GearItem.fromJson),
      messages: list('messages', ChatMessage.fromJson),
      deviceKeys: list('deviceKeys', DeviceKey.fromJson),
      proofs: list('proofs', Proof.fromJson),
    );
  }

  /// Huella de cada registro, para detectar qué cambió desde la última sincronización.
  static Map<String, String> fingerprints(Iterable<SyncRecord> records) => {
        for (final r in records) r.key: jsonEncode(r.data),
      };

  /// Lo que hay que subir: registros nuevos o modificados y claves que ya no existen.
  static SyncDiff diff(Map<String, String> lastSynced, List<SyncRecord> current) {
    final upserts = [
      for (final r in current)
        if (lastSynced[r.key] != jsonEncode(r.data)) r,
    ];
    final now = {for (final r in current) r.key};
    final deletes = [
      for (final k in lastSynced.keys)
        if (!now.contains(k)) k,
    ];
    return SyncDiff(upserts, deletes);
  }
}
