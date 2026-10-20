import 'package:timecontra/data/services/auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({required this.accounts});

  final Map<String, ({String password, String userId})> accounts;
  String? signedInUserId;
  SignInFailure? nextFailure;

  @override
  String? currentUserId() => signedInUserId;

  @override
  Stream<void> signedOutEvents() => const Stream.empty();

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final failure = nextFailure;
    if (failure != null) throw failure;
    final account = accounts[email];
    if (account == null || account.password != password) {
      throw SignInFailure.invalidCredentials;
    }
    signedInUserId = account.userId;
    return account.userId;
  }

  @override
  Future<void> signOut() async {
    signedInUserId = null;
  }
}
