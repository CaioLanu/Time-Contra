import '../../../data/repositories/session_repository.dart';

class SearchViewModel {
  SearchViewModel(this._session);

  final SessionRepository _session;

  String renterName() => _session.currentProfile()?.name ?? '';

  Future<String?> avatarUrl() => _session.avatarUrl();

  Future<void> signOut() => _session.signOut();
}
