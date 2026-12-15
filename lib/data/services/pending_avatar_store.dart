import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

class PendingAvatarStore {
  PendingAvatarStore(this._preferences);

  static const _emailKey = 'pending_avatar_email';
  static const _pngKey = 'pending_avatar_png';

  final SharedPreferencesAsync _preferences;

  Future<({String email, Uint8List png})?> load() async {
    final email = await _preferences.getString(_emailKey);
    final png = await _preferences.getString(_pngKey);
    if (email == null || png == null) return null;
    return (email: email, png: base64Decode(png));
  }

  Future<void> save({required String email, required Uint8List png}) async {
    await _preferences.setString(_emailKey, email);
    await _preferences.setString(_pngKey, base64Encode(png));
  }

  Future<void> clear() async {
    await _preferences.remove(_emailKey);
    await _preferences.remove(_pngKey);
  }
}
