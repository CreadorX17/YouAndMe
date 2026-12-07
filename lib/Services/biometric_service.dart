import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// Huella o rostro del móvil. La app nunca ve los datos biométricos: solo recibe sí o no.
abstract class BiometricService {
  /// Si el móvil tiene sensor de huella o rostro.
  Future<bool> supported();

  /// Si hay alguna huella o rostro registrado.
  Future<bool> enrolled();

  /// Si queda alguna forma de comprobar quién es: biometría o el bloqueo del móvil.
  Future<bool> canUnlock();

  /// Con [biometricOnly] en false el sistema también acepta el PIN o patrón del móvil.
  Future<bool> authenticate(String reason, {required bool biometricOnly});
}

class NoBiometricService implements BiometricService {
  @override
  Future<bool> supported() async => false;
  @override
  Future<bool> enrolled() async => false;
  @override
  Future<bool> canUnlock() async => false;
  @override
  Future<bool> authenticate(String reason, {required bool biometricOnly}) async => false;
}

class DeviceBiometricService implements BiometricService {
  final _auth = LocalAuthentication();

  /// Solo Android; en web y escritorio queda el bloqueo con PIN.
  static BiometricService create() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? DeviceBiometricService() : NoBiometricService();

  @override
  Future<bool> supported() => _safe(() => _auth.canCheckBiometrics);

  @override
  Future<bool> enrolled() => _safe(() async => (await _auth.getAvailableBiometrics()).isNotEmpty);

  @override
  Future<bool> canUnlock() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return true; // ante la duda, la app sigue cerrada
    }
  }

  @override
  Future<bool> authenticate(String reason, {required bool biometricOnly}) => _safe(
      () => _auth.authenticate(localizedReason: reason, biometricOnly: biometricOnly, sensitiveTransaction: false));

  /// Cancelar, agotar intentos o cualquier fallo cuenta como "no".
  Future<bool> _safe(Future<bool> Function() action) async {
    try {
      return await action();
    } catch (_) {
      return false;
    }
  }
}
