import 'dart:typed_data';

/// Makes a page picture tidy for chat apps. Pure Dart, works on RGBA bytes.
///
/// A short invoice leaves a long empty area on an A4 page. When that area
/// is one solid colour (every row the same single colour), most of it is
/// cut out: rows above and below are untouched, so headers, decorations
/// and footers stay exactly as they were and there is no visible seam.
/// Pages without such a band come back unchanged.
abstract final class ImageBandTrimmer {
  /// Channel difference still treated as the same colour (anti-aliasing,
  /// rasteriser noise).
  static const int tolerance = 4;

  /// A band shorter than this share of the page is left alone.
  static const double minBandFraction = 0.12;

  /// Space kept above and below the cut, as a share of the page height.
  static const double keepFraction = 0.035;

  static const int _channels = 4;
  static const int _opaque = 255;

  /// Blends see-through pixels onto white paper, so PDF margins never turn
  /// black in apps that ignore transparency. Returns a new buffer.
  static Uint8List flattenOnWhite(Uint8List rgba) {
    final out = Uint8List.fromList(rgba);
    for (var i = 0; i < out.length; i += _channels) {
      final a = out[i + 3];
      if (a == _opaque) continue;
      for (var c = 0; c < 3; c++) {
        out[i + c] = (out[i + c] * a + _opaque * (_opaque - a)) ~/ _opaque;
      }
      out[i + 3] = _opaque;
    }
    return out;
  }

  /// Cuts the longest solid-colour band, keeping [keepFraction] of the page
  /// on each side of the cut. Returns the same pixels when there is none.
  static ({Uint8List pixels, int height}) trim(
    Uint8List rgba,
    int width,
    int height,
  ) {
    final band = longestBand(rgba, width, height);
    final keep = (height * keepFraction).round();
    if (band == null || band.end - band.start - 2 * keep <= 0) {
      return (pixels: rgba, height: height);
    }
    final cutStart = band.start + keep;
    final cutEnd = band.end - keep;
    final rowBytes = width * _channels;
    final out = Uint8List(rgba.length - (cutEnd - cutStart) * rowBytes)
      ..setRange(0, cutStart * rowBytes, rgba)
      ..setRange(
        cutStart * rowBytes,
        rgba.length - (cutEnd - cutStart) * rowBytes,
        rgba,
        cutEnd * rowBytes,
      );
    return (pixels: out, height: height - (cutEnd - cutStart));
  }

  /// Rows `[start, end)` of the longest run of solid rows sharing one
  /// colour, or null when no run reaches [minBandFraction] of the page.
  static ({int start, int end})? longestBand(
    Uint8List rgba,
    int width,
    int height,
  ) {
    ({int start, int end})? best;
    int? runStart;
    int? runColor;
    for (var y = 0; y <= height; y++) {
      final color = y < height ? _solidRowColor(rgba, width, y) : null;
      final continues =
          color != null && runColor != null && _same(color, runColor);
      if (continues) continue;
      if (runStart != null && (best == null || y - runStart > _len(best))) {
        best = (start: runStart, end: y);
      }
      runStart = color == null ? null : y;
      runColor = color;
    }
    if (best == null || _len(best) < height * minBandFraction) return null;
    return best;
  }

  static int _len(({int start, int end}) band) => band.end - band.start;

  /// The row's colour packed as 0xRRGGBB when every pixel matches the
  /// first one, else null.
  static int? _solidRowColor(Uint8List rgba, int width, int y) {
    final row = y * width * _channels;
    final first = _pack(rgba, row);
    for (var x = 1; x < width; x++) {
      if (!_same(_pack(rgba, row + x * _channels), first)) return null;
    }
    return first;
  }

  static int _pack(Uint8List rgba, int i) =>
      (rgba[i] << 16) | (rgba[i + 1] << 8) | rgba[i + 2];

  static bool _same(int a, int b) {
    for (var shift = 0; shift <= 16; shift += 8) {
      final d = ((a >> shift) & 0xFF) - ((b >> shift) & 0xFF);
      if (d.abs() > tolerance) return false;
    }
    return true;
  }
}
