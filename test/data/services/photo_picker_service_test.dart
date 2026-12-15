import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/services/photo_picker_service.dart';

void main() {
  const fiveMegabytes = 5 * 1024 * 1024;

  Uint8List withHeader(List<int> header, int length) =>
      Uint8List(length)..setRange(0, header.length, header);

  test('aceita JPEG e PNG de até 5 MB', () {
    expect(isAcceptedPhoto(withHeader([0xFF, 0xD8, 0xFF], 1024)), isTrue);
    expect(
      isAcceptedPhoto(withHeader([0x89, 0x50, 0x4E, 0x47], fiveMegabytes)),
      isTrue,
    );
  });

  test('recusa outro formato e arquivo acima de 5 MB', () {
    expect(
      isAcceptedPhoto(withHeader([0x47, 0x49, 0x46, 0x38], 1024)),
      isFalse,
    );
    expect(
      isAcceptedPhoto(withHeader([0xFF, 0xD8, 0xFF], fiveMegabytes + 1)),
      isFalse,
    );
  });
}
