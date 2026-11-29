import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/utils/png_size.dart';

void main() {
  test('reads width and height from the PNG header', () {
    final header = Uint8List(24)
      ..setAll(0, [137, 80, 78, 71, 13, 10, 26, 10])
      ..buffer.asByteData().setUint32(16, 909)
      ..buffer.asByteData().setUint32(20, 1286);
    expect(PngSize.of(header), (909, 1286));
  });

  test('returns null for bytes that are not a PNG', () {
    expect(PngSize.of(Uint8List(24)), isNull);
    expect(PngSize.of(Uint8List(4)), isNull);
  });
}
