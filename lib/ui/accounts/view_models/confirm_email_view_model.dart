import 'package:flutter/foundation.dart';

import '../../../data/repositories/session_repository.dart';
import '../../../data/services/auth_service.dart';

class ConfirmEmailViewModel extends ChangeNotifier {
  ConfirmEmailViewModel(
    this._session, {
    required DateTime Function() clock,
    bool fromSignIn = false,
  }) : _clock = clock,
       _lastSentAt = clock() {
    final email = _session.pendingConfirmationEmail();
    notice = fromSignIn && _session.confirmationResent()
        ? 'Confirme seu e-mail para entrar. Enviamos um novo link para $email.'
        : 'Enviamos um link de confirmação para $email. Abra o link para entrar.';
  }

  final SessionRepository _session;
  final DateTime Function() _clock;
  DateTime _lastSentAt;
  late String notice;
  String? errorMessage;

  int secondsUntilResend() {
    const cooldownSeconds = 60;
    final elapsed = _clock().difference(_lastSentAt).inSeconds;
    return elapsed >= cooldownSeconds ? 0 : cooldownSeconds - elapsed;
  }

  Future<void> resend() async {
    if (secondsUntilResend() > 0) return;
    final failure = await _session.resendConfirmation();
    errorMessage = switch (failure) {
      null => null,
      AuthFailure.tooManyAttempts =>
        'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.',
      AuthFailure.invalidCredentials ||
      AuthFailure.emailNotConfirmed ||
      AuthFailure.unavailable => 'Não foi possível reenviar o e-mail. Confira sua conexão e tente de novo.',
    };
    if (failure == null) {
      _lastSentAt = _clock();
      notice =
          'Enviamos um novo link para ${_session.pendingConfirmationEmail()}.';
    }
    notifyListeners();
  }
}
