import 'package:you_and_me/Services/dynamics_service.dart';

/// Servicio de dinámicas falso para pruebas: no usa red.
class FakeDynamicsService implements DynamicsService {
  DynamicsFailure? failNext;
  final calls = <String>[];
  String joinedName = 'Manada';
  LinkedDynamic? existing;

  void _maybeFail() {
    final f = failNext;
    if (f != null) {
      failNext = null;
      throw DynamicsException(f);
    }
  }

  @override
  Future<String> createDynamic(String name, String memberId, String role) async {
    calls.add('create:$name:$role');
    _maybeFail();
    return 'dyn-1';
  }

  @override
  Future<LinkedDynamic?> myDynamic() async {
    calls.add('mine');
    return existing;
  }

  @override
  Future<String> createInvite(String dynamicId, String role) async {
    calls.add('invite:$dynamicId:$role');
    _maybeFail();
    return 'ABCD1234';
  }

  @override
  Future<JoinedDynamic> redeemInvite(String code, String memberId) async {
    calls.add('redeem:$code');
    _maybeFail();
    return JoinedDynamic('dyn-1', joinedName);
  }
}
