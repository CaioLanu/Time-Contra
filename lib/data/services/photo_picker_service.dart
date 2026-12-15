import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

import '../../domain/models/photo_rejected.dart';
import '../../domain/models/photo_source.dart';

bool isAcceptedPhoto(Uint8List bytes) {
  const maxBytes = 5 * 1024 * 1024;
  if (bytes.length > maxBytes) return false;
  final isJpeg =
      bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
  final isPng =
      bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
  return isJpeg || isPng;
}

class PhotoPickerService {
  PhotoPickerService(this._picker);

  final ImagePicker _picker;

  Future<Uint8List?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (!isAcceptedPhoto(bytes)) throw PhotoRejected();
    return _shrinkToPng(bytes);
  }

  Future<Uint8List> _shrinkToPng(Uint8List bytes) async {
    const avatarWidth = 512;
    final ui.Codec codec;
    try {
      codec = await ui.instantiateImageCodec(bytes, targetWidth: avatarWidth);
    } on Exception {
      throw PhotoRejected();
    }
    final frame = await codec.getNextFrame();
    final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    if (data == null) throw PhotoRejected();
    return data.buffer.asUint8List();
  }
}
