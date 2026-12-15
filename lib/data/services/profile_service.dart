import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  ProfileService(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>?> fetchProfile(String userId) => _client
      .from('profiles')
      .select('id, role, name, avatar_path')
      .eq('id', userId)
      .maybeSingle();

  Future<String> signedAvatarUrl(String path) {
    const oneHourInSeconds = 3600;
    return _client.storage
        .from('avatars')
        .createSignedUrl(path, oneHourInSeconds);
  }

  Future<void> uploadAvatar(String path, Uint8List png) => _client.storage
      .from('avatars')
      .uploadBinary(
        path,
        png,
        fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
      );

  Future<void> updateAvatarPath(String userId, String path) =>
      _client.from('profiles').update({'avatar_path': path}).eq('id', userId);
}
