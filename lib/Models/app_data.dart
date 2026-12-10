import 'entities.dart';
import 'member.dart';
import 'presets.dart';
import 'util.dart';

class PauseState {
  PauseState({required this.level, this.byId = '', this.note = '', DateTime? at}) : at = at ?? DateTime.now();
  final String level; // yellow | red
  final String byId, note;
  final DateTime at;
  Map<String, dynamic> toJson() => {'level': level, 'byId': byId, 'note': note, 'at': at.toIso8601String()};
  factory PauseState.fromJson(Map<String, dynamic> j) =>
      PauseState(level: jStr(j, 'level', 'red'), byId: jStr(j, 'byId'), note: jStr(j, 'note'), at: jDate(j, 'at'));
}

class Settings {
  Settings({
    this.dynamicName = '',
    this.seed = 0xFFBDA8EE,
    this.themeMode = 'system',
    Set<String>? modules,
    Map<String, String>? terms,
    this.pinHash,
    this.pinSalt,
    this.safeword = '',
    this.safewordYellow = '',
    this.onboarded = false,
    this.activeMemberId = '',
    this.pause,
    this.lastPenaltyDay = '',
    this.locale = '',
    this.dynamicId = '',
    this.fontStyle = 'default',
    this.textSize = 'normal',
    this.push = false,
    this.biometric = false,
    this.widgetDetails = false,
    this.remindTasks = false,
    this.remindBefore = true,
    this.remindBeforeMinutes = 60,
    this.remindDaily = true,
    this.remindDailyMinutes = 540,
    Map<String, String>? chatSeen,
    Set<String>? trustedKeys,
  })  : modules = modules ?? moduleIds.toSet(),
        terms = terms ?? {},
        chatSeen = chatSeen ?? {},
        trustedKeys = trustedKeys ?? {};

  String dynamicName;
  int seed;
  String themeMode; // system | light | dark
  Set<String> modules;
  Map<String, String> terms; // sobrescribe defaultTerms
  String? pinHash, pinSalt;
  String safeword, safewordYellow;
  bool onboarded;
  String activeMemberId;
  PauseState? pause;
  String lastPenaltyDay; // último día ya evaluado para descuentos
  String locale; // '' = idioma del dispositivo
  String fontStyle; // default | pixel (de cada dispositivo, no se sincroniza)
  String textSize; // normal | large | xlarge (de cada dispositivo, no se sincroniza)
  bool push; // avisos en este dispositivo (no se sincroniza)
  bool widgetDetails; // nombres y títulos visibles en los widgets (de cada dispositivo)
  bool biometric; // pedir huella o rostro al abrir (de cada dispositivo)
  bool remindTasks; // recordatorios de tareas en este dispositivo (no se sincroniza)
  bool remindBefore; // avisar antes de la hora límite
  int remindBeforeMinutes; // cuánto antes
  bool remindDaily; // resumen del día
  int remindDailyMinutes; // hora del resumen, en minutos desde medianoche
  Map<String, String> chatSeen; // por persona: última vez que abrió el chat en este dispositivo (ISO; no se sincroniza)
  Set<String> trustedKeys; // claves públicas comparadas en persona (de cada dispositivo)
  String dynamicId; // dinámica del servidor a la que está vinculada esta cuenta ('' = sin vincular)

  Map<String, dynamic> toJson() => {
        'dynamicName': dynamicName,
        'seed': seed,
        'themeMode': themeMode,
        'modules': modules.toList(),
        'terms': terms,
        'pinHash': pinHash,
        'pinSalt': pinSalt,
        'safeword': safeword,
        'safewordYellow': safewordYellow,
        'onboarded': onboarded,
        'activeMemberId': activeMemberId,
        'pause': pause?.toJson(),
        'lastPenaltyDay': lastPenaltyDay,
        'locale': locale,
        'dynamicId': dynamicId,
        'fontStyle': fontStyle,
        'textSize': textSize,
        'push': push,
        'biometric': biometric,
        'widgetDetails': widgetDetails,
        'remindTasks': remindTasks,
        'remindBefore': remindBefore,
        'remindBeforeMinutes': remindBeforeMinutes,
        'remindDaily': remindDaily,
        'remindDailyMinutes': remindDailyMinutes,
        'chatSeen': chatSeen,
        'trustedKeys': trustedKeys.toList(),
      };

  factory Settings.fromJson(Map<String, dynamic> j) => Settings(
        dynamicName: jStr(j, 'dynamicName'),
        seed: jInt(j, 'seed', 0xFFBDA8EE),
        themeMode: jStr(j, 'themeMode', 'system'),
        modules: j['modules'] == null ? null : jStrList(j, 'modules').toSet(),
        terms: Map<String, String>.from((j['terms'] as Map?) ?? const {}),
        pinHash: j['pinHash'] as String?,
        pinSalt: j['pinSalt'] as String?,
        safeword: jStr(j, 'safeword'),
        safewordYellow: jStr(j, 'safewordYellow'),
        onboarded: jBool(j, 'onboarded'),
        activeMemberId: jStr(j, 'activeMemberId'),
        pause: j['pause'] == null ? null : PauseState.fromJson(Map<String, dynamic>.from(j['pause'] as Map)),
        lastPenaltyDay: jStr(j, 'lastPenaltyDay'),
        locale: jStr(j, 'locale'),
        dynamicId: jStr(j, 'dynamicId'),
        fontStyle: jStr(j, 'fontStyle', 'default'),
        textSize: jStr(j, 'textSize', 'normal'),
        push: jBool(j, 'push'),
        biometric: jBool(j, 'biometric'),
        widgetDetails: jBool(j, 'widgetDetails'),
        remindTasks: jBool(j, 'remindTasks'),
        remindBefore: jBool(j, 'remindBefore', true),
        remindBeforeMinutes: jInt(j, 'remindBeforeMinutes', 60),
        remindDaily: jBool(j, 'remindDaily', true),
        remindDailyMinutes: jInt(j, 'remindDailyMinutes', 540),
        chatSeen: Map<String, String>.from((j['chatSeen'] as Map?) ?? const {}),
        trustedKeys: jStrList(j, 'trustedKeys').toSet(),
      );
}

