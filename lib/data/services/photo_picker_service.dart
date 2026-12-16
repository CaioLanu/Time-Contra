import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

import '../../domain/models/photo_rejected.dart';
import '../../domain/models/photo_source.dart';

bool isJpegOrPng(Uint8List bytes) {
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

bool fitsAvatarLimit(Uint8List png) => png.length <= 5 * 1024 * 1024;

class PhotoPickerService {
  PhotoPickerService(this._picker);

  static const _avatarWidth = 512;

  final ImagePicker _picker;

  Future<Uint8List?> pick(PhotoSource source) async {
    // O maxWidth faz o celular reduzir a foto antes de entregá-la; a web pode
    // entregar o original. O limite de 5 MB vale para a foto já reduzida.
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: _avatarWidth.toDouble(),
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (!isJpegOrPng(bytes)) throw PhotoRejected();
    final png = await _shrinkToPng(bytes);
    if (!fitsAvatarLimit(png)) throw PhotoRejected();
    return png;
  }

  Future<Uint8List> _shrinkToPng(Uint8List bytes) async {
    final ui.Codec codec;
    try {
      codec = await ui.instantiateImageCodec(bytes, targetWidth: _avatarWidth);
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
