import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/domain/models/profile.dart';
import 'package:timecontra/routing/router.dart';

void main() {
  const manager = Profile(id: 'manager-id', name: 'Gestor', role: Role.manager);
  const renter = Profile(id: 'renter-id', name: 'Locatário', role: Role.renter);

  test('sem sessão, qualquer rota leva a Entrar sem aviso', () {
    expect(redirectFor(null, Uri.parse('/manager')), (
      location: '/sign-in',
      notice: null,
    ));
    expect(redirectFor(null, Uri.parse('/sign-in')), isNull);
  });

  test('com sessão, Entrar leva à tela inicial do perfil', () {
    expect(redirectFor(manager, Uri.parse('/sign-in'))?.location, '/manager');
    expect(redirectFor(renter, Uri.parse('/sign-in'))?.location, '/renter');
  });

  test('cada perfil fica nas próprias rotas', () {
    expect(redirectFor(manager, Uri.parse('/manager')), isNull);
    expect(redirectFor(renter, Uri.parse('/renter')), isNull);
  });

  test('cenário 12: locatário em rota de gestor volta para Buscar campos com o aviso', () {
    expect(redirectFor(renter, Uri.parse('/manager')), (
      location: '/renter',
      notice: 'Esta área é só para gestores.',
    ));
  });

  test('gestor em rota de locatário volta para Meus campos com o aviso', () {
    expect(redirectFor(manager, Uri.parse('/renter')), (
      location: '/manager',
      notice: 'Esta área é só para locatários.',
    ));
  });
}
