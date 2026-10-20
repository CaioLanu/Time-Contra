import 'package:flutter/foundation.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../data/services/auth_service.dart';
import 'form_validators.dart' as form_validators;

class SignInViewModel extends ChangeNotifier {
  SignInViewModel(this._session);

  final SessionRepository _session;
  bool submitting = false;
  bool awaitingConfirmation = false;
  String? errorMessage;

  String? validateEmail(String? value) => form_validators.validateEmail(value);

  String? validatePassword(String? value) {
    final password = value ?? '';
    return password.isEmpty ? 'Informe sua senha.' : null;
  }

  Future<void> signIn({required String email, required String password}) async {
    submitting = true;
    errorMessage = null;
    notifyListeners();
    final failure = await _session.signIn(
      email: form_validators.normalizeEmail(email),
      password: password,
    );
    submitting = false;
    awaitingConfirmation = failure == AuthFailure.emailNotConfirmed;
    errorMessage = switch (failure) {
      null || AuthFailure.emailNotConfirmed => null,
      AuthFailure.invalidCredentials => 'E-mail ou senha incorretos.',
      AuthFailure.tooManyAttempts =>
        'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.',
      AuthFailure.unavailable =>
        'Não foi possível entrar. Confira sua conexão e tente de novo.',
    };
    notifyListeners();
  }
}
