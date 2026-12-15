import 'dart:typed_data';

import 'package:timecontra/data/services/pending_avatar_store.dart';

class FakePendingAvatarStore implements PendingAvatarStore {
  ({String email, Uint8List png})? pending;

  @override
  Future<({String email, Uint8List png})?> load() async => pending;

  @override
  Future<void> save({required String email, required Uint8List png}) async {
    pending = (email: email, png: png);
  }

  @override
  Future<void> clear() async {
    pending = null;
  }
}
