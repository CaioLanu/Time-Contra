import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/repositories/photo_repository.dart';
import 'package:timecontra/data/repositories/session_repository.dart';
import 'package:timecontra/domain/models/auth_failure.dart';
import 'package:timecontra/domain/models/photo_source.dart';
import 'package:timecontra/domain/models/profile.dart';
import 'package:timecontra/ui/accounts/view_models/sign_up_view_model.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_pending_avatar_store.dart';
import '../../fakes/fake_photo_picker_service.dart';
import '../../fakes/fake_profile_service.dart';

void main() {
  late FakeAuthService authService;
  late SessionRepository session;
  late FakePendingAvatarStore pendingAvatars;
  late FakePhotoPickerService photoPicker;
  late SignUpViewModel viewModel;

  setUp(() {
    authService = FakeAuthService(
      accounts: {
        'ana@exemplo.test': (password: 'senha-antiga', userId: 'ana-id'),
      },
    );
    session = SessionRepository(
      authService: authService,
      profileService: FakeProfileService(rows: {}),
      pendingAvatarStore: pendingAvatars = FakePendingAvatarStore(),
    );
    photoPicker = FakePhotoPickerService();
    viewModel = SignUpViewModel(session, PhotoRepository(photoPicker));
  });

  test('cenário 3 e dicionário de dados: cada campo recusa o valor inválido com a mensagem da spec', () {
    expect(
      viewModel.validateName(' A '),
      'Informe seu nome, com pelo menos 2 letras.',
    );
    expect(viewModel.validateName('Ana'), isNull);
    expect(viewModel.validateEmail('ana@'), 'Informe um e-mail válido.');
    expect(
      viewModel.validatePassword('1234567'),
      'A senha precisa ter pelo menos 8 caracteres.',
    );
    expect(viewModel.validatePassword('12345678'), isNull);
    expect(
      viewModel.validatePhone('(11) 9123'),
      'Informe um telefone com DDD.',
    );
    expect(viewModel.validatePhone('(11) 91234-5678'), isNull);
    expect(viewModel.validateRole(null), 'Escolha um perfil.');
    expect(viewModel.validateRole(Role.manager), isNull);
  });

  test(
    'cenário 1: cadastro envia nome, telefone e perfil e espera a confirmação',
    () async {
      final created = await viewModel.signUp(
        name: ' Bruno Gestor ',
        email: 'Bruno@Exemplo.test',
        password: '12345678',
        phone: '(11) 91234-5678',
        role: Role.manager,
      );

      expect(created, isTrue);
      expect(authService.signUps, hasLength(1));
      expect(authService.signUps.single.email, 'bruno@exemplo.test');
      expect(authService.signUps.single.data, {
        'name': 'Bruno Gestor',
        'phone': '11912345678',
        'role': 'manager',
      });
      expect(session.pendingConfirmationEmail(), 'bruno@exemplo.test');
    },
  );

  test(
    'cenário 4: e-mail já cadastrado segue para a mesma tela sem criar conta',
    () async {
      final created = await viewModel.signUp(
        name: 'Outra Pessoa',
        email: 'ana@exemplo.test',
        password: '12345678',
        phone: '21933334444',
        role: Role.renter,
      );

      expect(created, isTrue);
      expect(authService.signUps, isEmpty);
      expect(viewModel.errorMessage, isNull);
    },
  );

  test('cenário 17: falha de rede mantém a tela e mostra a mensagem', () async {
    authService.nextFailure = AuthFailure.unavailable;

    final created = await viewModel.signUp(
      name: 'Bruno',
      email: 'bruno@exemplo.test',
      password: '12345678',
      phone: '11912345678',
      role: Role.manager,
    );

    expect(created, isFalse);
    expect(
      viewModel.errorMessage,
      'Não foi possível criar a conta. Confira sua conexão e tente de novo.',
    );
    expect(session.pendingConfirmationEmail(), isNull);
  });

  test(
    'foto fora do formato ou do tamanho mostra a mensagem da spec',
    () async {
      photoPicker.rejectNext = true;

      await viewModel.pickPhoto(PhotoSource.gallery);

      expect(viewModel.photo, isNull);
      expect(
        viewModel.photoError,
        'A foto precisa ser JPEG ou PNG de até 5 MB.',
      );
    },
  );

  test(
    'cenário 18: a foto escolhida fica guardada até a primeira sessão',
    () async {
      final png = Uint8List.fromList([137, 80, 78, 71]);
      photoPicker.nextPhoto = png;
      await viewModel.pickPhoto(PhotoSource.camera);

      await viewModel.signUp(
        name: 'Bruno',
        email: 'Bruno@Exemplo.test',
        password: '12345678',
        phone: '11912345678',
        role: Role.manager,
      );

      expect(pendingAvatars.pending?.email, 'bruno@exemplo.test');
      expect(pendingAvatars.pending?.png, png);
    },
  );
}
