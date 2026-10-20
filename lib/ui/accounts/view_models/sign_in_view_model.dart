import 'package:flutter/foundation.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../data/services/auth_service.dart';

class SignInViewModel extends ChangeNotifier {
  SignInViewModel(this._session);

  final SessionRepository _session;
  bool submitting = false;
  String? errorMessage;

  String? validateEmail(String? value) {
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    final email = value?.trim() ?? '';
    return emailPattern.hasMatch(email) ? null : 'Informe um e-mail válido.';
  }

  String? validatePassword(String? value) {
    final password = value ?? '';
    return password.isEmpty ? 'Informe sua senha.' : null;
  }

  Future<void> signIn({required String email, required String password}) async {
    submitting = true;
    errorMessage = null;
    notifyListeners();
    final failure = await _session.signIn(
      email: email.trim().toLowerCase(),
      password: password,
    );
    submitting = false;
    errorMessage = switch (failure) {
      null => null,
      SignInFailure.invalidCredentials => 'E-mail ou senha incorretos.',
      SignInFailure.tooManyAttempts =>
        'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.',
      SignInFailure.unavailable =>
        'Não foi possível entrar. Confira sua conexão e tente de novo.',
    };
    notifyListeners();
  }
}
