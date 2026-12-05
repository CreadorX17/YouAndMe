import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'sync_codec.dart';

/// Registro tal como lo devuelve el servidor.
class RemoteRecord {
  const RemoteRecord(this.collection, this.id, this.data, this.updatedAt, this.deleted);
  final String collection, id;
  final Map<String, dynamic> data;
  final String updatedAt; // hora del servidor, tal cual; se usa como cursor
  final bool deleted;

  String get key => '$collection/$id';
}

enum SyncFailure { offline, unknown }

/// Para dejar de escuchar los cambios del servidor.
typedef Unwatch = Future<void> Function();

class SyncException implements Exception {
  SyncException(this.failure);
  final SyncFailure failure;
  @override
  String toString() => 'SyncException($failure)';
}

/// Lo que el motor necesita del servidor; así las pruebas usan uno en memoria.
abstract class SyncRemote {
  /// Registros cambiados después de [since] (todos si es null), incluidos los borrados.
  Future<List<RemoteRecord>> fetch(String dynamicId, {String? since});

  /// Avisa cuando otro móvil cambia algo. [onLive] dice si la conexión en vivo está activa.
  Unwatch watch(String dynamicId, {required void Function() onChange, required void Function(bool live) onLive});

  /// Sube cambios. Devuelve las claves `colección/id` que el servidor rechazó por permisos.
  Future<Set<String>> push(String dynamicId, List<SyncRecord> upserts, List<String> deletes);
}

class SupabaseSyncRemote implements SyncRemote {
  SupabaseSyncRemote(this._client);
  final sb.SupabaseClient _client;

  static const _batch = 200;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on sb.PostgrestException {
      throw SyncException(SyncFailure.unknown);
    } on sb.AuthException {
      throw SyncException(SyncFailure.unknown);
    } catch (_) {
      throw SyncException(SyncFailure.offline);
    }
  }

  @override
  Future<List<RemoteRecord>> fetch(String dynamicId, {String? since}) => _guard(() async {
        final out = <RemoteRecord>[];
        var cursor = since;
        // Se pagina por hora de actualización para no perder filas con la misma hora.
        while (true) {
          var q = _client.from('records').select().eq('dynamic_id', dynamicId);
          if (cursor != null) q = q.gt('updated_at', cursor);
          final rows = await q.order('updated_at').limit(1000);
          for (final r in rows) {
            out.add(RemoteRecord(
              r['collection'] as String,
              r['id'] as String,
              Map<String, dynamic>.from((r['data'] as Map?) ?? const {}),
              r['updated_at'] as String,
              (r['deleted'] as bool?) ?? false,
            ));
          }
          if (rows.length < 1000) break;
          cursor = rows.last['updated_at'] as String;
        }
        return out;
      });

  @override
  Unwatch watch(String dynamicId, {required void Function() onChange, required void Function(bool live) onLive}) {
    final channel = _client
        .channel('records-$dynamicId')
        .onPostgresChanges(
          event: sb.PostgresChangeEvent.all,
          schema: 'public',
          table: 'records',
          filter: sb.PostgresChangeFilter(type: sb.PostgresChangeFilterType.eq, column: 'dynamic_id', value: dynamicId),
          callback: (_) => onChange(),
        )
        .subscribe((status, _) => onLive(status == sb.RealtimeSubscribeStatus.subscribed));
    return () async {
      await _client.removeChannel(channel);
    };
  }

  Map<String, dynamic> _row(String dynamicId, String collection, String id, Map<String, dynamic> data, bool deleted) => {
        'dynamic_id': dynamicId,
        'collection': collection,
        'id': id,
        'data': data,
        'deleted': deleted,
      };

  Future<void> _upsert(List<Map<String, dynamic>> rows) =>
      _client.from('records').upsert(rows, onConflict: 'dynamic_id,collection,id');

  @override
  Future<Set<String>> push(String dynamicId, List<SyncRecord> upserts, List<String> deletes) => _guard(() async {
        final rows = <Map<String, dynamic>>[
          for (final r in upserts) _row(dynamicId, r.collection, r.id, r.data, false),
          for (final k in deletes)
            _row(dynamicId, k.substring(0, k.indexOf('/')), k.substring(k.indexOf('/') + 1), const {}, true),
        ];
        final rejected = <String>{};
        for (var i = 0; i < rows.length; i += _batch) {
          final chunk = rows.sublist(i, i + _batch > rows.length ? rows.length : i + _batch);
          try {
            await _upsert(chunk);
          } on sb.PostgrestException {
            // Un registro sin permiso rechaza todo el lote: se reintenta uno a uno.
            for (final row in chunk) {
              try {
                await _upsert([row]);
              } on sb.PostgrestException {
                rejected.add('${row['collection']}/${row['id']}');
              }
            }
          }
        }
        return rejected;
      });
}
