import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthFailure implements Exception {
  invalidCredentials,
  emailNotConfirmed,
  tooManyAttempts,
  unavailable,
}

class AuthService {
  AuthService(this._client);

  final GoTrueClient _client;

  String? currentUserId() => _client.currentUser?.id;

  Stream<void> signedOutEvents() => _client.onAuthStateChange.where(
    (change) => change.event == AuthChangeEvent.signedOut,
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
