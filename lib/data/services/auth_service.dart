import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthFailure implements Exception {
  invalidCredentials,
  emailNotConfirmed,
  tooManyAttempts,
  unavailable,
}

// O gotrue lê o error_code da URL do link e o põe em statusCode. Os outros erros
// do stream, como a falha de rede ao renovar o token, não vêm de um link.
bool isExpiredLink(Object error) =>
    error is AuthException && error.statusCode == 'otp_expired';

// Para e-mail de conta já confirmada, o Supabase recusa o cadastro. O app segue
// como se tivesse aceitado, para não revelar que a conta existe (cenário 4).
bool isExistingAccount(AuthException error) =>
    error.code == 'user_already_exists';

class AuthService {
  AuthService(this._client);

  final GoTrueClient _client;

  String? currentUserId() => _client.currentUser?.id;

  String? currentUserEmail() => _client.currentUser?.email;

  Stream<void> signedOutEvents() => _client.onAuthStateChange.where(
    (change) => change.event == AuthChangeEvent.signedOut,
  );

  Stream<void> signedInEvents() => _client.onAuthStateChange.where(
    (change) => change.event == AuthChangeEvent.signedIn,
  );

  Stream<void> expiredLinks() => _client.onAuthStateChange.transform(
    StreamTransformer<AuthState, void>.fromHandlers(
      handleData: (_, _) {},
      handleError: (error, _, sink) {
        if (isExpiredLink(error)) sink.add(null);
      },
    ),
  );

  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response;
    try {
      response = await _client.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (error) {
      throw _failureFor(error);
    }
    final user = response.user;
    if (user == null) throw AuthFailure.unavailable;
    return user.id;
  }

  Future<void> signUp({
    required String email,
    required String password,
    required Map<String, String> profile,
  }) async {
    try {
      await _client.signUp(
        email: email,
        password: password,
        emailRedirectTo: _confirmationRedirect(),
        data: profile,
      );
    } on AuthException catch (error) {
      if (isExistingAccount(error)) return;
      throw _failureFor(error);
    }
  }

  Future<void> resendConfirmation(String email) async {
    try {
      await _client.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: _confirmationRedirect(),
      );
    } on AuthException catch (error) {
      throw _failureFor(error);
    }
  }

  Future<void> signOut() => _client.signOut();

  String _confirmationRedirect() =>
      kIsWeb ? '${Uri.base.origin}/' : 'br.com.timecontra.app://login';

  AuthFailure _failureFor(AuthException error) =>
      switch ((error.code, error.statusCode)) {
        ('invalid_credentials', _) => AuthFailure.invalidCredentials,
        ('email_not_confirmed', _) => AuthFailure.emailNotConfirmed,
        ('over_request_rate_limit' || 'over_email_send_rate_limit', _) ||
        (_, '429') => AuthFailure.tooManyAttempts,
        _ => AuthFailure.unavailable,
      };
}
