import 'dart:typed_data';

import 'package:timecontra/data/services/photo_picker_service.dart';
import 'package:timecontra/domain/models/photo_rejected.dart';
import 'package:timecontra/domain/models/photo_source.dart';

class FakePhotoPickerService implements PhotoPickerService {
  Uint8List? nextPhoto;
  bool rejectNext = false;

  @override
  Future<Uint8List?> pick(PhotoSource source) async {
    if (rejectNext) throw PhotoRejected();
    return nextPhoto;
  }
}
