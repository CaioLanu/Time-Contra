import '../../../data/repositories/session_repository.dart';

class FieldsViewModel {
  FieldsViewModel(this._session);

  final SessionRepository _session;

  String managerName() => _session.currentProfile()?.name ?? '';

  Future<String?> avatarUrl() => _session.avatarUrl();

  Future<void> signOut() => _session.signOut();
}