class AppData {
  AppData({
    Settings? settings,
    List<Member>? members,
    List<TaskItem>? tasks,
    List<LedgerEntry>? ledger,
    List<Reward>? rewards,
    List<Consequence>? consequences,
    List<Command>? commands,
    List<TrainingLog>? trainingLogs,
    List<Rule>? rules,
    List<CheckIn>? checkIns,
    List<JournalEntry>? journal,
    List<ConsentItem>? consentItems,
    Map<String, Map<String, int>>? consentAnswers,
    List<Scene>? scenes,
    List<GearItem>? gear,
    List<ChatMessage>? messages,
    List<DeviceKey>? deviceKeys,
    List<Proof>? proofs,
  })  : settings = settings ?? Settings(),
        members = members ?? [],
        tasks = tasks ?? [],
        ledger = ledger ?? [],
        rewards = rewards ?? [],
        consequences = consequences ?? [],
        commands = commands ?? [],
        trainingLogs = trainingLogs ?? [],
        rules = rules ?? [],
        checkIns = checkIns ?? [],
        journal = journal ?? [],
        consentItems = consentItems ?? [],
        consentAnswers = consentAnswers ?? {},
        scenes = scenes ?? [],
        gear = gear ?? [],
        messages = messages ?? [],
        deviceKeys = deviceKeys ?? [],
        proofs = proofs ?? [];

  /// Datos iniciales vacíos; las plantillas se crean en el idioma elegido al configurar.
  factory AppData.seeded() => AppData();

  Settings settings;
  List<Member> members;
  List<TaskItem> tasks;
  List<LedgerEntry> ledger;
  List<Reward> rewards;
  List<Consequence> consequences;
  List<Command> commands;
  List<TrainingLog> trainingLogs;
  List<Rule> rules;
  List<CheckIn> checkIns;
  List<JournalEntry> journal;
  List<ConsentItem> consentItems;
  Map<String, Map<String, int>> consentAnswers; // memberId → itemId → nivel
  List<Scene> scenes;
  List<GearItem> gear;
  List<ChatMessage> messages;
  List<DeviceKey> deviceKeys;
  List<Proof> proofs;

  Map<String, dynamic> toJson() => {
        'v': 1,
        'settings': settings.toJson(),
        'members': members.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'ledger': ledger.map((e) => e.toJson()).toList(),
        'rewards': rewards.map((e) => e.toJson()).toList(),
        'consequences': consequences.map((e) => e.toJson()).toList(),
        'commands': commands.map((e) => e.toJson()).toList(),
        'trainingLogs': trainingLogs.map((e) => e.toJson()).toList(),
        'rules': rules.map((e) => e.toJson()).toList(),
        'checkIns': checkIns.map((e) => e.toJson()).toList(),
        'journal': journal.map((e) => e.toJson()).toList(),
        'consentItems': consentItems.map((e) => e.toJson()).toList(),
        'consentAnswers': consentAnswers,
        'scenes': scenes.map((e) => e.toJson()).toList(),
        'gear': gear.map((e) => e.toJson()).toList(),
        'messages': messages.map((e) => e.toJson()).toList(),
        'deviceKeys': deviceKeys.map((e) => e.toJson()).toList(),
        'proofs': proofs.map((e) => e.toJson()).toList(),
      };

  factory AppData.fromJson(Map<String, dynamic> j) => AppData(
        settings: j['settings'] == null
            ? null
            : Settings.fromJson(Map<String, dynamic>.from(j['settings'] as Map)),
        members: jList(j, 'members', Member.fromJson),
        tasks: jList(j, 'tasks', TaskItem.fromJson),
        ledger: jList(j, 'ledger', LedgerEntry.fromJson),
        rewards: jList(j, 'rewards', Reward.fromJson),
        consequences: jList(j, 'consequences', Consequence.fromJson),
        commands: jList(j, 'commands', Command.fromJson),
        trainingLogs: jList(j, 'trainingLogs', TrainingLog.fromJson),
        rules: jList(j, 'rules', Rule.fromJson),
        checkIns: jList(j, 'checkIns', CheckIn.fromJson),
        journal: jList(j, 'journal', JournalEntry.fromJson),
        consentItems: jList(j, 'consentItems', ConsentItem.fromJson),
        consentAnswers: {
          for (final e in ((j['consentAnswers'] as Map?) ?? const {}).entries)
            e.key.toString(): {
              for (final a in (e.value as Map).entries) a.key.toString(): (a.value as num).toInt()
            }
        },
        scenes: jList(j, 'scenes', Scene.fromJson),
        gear: jList(j, 'gear', GearItem.fromJson),
        messages: jList(j, 'messages', ChatMessage.fromJson),
        deviceKeys: jList(j, 'deviceKeys', DeviceKey.fromJson),
        proofs: jList(j, 'proofs', Proof.fromJson),
      );
}
