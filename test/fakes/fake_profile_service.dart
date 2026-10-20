import 'package:timecontra/data/services/profile_service.dart';

class FakeProfileService implements ProfileService {
  FakeProfileService({required this.rows});

  final Map<String, Map<String, dynamic>> rows;

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async =>
      rows[userId];

  @override
  Future<String> signedAvatarUrl(String path) async =>
      'https://avatars.test/$path';
}
