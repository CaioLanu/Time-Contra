import 'dart:async';

import 'package:timecontra/data/services/auth_service.dart';
import 'package:timecontra/domain/models/auth_failure.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({required this.accounts});

  final Map<String, ({String password, String userId})> accounts;
  final Set<String> unconfirmedEmails = {};
  final List<({String email, Map<String, String> data})> signUps = [];
  final List<String> resentTo = [];
  final signedInByLink = StreamController<void>.broadcast();
  final expiredLinkOpened = StreamController<void>.broadcast();
  String? signedInUserId;
  String? signedInEmail;
  AuthFailure? nextFailure;
  bool failResend = false;

  @override
  String? currentUserId() => signedInUserId;

  @override
  String? currentUserEmail() => signedInEmail;

  @override
  Stream<void> signedOutEvents() => const Stream.empty();

  @override
  Stream<void> signedInEvents() => signedInByLink.stream;

  @override
  Stream<void> expiredLinks() => expiredLinkOpened.stream;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    _throwPendingFailure();
    final account = accounts[email];
    if (account == null || account.password != password) {
      throw AuthFailure.invalidCredentials;
    }
    if (unconfirmedEmails.contains(email)) throw AuthFailure.emailNotConfirmed;
    signedInUserId = account.userId;
    signedInEmail = email;
    return account.userId;
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required Map<String, String> profile,
  }) async {
    _throwPendingFailure();
    if (accounts.containsKey(email)) return;
    signUps.add((email: email, data: profile));
  }

  @override
  Future<void> resendConfirmation(String email) async {
    _throwPendingFailure();
    if (failResend) throw AuthFailure.tooManyAttempts;
    resentTo.add(email);
  }

  @override
  Future<void> signOut() async {
    signedInUserId = null;
    signedInEmail = null;
  }

  void _throwPendingFailure() {
    final failure = nextFailure;
    if (failure != null) throw failure;
  }
}
