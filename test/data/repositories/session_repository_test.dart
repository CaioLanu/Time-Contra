import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/repositories/session_repository.dart';
import 'package:timecontra/domain/models/profile.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_pending_avatar_store.dart';
import '../../fakes/fake_profile_service.dart';

void main() {
  late FakeAuthService authService;
  late FakeProfileService profileService;
  late FakePendingAvatarStore pendingAvatars;
  late SessionRepository session;

  setUp(() {
    authService = FakeAuthService(
      accounts: {
        'locatario@exemplo.test': (password: '12345678', userId: 'renter-id'),
      },
    );
    profileService = FakeProfileService(
      rows: {
        'renter-id': {
          'id': 'renter-id',
          'role': 'renter',
          'name': 'Locatário',
          'avatar_path': null,
        },
      },
    );
    pendingAvatars = FakePendingAvatarStore();
    session = SessionRepository(
      authService: authService,
      profileService: profileService,
      pendingAvatarStore: pendingAvatars,
    );
  });

  test('cenário 15: a sessão guardada no aparelho volta com o perfil ao abrir o app', () async {
    authService.signedInUserId = 'renter-id';

    await session.restore();

    expect(session.currentProfile()?.role, Role.renter);
  });

  test('cenário 15: Sair encerra a sessão e limpa o perfil', () async {
    authService.signedInUserId = 'renter-id';
    await session.restore();

    await session.signOut();

    expect(session.currentProfile(), isNull);
    expect(authService.currentUserId(), isNull);
  });

  test(
    'cenário 2: a sessão aberta pelo link de confirmação carrega o perfil',
    () async {
      authService.signedInUserId = 'renter-id';
      authService.signedInEmail = 'locatario@exemplo.test';

      authService.signedInByLink.add(null);
      await pumpEventQueue();

      expect(session.currentProfile()?.role, Role.renter);
    },
  );

  test(
    'cenário 18: a foto guardada no aparelho sobe na primeira sessão',
    () async {
      final png = Uint8List.fromList([137, 80, 78, 71]);
      pendingAvatars.pending = (email: 'locatario@exemplo.test', png: png);

      await session.signIn(
        email: 'locatario@exemplo.test',
        password: '12345678',
      );

      expect(profileService.storedAvatars['renter-id/avatar.png'], png);
      expect(session.currentProfile()?.avatarPath, 'renter-id/avatar.png');
      expect(pendingAvatars.pending, isNull);
    },
  );

  test(
    'a foto guardada de outro cadastro não sobe para a conta que entrou',
    () async {
      pendingAvatars.pending = (
        email: 'outra@exemplo.test',
        png: Uint8List.fromList([137, 80, 78, 71]),
      );

      await session.signIn(
        email: 'locatario@exemplo.test',
        password: '12345678',
      );

      expect(profileService.storedAvatars, isEmpty);
      expect(session.currentProfile()?.avatarPath, isNull);
      expect(pendingAvatars.pending, isNotNull);
    },
  );

  test(
    'cenário 5: link vencido chega como aviso para levar a Entrar',
    () async {
      var expiredLinks = 0;
      session.expiredLinks().listen((_) => expiredLinks++);

      authService.expiredLinkOpened.add(null);
      await pumpEventQueue();

      expect(expiredLinks, 1);
    },
  );
}
