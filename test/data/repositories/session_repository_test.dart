import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/repositories/session_repository.dart';
import 'package:timecontra/domain/models/profile.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_profile_service.dart';

void main() {
  late FakeAuthService authService;
  late SessionRepository session;

  setUp(() {
    authService = FakeAuthService(accounts: {});
    session = SessionRepository(
      authService: authService,
      profileService: FakeProfileService(
        rows: {
          'renter-id': {
            'id': 'renter-id',
            'role': 'renter',
            'name': 'Locatário',
            'avatar_path': null,
          },
        },
      ),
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
}
