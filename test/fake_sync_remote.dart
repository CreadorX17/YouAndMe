import 'package:flutter_test/flutter_test.dart';
import 'package:you_and_me/Controllers/app_controller.dart';
import 'package:you_and_me/Services/sync_codec.dart';
import 'package:you_and_me/Services/sync_engine.dart';
import 'package:you_and_me/Services/sync_remote.dart';

/// Servidor en memoria: reloj propio, borrados como marca y colecciones que rechaza por permisos.
class FakeSyncRemote implements SyncRemote {
  final Map<String, RemoteRecord> rows = {};
  final Set<String> rejectCollections = {};
  bool offline = false;
  int _clock = 0;
  int pushes = 0;

  static String stamp(int n) => n.toString().padLeft(8, '0');

  final List<void Function()> _listeners = [];
  void Function(bool)? _onLive;
  int watchers = 0;

  /// Simula que otro móvil cambió algo.
  void emitChange() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  void setLive(bool v) => _onLive?.call(v);

  @override
  Unwatch watch(String dynamicId, {required void Function() onChange, required void Function(bool live) onLive}) {
    _listeners.add(onChange);
    _onLive = onLive;
    watchers++;
    return () async {
      _listeners.remove(onChange);
      watchers--;
    };
  }

  @override
  Future<List<RemoteRecord>> fetch(String dynamicId, {String? since}) async {
    if (offline) throw SyncException(SyncFailure.offline);
    final out = rows.values.where((r) => since == null || r.updatedAt.compareTo(since) > 0).toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return out;
  }

  @override
  Future<Set<String>> push(String dynamicId, List<SyncRecord> upserts, List<String> deletes) async {
    if (offline) throw SyncException(SyncFailure.offline);
    pushes++;
    final rejected = <String>{};
    for (final r in upserts) {
      if (rejectCollections.contains(r.collection)) {
        rejected.add(r.key);
        continue;
      }
      rows[r.key] = RemoteRecord(r.collection, r.id, r.data, stamp(++_clock), false);
    }
    for (final k in deletes) {
      final c = k.substring(0, k.indexOf('/'));
      if (rejectCollections.contains(c)) {
        rejected.add(k);
        continue;
      }
      rows[k] = RemoteRecord(c, k.substring(k.indexOf('/') + 1), const {}, stamp(++_clock), true);
    }
    return rejected;
  }
}

/// Motor de sincronización para pruebas de pantalla; se libera solo al terminar la prueba.
SyncEngine syncFor(AppController c) {
  final e = SyncEngine(c, FakeSyncRemote(), debounce: null, pollEvery: null);
  addTearDown(e.dispose);
  return e;
}
