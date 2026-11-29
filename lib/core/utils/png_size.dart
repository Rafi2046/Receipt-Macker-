import 'dart:typed_data';

/// Reads a PNG's pixel size from its header without decoding the image.
abstract final class PngSize {
  static const List<int> _signature = [137, 80, 78, 71, 13, 10, 26, 10];

  /// The width and height are big-endian at bytes 16 and 20 (IHDR).
  static const int _widthOffset = 16;
  static const int _heightOffset = 20;
  static const int _headerLength = 24;

  /// (width, height), or null when [bytes] is not a PNG.
  static (int, int)? of(Uint8List bytes) {
    if (bytes.length < _headerLength) return null;
    for (var i = 0; i < _signature.length; i++) {
      if (bytes[i] != _signature[i]) return null;
    }
    final data = ByteData.sublistView(bytes);
    return (data.getUint32(_widthOffset), data.getUint32(_heightOffset));
  }
}
