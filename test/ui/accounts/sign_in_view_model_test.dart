import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/repositories/session_repository.dart';
import 'package:timecontra/domain/models/auth_failure.dart';
import 'package:timecontra/domain/models/profile.dart';
import 'package:timecontra/ui/accounts/view_models/sign_in_view_model.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_pending_avatar_store.dart';
import '../../fakes/fake_profile_service.dart';

void main() {
  late FakeAuthService authService;
  late SessionRepository session;
  late SignInViewModel viewModel;

  setUp(() {
    authService = FakeAuthService(
      accounts: {
        'gestor@exemplo.test': (password: 'senha-certa', userId: 'manager-id'),
      },
    );
    session = SessionRepository(
      authService: authService,
      profileService: FakeProfileService(
        rows: {
          'manager-id': {
            'id': 'manager-id',
            'role': 'manager',
            'name': 'Gestor',
            'avatar_path': null,
          },
        },
      ),
      pendingAvatarStore: FakePendingAvatarStore(),
    );
    viewModel = SignInViewModel(session);
  });

  test('cenário 7: login certo abre a sessão com o perfil de gestor', () async {
    await viewModel.signIn(
      email: ' Gestor@Exemplo.test ',
      password: 'senha-certa',
    );

    expect(viewModel.errorMessage, isNull);
    expect(session.currentProfile()?.role, Role.manager);
    expect(session.currentProfile()?.name, 'Gestor');
  });

  test('cenário 8: senha errada mostra a mensagem e não abre sessão', () async {
    await viewModel.signIn(
      email: 'gestor@exemplo.test',
      password: 'senha-errada',
    );

    expect(viewModel.errorMessage, 'E-mail ou senha incorretos.');
    expect(session.currentProfile(), isNull);
  });

  test('limite de tentativas mostra a mensagem da regra 5', () async {
    authService.nextFailure = AuthFailure.tooManyAttempts;

    await viewModel.signIn(
      email: 'gestor@exemplo.test',
      password: 'senha-certa',
    );

    expect(
      viewModel.errorMessage,
      'Muitas tentativas seguidas. Espere alguns minutos e tente de novo.',
    );
  });

  test(
    'cenário 9: conta sem confirmação reenvia o link e espera a confirmação',
    () async {
      authService.unconfirmedEmails.add('gestor@exemplo.test');

      await viewModel.signIn(
        email: 'gestor@exemplo.test',
        password: 'senha-certa',
      );

      expect(viewModel.awaitingConfirmation, isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(authService.resentTo, ['gestor@exemplo.test']);
      expect(session.pendingConfirmationEmail(), 'gestor@exemplo.test');
      expect(session.currentProfile(), isNull);
    },
  );

  test('e-mail e senha são validados antes de enviar', () {
    expect(viewModel.validateEmail('nao-e-email'), 'Informe um e-mail válido.');
    expect(viewModel.validateEmail('gestor@exemplo.test'), isNull);
    expect(viewModel.validatePassword(''), 'Informe sua senha.');
    expect(viewModel.validatePassword('qualquer'), isNull);
  });
}
