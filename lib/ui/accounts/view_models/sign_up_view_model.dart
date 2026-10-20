import 'package:flutter/foundation.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../domain/models/profile.dart';
import 'form_validators.dart' as form_validators;

class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel(this._session);

  final SessionRepository _session;
  bool submitting = false;
  String? errorMessage;

  String? validateName(String? value) {
    final length = value?.trim().length ?? 0;
    return length >= 2 && length <= 80
        ? null
        : 'Informe seu nome, com pelo menos 2 letras.';
  }

  String? validateEmail(String? value) => form_validators.validateEmail(value);

  String? validatePassword(String? value) {
    final length = value?.length ?? 0;
    return length >= 8 && length <= 72
        ? null
        : 'A senha precisa ter pelo menos 8 caracteres.';
  }

  String? validatePhone(String? value) {
    final digits = _digitsOf(value ?? '').length;
    return digits == 10 || digits == 11 ? null : 'Informe um telefone com DDD.';
  }

  String? validateRole(Role? value) =>
      value == null ? 'Escolha um perfil.' : null;

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required Role role,
  }) async {
    submitting = true;
    errorMessage = null;
    notifyListeners();
    final failure = await _session.signUp(
      name: name.trim(),
      email: form_validators.normalizeEmail(email),
      password: password,
      phone: _digitsOf(phone),
      role: role,
    );
    submitting = false;
    errorMessage = switch (failure) {
      null => null,
      AuthFailure.tooManyAttempts =>
        'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.',
      AuthFailure.invalidCredentials ||
      AuthFailure.emailNotConfirmed ||
      AuthFailure.unavailable =>
        'Não foi possível criar a conta. Confira sua conexão e tente de novo.',
    };
    notifyListeners();
    return failure == null;
  }

  String _digitsOf(String value) => value.replaceAll(RegExp(r'\D'), '');
}
