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
}
