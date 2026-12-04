import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/app_data.dart';
import '../Models/util.dart';

/// Persistencia 100 % local: no hay cuentas, servidores ni analíticas.
class StorageService {
  static const _key = 'you_and_me_data_v1';

  Future<AppData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return AppData.seeded();
    try {
      return AppData.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      // Datos corruptos: se conserva una copia y se arranca limpio.
      await prefs.setString('${_key}_corrupt_backup', raw);
      return AppData.seeded();
    }
  }

  Future<void> save(AppData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data.toJson()));
  }

  Future<void> wipe() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

/// PIN con sal + SHA-256 (suficiente como bloqueo de pantalla local).
class PinService {
  static String newSalt() => newId();
  static String hash(String pin, String salt) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();
}
