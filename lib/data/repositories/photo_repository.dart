import 'dart:typed_data';

import '../../domain/models/photo_source.dart';
import '../services/photo_picker_service.dart';

class PhotoRepository {
  PhotoRepository(this._picker);

  final PhotoPickerService _picker;

  Future<Uint8List?> pick(PhotoSource source) => _picker.pick(source);
}
