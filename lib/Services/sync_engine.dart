import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Controllers/app_controller.dart';
import 'sync_codec.dart';
import 'sync_remote.dart';

enum SyncStatus { disabled, idle, syncing, offline, error }

/// Guarda, por dinámica, hasta dónde se ha descargado y cómo estaba cada registro en la última sincronización.
class SyncStateStore {
  static String _key(String dynamicId) => 'you_and_me_sync_v1_$dynamicId';

  Future<({String? cursor, Map<String, String> synced})> load(String dynamicId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(dynamicId));
    if (raw == null) return (cursor: null, synced: <String, String>{});
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (cursor: j['cursor'] as String?, synced: Map<String, String>.from(j['synced'] as Map));
    } catch (_) {
      return (cursor: null, synced: <String, String>{});
    }
  }

  Future<void> save(String dynamicId, String? cursor, Map<String, String> synced) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(dynamicId), jsonEncode({'cursor': cursor, 'synced': synced}));
  }
}

/// Motor de sincronización: descarga lo nuevo, resuelve conflictos por registro y sube lo pendiente.
///
/// - Cada registro se compara con su huella de la última sincronización (3 vías):
///   si solo cambió en el servidor se adopta; si solo cambió aquí se sube; si cambió en ambos gana lo local,
///   salvo en la primera sincronización de un móvil, donde gana el servidor (para no pisar lo de la pareja).
/// - Sin conexión no se pierde nada: los cambios siguen pendientes y se suben al volver.
class SyncEngine extends ChangeNotifier {
  SyncEngine(this._app, this._remote, {SyncStateStore? store, this.debounce = const Duration(seconds: 2), this.pollEvery = const Duration(seconds: 60)})
      : _store = store ?? SyncStateStore();

  final AppController _app;
  final SyncRemote _remote;
  final SyncStateStore _store;
  /// Espera tras un cambio local antes de sincronizar; null = solo a mano (pruebas).
  final Duration? debounce;

  /// Consulta de seguridad por si falla la conexión en vivo; null = sin consulta periódica.
  final Duration? pollEvery;

  SyncStatus status = SyncStatus.disabled;
  DateTime? lastSyncedAt;
  int rejectedCount = 0;

  /// Conexión en vivo con el servidor activa: los cambios de tu pareja llegan al momento.
  bool live = false;

  Timer? _timer, _poll, _liveTimer;
  Unwatch? _unwatch;
  String _watching = '';
  bool _running = false, _again = false, _started = false, _disposed = false;

  String get _dynamicId => _app.settings.dynamicId;

  void start() {
    if (_started) return;
    _started = true;
    _app.addListener(_onLocalChange);
    _onLocalChange();
  }

  void _set(SyncStatus s) {
    if (_disposed) return;
    status = s;
    notifyListeners();
  }

  void _ensureWatch() {
    final id = _dynamicId;
    if (id == _watching) return;
    final old = _unwatch;
    _unwatch = null;
    _watching = id;
    live = false;
    if (old != null) unawaited(old());
    if (id.isEmpty) return;
    _unwatch = _remote.watch(id, onChange: _onRemoteChange, onLive: (v) {
      if (_disposed || live == v) return;
      live = v;
      notifyListeners();
      if (v) unawaited(syncNow()); // al (re)conectar se ponen al día los cambios perdidos
    });
    final every = pollEvery;
    _poll?.cancel();
    if (every != null) _poll = Timer.periodic(every, (_) => syncNow());
  }

  void _onRemoteChange() {
    if (_disposed || _dynamicId.isEmpty) return;
    _liveTimer?.cancel();
    _liveTimer = Timer(const Duration(milliseconds: 300), syncNow);
  }

  void _onLocalChange() {
    _ensureWatch();
    if (_dynamicId.isEmpty) {
      _poll?.cancel();
      if (status != SyncStatus.disabled) _set(SyncStatus.disabled);
      return;
    }
    if (status == SyncStatus.disabled) status = SyncStatus.idle;
    final wait = debounce;
    if (wait == null) return;
    _timer?.cancel();
    _timer = Timer(wait, syncNow);
  }

