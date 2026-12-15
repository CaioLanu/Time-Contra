import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:timecontra/data/services/photo_picker_service.dart';

void main() {
  const fiveMegabytes = 5 * 1024 * 1024;

  Uint8List withHeader(List<int> header, int length) =>
      Uint8List(length)..setRange(0, header.length, header);

  test('aceita JPEG e PNG de qualquer tamanho, porque o app reduz a foto', () {
    expect(isJpegOrPng(withHeader([0xFF, 0xD8, 0xFF], 1024)), isTrue);
    expect(
      isJpegOrPng(withHeader([0x89, 0x50, 0x4E, 0x47], fiveMegabytes * 7)),
      isTrue,
    );
  });

  test('recusa outro formato', () {
    expect(isJpegOrPng(withHeader([0x47, 0x49, 0x46, 0x38], 1024)), isFalse);
    expect(isJpegOrPng(Uint8List(2)), isFalse);
  });

  test('a foto reduzida passa só com até 5 MB', () {
    expect(fitsAvatarLimit(Uint8List(fiveMegabytes)), isTrue);
    expect(fitsAvatarLimit(Uint8List(fiveMegabytes + 1)), isFalse);
  });
}
