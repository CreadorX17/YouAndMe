import 'dart:async';

import 'package:flutter/foundation.dart';

import '../Services/auth_service.dart';

/// Estado de la cuenta: sesión iniciada o no, y el último error a mostrar.
class AuthController extends ChangeNotifier {
  AuthController(this._service) {
    signedIn = _service.isSignedIn;
    _sub = _service.signedInChanges.listen((v) {
      if (v != signedIn) {
        signedIn = v;
        notifyListeners();
      }
    });
  }

  final AuthService _service;
  late final StreamSubscription<bool> _sub;
  bool signedIn = false;
  bool busy = false;
  AuthFailure? error;

  String? get email => _service.email;
  String? get userId => _service.userId;

  Future<T?> _run<T>(Future<T> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      return await action();
    } on AuthException catch (e) {
      error = e.failure;
      return null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async =>
      await _run(() async {
        await _service.signIn(email, password);
        return true;
      }) ??
      false;

  /// Devuelve null si falló; si no, si hay que confirmar el correo.
  Future<SignUpResult?> signUp(String email, String password) => _run(() => _service.signUp(email, password));

  Future<void> signInWithGoogle() => _run(_service.signInWithGoogle);

  Future<bool> sendPasswordReset(String email) async =>
      await _run(() async {
        await _service.sendPasswordReset(email);
        return true;
      }) ??
      false;

  Future<void> signOut() => _run(_service.signOut);

  /// Devuelve true si la cuenta se borró.
  Future<bool> deleteAccount() async =>
      await _run(() async {
        await _service.deleteAccount();
        return true;
      }) ??
      false;

  void clearError() {
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