  /// Sincroniza ya. Si ya hay una en marcha, pide otra al terminar.
  Future<void> syncNow() async {
    _timer?.cancel();
    if (_dynamicId.isEmpty || _disposed) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    _set(SyncStatus.syncing);
    try {
      do {
        _again = false;
        await _cycle(_dynamicId);
      } while (_again && !_disposed);
      lastSyncedAt = DateTime.now();
      _set(SyncStatus.idle);
    } on SyncException catch (e) {
      _set(e.failure == SyncFailure.offline ? SyncStatus.offline : SyncStatus.error);
    } finally {
      _running = false;
    }
  }

  Future<void> _cycle(String dynamicId) async {
    final saved = await _store.load(dynamicId);
    final synced = Map<String, String>.of(saved.synced);
    var cursor = saved.cursor;
    final firstSync = cursor == null && synced.isEmpty;

    // 1) Descargar lo nuevo.
    final remote = await _remote.fetch(dynamicId, since: cursor);
    final local = {for (final r in SyncCodec.flatten(_app.data)) r.key: r};
    var changedLocally = false;
    final adopted = <String>{};
    for (final r in remote) {
      // Lo que creó una versión más nueva se deja como está: si no, se tomaría por borrado.
      if (!SyncCodec.collections.contains(r.collection)) continue;
      final fp = synced[r.key];
      final mine = local[r.key];
      final mineFp = mine == null ? null : jsonEncode(mine.data);
      final localEdited = mineFp != fp; // cambió aquí desde la última sincronización
      if (localEdited && !firstSync) {
        // Conflicto: gana lo local. Se subirá en el paso 2 y el servidor lo dará por bueno.
        continue;
      }
      if (r.deleted) {
        if (local.remove(r.key) != null) changedLocally = true;
        synced.remove(r.key);
      } else {
        final incoming = SyncRecord(r.collection, r.id, r.data);
        if (mineFp != jsonEncode(r.data)) changedLocally = true;
        local[r.key] = incoming;
        synced[r.key] = jsonEncode(r.data);
        adopted.add(r.key);
      }
    }
    if (remote.isNotEmpty) cursor = remote.last.updatedAt;
    if (changedLocally) {
      _app.applyRemote(SyncCodec.assemble(local.values, base: _app.data));
      // Lo recién adoptado ya está sincronizado; se recalcula desde lo ensamblado.
      local
        ..clear()
        ..addAll({for (final r in SyncCodec.flatten(_app.data)) r.key: r});
      // Al reconstruir, el JSON puede cambiar de forma (orden, valores por defecto): la huella se toma de lo local.
      for (final k in adopted) {
        final r = local[k];
        if (r != null) synced[k] = jsonEncode(r.data);
      }
    }

    // 2) Subir lo pendiente.
    final diff = SyncCodec.diff(synced, local.values.toList());
    if (!diff.isEmpty) {
      final rejected = await _remote.push(dynamicId, diff.upserts, diff.deletes);
      for (final r in diff.upserts) {
        if (!rejected.contains(r.key)) synced[r.key] = jsonEncode(r.data);
      }
      for (final k in diff.deletes) {
        if (!rejected.contains(k)) synced.remove(k);
      }
      rejectedCount = rejected.length;
      if (rejected.isNotEmpty) {
        // Lo que el servidor no aceptó (sin permiso) se revierte aquí a la versión del servidor.
        final all = {for (final r in await _remote.fetch(dynamicId)) r.key: r};
        for (final k in rejected) {
          final r = all[k];
          if (r == null || r.deleted) {
            local.remove(k);
            synced.remove(k);
          } else {
            local[k] = SyncRecord(r.collection, r.id, r.data);
          }
        }
        _app.applyRemote(SyncCodec.assemble(local.values, base: _app.data));
        local
          ..clear()
          ..addAll({for (final r in SyncCodec.flatten(_app.data)) r.key: r});
        for (final k in rejected) {
          final r = local[k];
          if (r != null) synced[k] = jsonEncode(r.data);
        }
      }
    } else {
      rejectedCount = 0;
    }
    await _store.save(dynamicId, cursor, synced);
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _poll?.cancel();
    _liveTimer?.cancel();
    final u = _unwatch;
    if (u != null) unawaited(u());
    if (_started) _app.removeListener(_onLocalChange);
    super.dispose();
  }
}
