import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timecontra/data/services/auth_service.dart';

void main() {
  test('o link vencido ou já usado conta como link expirado', () {
    final fromLink = AuthException(
      'Email link is invalid or has expired',
      statusCode: 'otp_expired',
      code: 'access_denied',
    );

    expect(isExpiredLink(fromLink), isTrue);
  });

  test('falha de rede na renovação do token não conta como link expirado', () {
    expect(isExpiredLink(AuthRetryableFetchException()), isFalse);
    expect(isExpiredLink(AuthException('Session expired.')), isFalse);
    expect(isExpiredLink(Exception('offline')), isFalse);
  });

  test(
    'cenário 4: e-mail de conta já confirmada conta como cadastro aceito',
    () {
      final existing = AuthApiException(
        'User already registered',
        statusCode: '422',
        code: 'user_already_exists',
      );

      expect(isExistingAccount(existing), isTrue);
      expect(isExistingAccount(AuthException('Signups not allowed')), isFalse);
    },
  );
}
