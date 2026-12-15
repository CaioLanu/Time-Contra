import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/repositories/session_repository.dart';
import 'package:timecontra/domain/models/profile.dart';
import 'package:timecontra/ui/accounts/view_models/confirm_email_view_model.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_pending_avatar_store.dart';
import '../../fakes/fake_profile_service.dart';

void main() {
  late FakeAuthService authService;
  late DateTime now;
  late ConfirmEmailViewModel viewModel;

  setUp(() async {
    authService = FakeAuthService(accounts: {});
    final session = SessionRepository(
      authService: authService,
      profileService: FakeProfileService(rows: {}),
      pendingAvatarStore: FakePendingAvatarStore(),
    );
    await session.signUp(
      name: 'Bruno',
      email: 'bruno@exemplo.test',
      password: '12345678',
      phone: '11912345678',
      role: Role.manager,
    );
    now = DateTime.utc(2026, 10, 20, 12);
    viewModel = ConfirmEmailViewModel(session, clock: () => now);
  });

  test(
    'cenário 6: o reenvio só libera 60 segundos depois do último envio',
    () async {
      expect(viewModel.secondsUntilResend(), 60);

      now = now.add(const Duration(seconds: 59));
      await viewModel.resend();

      expect(viewModel.secondsUntilResend(), 1);
      expect(authService.resentTo, isEmpty);
    },
  );

  test(
    'cenário 6: o reenvio manda o link, mostra a mensagem e reinicia a espera',
    () async {
      now = now.add(const Duration(seconds: 60));

      await viewModel.resend();

      expect(authService.resentTo, ['bruno@exemplo.test']);
      expect(
        viewModel.notice,
        'Enviamos um novo link para bruno@exemplo.test.',
      );
      expect(viewModel.secondsUntilResend(), 60);
    },
  );

  test(
    'cenário 9: sem reenvio no login, a tela não promete um link novo',
    () async {
      final rateLimited = FakeAuthService(
        accounts: {
          'ana@exemplo.test': (password: '12345678', userId: 'ana-id'),
        },
      )..unconfirmedEmails.add('ana@exemplo.test');
      final limitedSession = SessionRepository(
        authService: rateLimited,
        profileService: FakeProfileService(rows: {}),
        pendingAvatarStore: FakePendingAvatarStore(),
      );
      rateLimited.failResend = true;
      await limitedSession.signIn(
        email: 'ana@exemplo.test',
        password: '12345678',
      );

      final viewModel = ConfirmEmailViewModel(
        limitedSession,
        clock: () => now,
        fromSignIn: true,
      );
      expect(
        viewModel.notice,
        'Enviamos um link de confirmação para ana@exemplo.test. Abra o link para entrar.',
      );
    },
  );
}
