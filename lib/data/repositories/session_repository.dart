import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class SessionRepository extends ChangeNotifier {
  SessionRepository({
    required this._authService,
    required this._profileService,
  }) {
    _signedOutEvents = _authService.signedOutEvents().listen((_) {
      if (_profile == null) return;
      _profile = null;
      notifyListeners();
    });
  }

  final AuthService _authService;
  final ProfileService _profileService;
  late final StreamSubscription<void> _signedOutEvents;
  Profile? _profile;
  String? _pendingConfirmationEmail;
  bool _confirmationResent = false;

  Profile? currentProfile() => _profile;

  String? pendingConfirmationEmail() => _pendingConfirmationEmail;

  bool confirmationResent() => _confirmationResent;

  Future<void> restore() async {
    final userId = _authService.currentUserId();
    if (userId == null) return;
    try {
      _profile = await _loadProfile(userId);
    } on Exception {
      // shortcut: a profile that fails to load at startup (offline) drops to sign-in, add a retry screen when offline use matters
      _profile = null;
    }
    notifyListeners();
  }

  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userId = await _authService.signIn(
        email: email,
        password: password,
      );
      _profile = await _loadProfile(userId);
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.emailNotConfirmed) {
        _pendingConfirmationEmail = email;
        _confirmationResent = await resendConfirmation() == null;
      }
      return failure;
    } on Exception {
      return AuthFailure.unavailable;
    }
    notifyListeners();
    return null;
  }

  Future<AuthFailure?> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required Role role,
  }) async {
    try {
      await _authService.signUp(
        email: email,
        password: password,
        profile: {'name': name, 'phone': phone, 'role': role.name},
      );
    } on AuthFailure catch (failure) {
      return failure;
    } on Exception {
      return AuthFailure.unavailable;
    }
    _pendingConfirmationEmail = email;
    notifyListeners();
    return null;
  }

  Future<AuthFailure?> resendConfirmation() async {
    final email = _pendingConfirmationEmail;
    if (email == null) return AuthFailure.unavailable;
    try {
      await _authService.resendConfirmation(email);
    } on AuthFailure catch (failure) {
      return failure;
    } on Exception {
      return AuthFailure.unavailable;
    }
    return null;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _profile = null;
    notifyListeners();
  }

  Future<String?> avatarUrl() async {
    final path = _profile?.avatarPath;
    if (path == null) return null;
    return _profileService.signedAvatarUrl(path);
  }

  Future<Profile?> _loadProfile(String userId) async {
    final row = await _profileService.fetchProfile(userId);
    if (row == null) return null;
    return Profile(
      id: row['id'] as String,
      name: row['name'] as String,
      role: Role.values.byName(row['role'] as String),
      avatarPath: row['avatar_path'] as String?,
    );
  }

  @override
  void dispose() {
    _signedOutEvents.cancel();
    super.dispose();
  }
}
