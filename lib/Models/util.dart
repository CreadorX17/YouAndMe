import 'dart:math';

final Random _rng = Random();

String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${_rng.nextInt(1 << 20).toRadixString(36)}';

String two(int n) => n.toString().padLeft(2, '0');

String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String fmtDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

String fmtDateTime(DateTime d) => '${fmtDate(d)} ${fmtTime(d)}';

const List<String> weekdayShort = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

// ---- JSON helpers (tolerantes con datos faltantes) ----
String jStr(Map<String, dynamic> j, String k, [String d = '']) => (j[k] as String?) ?? d;
int jInt(Map<String, dynamic> j, String k, [int d = 0]) => (j[k] as num?)?.toInt() ?? d;
bool jBool(Map<String, dynamic> j, String k, [bool d = false]) => (j[k] as bool?) ?? d;
DateTime jDate(Map<String, dynamic> j, String k) =>
    DateTime.tryParse(jStr(j, k)) ?? DateTime.now();
DateTime? jDateN(Map<String, dynamic> j, String k) => DateTime.tryParse(jStr(j, k));
List<String> jStrList(Map<String, dynamic> j, String k) =>
    ((j[k] as List?) ?? const []).map((e) => e.toString()).toList();
List<T> jList<T>(Map<String, dynamic> j, String k, T Function(Map<String, dynamic>) f) =>
    ((j[k] as List?) ?? const [])
        .map((e) => f(Map<String, dynamic>.from(e as Map)))
        .toList();
