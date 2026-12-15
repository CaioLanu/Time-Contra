import 'dart:typed_data';

import 'package:timecontra/data/services/profile_service.dart';

class FakeProfileService implements ProfileService {
  FakeProfileService({required this.rows});

  final Map<String, Map<String, dynamic>> rows;
  final Map<String, Uint8List> storedAvatars = {};

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async =>
      rows[userId];

  @override
  Future<String> signedAvatarUrl(String path) async =>
      'https://avatars.test/$path';

  @override
  Future<void> uploadAvatar(String path, Uint8List png) async {
    storedAvatars[path] = png;
  }

  @override
  Future<void> updateAvatarPath(String userId, String path) async {
    rows[userId]?['avatar_path'] = path;
  }
}
