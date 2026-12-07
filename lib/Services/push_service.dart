import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Avisos en el móvil. El aviso nunca lleva contenido: solo dice que hay una novedad.
abstract class PushService {
  /// Si este dispositivo puede recibir avisos.
  bool get available;

  /// Pide permiso y registra el dispositivo. Devuelve false si no se pudo.
  Future<bool> enable(String dynamicId, String locale);

  Future<void> disable();
}

class NoPushService implements PushService {
  @override
  bool get available => false;
  @override
  Future<bool> enable(String dynamicId, String locale) async => false;
  @override
  Future<void> disable() async {}
}

// Se usa el registro por token (marcado como obsoleto en 17.x): es el que el envío HTTP v1 acepta como `token`.
// ignore_for_file: deprecated_member_use

/// Android con Firebase Cloud Messaging.
class FirebasePushService implements PushService {
  FirebasePushService._(this._client);
  final sb.SupabaseClient _client;
  StreamSubscription<String>? _refresh;

  /// Sin Firebase configurado (o en web y escritorio) la app funciona igual, sin avisos.
  static Future<PushService> create(sb.SupabaseClient client) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return NoPushService();
    try {
      await Firebase.initializeApp();
      return FirebasePushService._(client);
    } catch (_) {
      return NoPushService();
    }
  }

  @override
  bool get available => true;

  Future<void> _save(String token, String dynamicId, String locale) => _client.rpc<void>('register_push_token',
      params: {'p_token': token, 'p_dynamic': dynamicId, 'p_locale': locale});

  @override
  Future<bool> enable(String dynamicId, String locale) async {
    try {
      final messaging = FirebaseMessaging.instance;
      final permission = await messaging.requestPermission();
      if (permission.authorizationStatus == AuthorizationStatus.denied) return false;
      final token = await messaging.getToken();
      if (token == null) return false;
      await _save(token, dynamicId, locale);
      await _refresh?.cancel();
      _refresh = messaging.onTokenRefresh.listen((t) => unawaited(_save(t, dynamicId, locale).catchError((_) {})));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> disable() async {
    try {
      await _refresh?.cancel();
      _refresh = null;
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _client.rpc<void>('unregister_push_token', params: {'p_token': token});
      await FirebaseMessaging.instance.deleteToken(); // aunque falle lo anterior, el token deja de valer
    } catch (_) {
      // sin conexión: el servidor descarta los tokens que ya no existen
    }
  }
}
