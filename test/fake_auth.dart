import 'dart:async';

import 'package:you_and_me/Services/auth_service.dart';

/// Cuenta falsa para pruebas: no usa red.
class FakeAuthService implements AuthService {
  FakeAuthService([this._signedIn = false]);

  bool _signedIn;
  final _ctl = StreamController<bool>.broadcast();
  AuthFailure? failNext;
  SignUpResult signUpResult = SignUpResult.confirmEmail;
  final calls = <String>[];

  @override
  bool get isSignedIn => _signedIn;
  @override
  String? get userId => _signedIn ? 'u1' : null;
  @override
  String? get email => _signedIn ? 'me@test.invalid' : null;
  @override
  Stream<bool> get signedInChanges => _ctl.stream;

  void _set(bool v) {
    _signedIn = v;
    _ctl.add(v);
  }

  void _maybeFail() {
    final f = failNext;
    if (f != null) {
      failNext = null;
      throw AuthException(f);
    }
  }

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn:$email');
    _maybeFail();
    _set(true);
  }

  @override
  Future<SignUpResult> signUp(String email, String password) async {
    calls.add('signUp:$email');
    _maybeFail();
    if (signUpResult == SignUpResult.signedIn) _set(true);
    return signUpResult;
  }

  @override
  Future<void> signInWithGoogle() async {
    calls.add('google');
    _maybeFail();
    _set(true);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    _maybeFail();
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _set(false);
  }

  @override
  Future<void> deleteAccount() async {
    calls.add('delete');
    _maybeFail();
    _set(false);
  }
}
