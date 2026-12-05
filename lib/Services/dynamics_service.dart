import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Motivos de error al crear, invitar o unirse que la interfaz traduce.
enum DynamicsFailure { invalidInvite, network, unknown }

class DynamicsException implements Exception {
  DynamicsException(this.failure);
  final DynamicsFailure failure;
  @override
  String toString() => 'DynamicsException($failure)';
}

/// Dinámica a la que se ha unido la persona con un código.
class JoinedDynamic {
  const JoinedDynamic(this.id, this.name);
  final String id, name;
}

/// Dinámica a la que ya pertenece esta cuenta (por ejemplo, al entrar desde otro dispositivo).
class LinkedDynamic {
  const LinkedDynamic(this.id, this.name, this.memberId, this.role);
  final String id, name, memberId, role;
}

/// Crear una dinámica, invitar a otra persona y unirse con un código.
/// [role] usa los nombres del servidor: `handler` o `pet`.
abstract class DynamicsService {
  Future<String> createDynamic(String name, String memberId, String role);

  /// La dinámica a la que ya pertenece la cuenta, o null si no tiene ninguna.
  Future<LinkedDynamic?> myDynamic();
  Future<String> createInvite(String dynamicId, String role);
  Future<JoinedDynamic> redeemInvite(String code, String memberId);
}

class SupabaseDynamicsService implements DynamicsService {
  SupabaseDynamicsService(this._client);
  final sb.SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DynamicsException {
      rethrow;
    } on sb.PostgrestException catch (e) {
      if (e.message.contains('invalid or expired invite')) throw DynamicsException(DynamicsFailure.invalidInvite);
      throw DynamicsException(DynamicsFailure.unknown);
    } on sb.AuthException {
      throw DynamicsException(DynamicsFailure.unknown);
    } catch (_) {
      throw DynamicsException(DynamicsFailure.network);
    }
  }

  @override
  Future<String> createDynamic(String name, String memberId, String role) => _guard(() async {
        final id = await _client.rpc('create_dynamic', params: {'p_name': name, 'p_member_id': memberId, 'p_role': role});
        return id as String;
      });

  @override
  Future<LinkedDynamic?> myDynamic() => _guard(() async {
        final uid = _client.auth.currentUser?.id;
        if (uid == null) return null;
        final rows = await _client
            .from('memberships')
            .select('dynamic_id, member_id, role, dynamics(name)')
            .eq('user_id', uid)
            .order('joined_at')
            .limit(1);
        if (rows.isEmpty) return null;
        final r = rows.first;
        final d = r['dynamics'] as Map?;
        return LinkedDynamic(r['dynamic_id'] as String, (d?['name'] as String?) ?? '', r['member_id'] as String, r['role'] as String);
      });

  @override
  Future<String> createInvite(String dynamicId, String role) => _guard(() async {
        final code = await _client.rpc('create_invite', params: {'p_dynamic': dynamicId, 'p_role': role});
        return code as String;
      });

  @override
  Future<JoinedDynamic> redeemInvite(String code, String memberId) => _guard(() async {
        final id = await _client.rpc('redeem_invite', params: {'p_code': code, 'p_member_id': memberId}) as String;
        final row = await _client.from('dynamics').select('name').eq('id', id).single();
        return JoinedDynamic(id, (row['name'] as String?) ?? '');
      });
}
