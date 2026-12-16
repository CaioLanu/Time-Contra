import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/models/auth_failure.dart';
import '../../domain/models/profile.dart';
import '../services/auth_service.dart';
import '../services/pending_avatar_store.dart';
import '../services/profile_service.dart';

class SessionRepository extends ChangeNotifier {
  SessionRepository({
    required this._authService,
    required this._profileService,
    required this._pendingAvatarStore,
  }) {
    _signedOutEvents = _authService.signedOutEvents().listen((_) {
      if (_profile == null) return;
      _profile = null;
      notifyListeners();
    });
    _signedInEvents = _authService.signedInEvents().listen((_) {
      final userId = _authService.currentUserId();
      if (userId == null || _profile != null) return;
      _startSession(userId);
    });
  }

  final AuthService _authService;
  final ProfileService _profileService;
  final PendingAvatarStore _pendingAvatarStore;
  late final StreamSubscription<void> _signedOutEvents;
  late final StreamSubscription<void> _signedInEvents;
  Future<void>? _sessionStart;
  Profile? _profile;
  String? _pendingConfirmationEmail;
  bool _confirmationResent = false;

  Profile? currentProfile() => _profile;

  String? pendingConfirmationEmail() => _pendingConfirmationEmail;

  bool confirmationResent() => _confirmationResent;

  Stream<void> expiredLinks() => _authService.expiredLinks();

  Future<void> restore() async {
    final userId = _authService.currentUserId();
    if (userId == null) return;
    try {
      await _startSession(userId);
    } on Exception {
      // shortcut: a profile that fails to load at startup (offline) drops to sign-in, add a retry screen when offline use matters
      _profile = null;
      notifyListeners();
    }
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
      await _startSession(userId);
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.emailNotConfirmed) {
        _pendingConfirmationEmail = email;
        _confirmationResent = await resendConfirmation() == null;
      }
      return failure;
    } on Exception {
      return AuthFailure.unavailable;
    }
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

  Future<void> rememberPendingAvatar({
    required String email,
    required Uint8List png,
  }) => _pendingAvatarStore.save(email: email, png: png);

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

  Future<void> _startSession(String userId) =>
      _sessionStart ??= _loadSession(userId)
          .whenComplete(() => _sessionStart = null);

  Future<void> _loadSession(String userId) async {
    final profile = await _loadProfile(userId);
    _profile = profile == null ? null : await _uploadPendingAvatar(profile);
    notifyListeners();
  }

  Future<Profile> _uploadPendingAvatar(Profile profile) async {
    final pending = await _pendingAvatarStore.load();
    if (pending == null || pending.email != _authService.currentUserEmail()) {
      return profile;
    }
    final path = '${profile.id}/avatar.png';
    try {
      await _profileService.uploadAvatar(path, pending.png);
      await _profileService.updateAvatarPath(profile.id, path);
    } on Exception {
      // shortcut: a failed avatar upload stays pending and retries on the next session start, show a retry when users report missing photos
      return profile;
    }
    await _pendingAvatarStore.clear();
    return Profile(
      id: profile.id,
      name: profile.name,
      role: profile.role,
      avatarPath: path,
    );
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
    _signedInEvents.cancel();
    super.dispose();
  }
}
