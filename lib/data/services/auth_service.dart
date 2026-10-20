import 'package:supabase_flutter/supabase_flutter.dart';

enum SignInFailure implements Exception {
  invalidCredentials,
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
      throw switch ((error.code, error.statusCode)) {
        ('invalid_credentials', _) => SignInFailure.invalidCredentials,
        ('over_request_rate_limit', _) ||
        (_, '429') => SignInFailure.tooManyAttempts,
        _ => SignInFailure.unavailable,
      };
    }
    final user = response.user;
    if (user == null) throw SignInFailure.unavailable;
    return user.id;
  }

  Future<void> signOut() => _client.signOut();
}
