import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/domain/models/profile.dart';
import 'package:timecontra/routing/router.dart';

void main() {
  const manager = Profile(id: 'manager-id', name: 'Gestor', role: Role.manager);
  const renter = Profile(id: 'renter-id', name: 'Locatário', role: Role.renter);

  test('sem sessão, qualquer rota leva a Entrar sem aviso', () {
    expect(
      redirectFor(null, Uri.parse('/manager'), awaitingConfirmation: false),
      (location: '/sign-in', notice: null),
    );
    expect(
      redirectFor(null, Uri.parse('/sign-in'), awaitingConfirmation: false),
      isNull,
    );
  });

  test('com sessão, Entrar leva à tela inicial do perfil', () {
    expect(
      redirectFor(
        manager,
        Uri.parse('/sign-in'),
        awaitingConfirmation: false,
      )?.location,
      '/manager',
    );
    expect(
      redirectFor(
        renter,
        Uri.parse('/sign-in'),
        awaitingConfirmation: false,
      )?.location,
      '/renter',
    );
  });

  test('cada perfil fica nas próprias rotas', () {
    expect(
      redirectFor(manager, Uri.parse('/manager'), awaitingConfirmation: false),
      isNull,
    );
    expect(
      redirectFor(renter, Uri.parse('/renter'), awaitingConfirmation: false),
      isNull,
    );
  });

  test('cenário 12: locatário em rota de gestor volta para Buscar campos com o aviso', () {
    expect(
      redirectFor(renter, Uri.parse('/manager'), awaitingConfirmation: false),
      (location: '/renter', notice: 'Esta área é só para gestores.'),
    );
  });

  test('gestor em rota de locatário volta para Meus campos com o aviso', () {
    expect(
      redirectFor(manager, Uri.parse('/renter'), awaitingConfirmation: false),
      (location: '/manager', notice: 'Esta área é só para locatários.'),
    );
  });

  test('sem sessão, Criar conta fica aberta', () {
    expect(
      redirectFor(null, Uri.parse('/sign-up'), awaitingConfirmation: false),
      isNull,
    );
  });

  test('Confirme seu e-mail só abre com um cadastro esperando confirmação', () {
    expect(
      redirectFor(
        null,
        Uri.parse('/confirm-email'),
        awaitingConfirmation: true,
      ),
      isNull,
    );
    expect(
      redirectFor(
        null,
        Uri.parse('/confirm-email'),
        awaitingConfirmation: false,
      ),
      (location: '/sign-in', notice: null),
    );
  });
}
