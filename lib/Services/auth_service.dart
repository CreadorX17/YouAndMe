import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'supabase_config.dart';

/// Resultado de registrarse: si el correo hay que confirmarlo, todavía no hay sesión.
enum SignUpResult { signedIn, confirmEmail }

/// Motivos de error de cuenta que la interfaz traduce.
enum AuthFailure { invalidCredentials, emailNotConfirmed, weakPassword, alreadyRegistered, network, unknown }

class AuthException implements Exception {
  AuthException(this.failure);
  final AuthFailure failure;
  @override
  String toString() => 'AuthException($failure)';
}

/// Interfaz mínima de cuenta; así las pruebas usan una versión falsa sin red.
abstract class AuthService {
  bool get isSignedIn;
  String? get userId;
  String? get email;
  Stream<bool> get signedInChanges;

  Future<void> signIn(String email, String password);
  Future<SignUpResult> signUp(String email, String password);
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();

  /// Borra la cuenta en el servidor (y con ella la sesión de este dispositivo).
  Future<void> deleteAccount();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);
  final sb.SupabaseClient _client;

  static Future<SupabaseAuthService> init() async {
    await sb.Supabase.initialize(url: SupabaseConfig.url, publishableKey: SupabaseConfig.publishableKey);
    return SupabaseAuthService(sb.Supabase.instance.client);
  }

  sb.GoTrueClient get _auth => _client.auth;

  @override
  bool get isSignedIn => _auth.currentSession != null;
  @override
  String? get userId => _auth.currentUser?.id;
  @override
  String? get email => _auth.currentUser?.email;
  @override
  Stream<bool> get signedInChanges => _auth.onAuthStateChange.map((e) => e.session != null);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on sb.AuthException catch (e) {
      final m = e.message.toLowerCase();
      if (m.contains('invalid login')) throw AuthException(AuthFailure.invalidCredentials);
      if (m.contains('not confirmed')) throw AuthException(AuthFailure.emailNotConfirmed);
      if (m.contains('password')) throw AuthException(AuthFailure.weakPassword);
      if (m.contains('already')) throw AuthException(AuthFailure.alreadyRegistered);
      throw AuthException(AuthFailure.unknown);
    } on Exception {
      throw AuthException(AuthFailure.network);
    }
  }

  /// En el móvil los enlaces de correo abren la app (enlace profundo); en la web usan el Site URL.
  String? get _mobileRedirect => kIsWeb ? null : SupabaseConfig.mobileRedirect;

  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<SignUpResult> signUp(String email, String password) => _guard(() async {
        final r = await _auth.signUp(email: email.trim(), password: password, emailRedirectTo: _mobileRedirect);
        return r.session != null ? SignUpResult.signedIn : SignUpResult.confirmEmail;
      });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
        await _auth.signInWithOAuth(
          sb.OAuthProvider.google,
          redirectTo: _mobileRedirect,
        );
      });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.resetPasswordForEmail(email.trim(), redirectTo: _mobileRedirect));

  @override
  Future<void> signOut() => _guard(() => _auth.signOut());

  @override
  Future<void> deleteAccount() => _guard(() async {
        await _client.rpc('delete_my_account');
        // La cuenta ya no existe: solo se cierra la sesión de este dispositivo.
        await _auth.signOut(scope: sb.SignOutScope.local);
      });
}
