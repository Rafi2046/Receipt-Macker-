import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/services/pdf/image_band_trimmer.dart';

/// A [width]×[height] RGBA image; [paint] gives the RGB for each pixel.
Uint8List image(int width, int height, List<int> Function(int x, int y) paint) {
  final out = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      final c = paint(x, y);
      out
        ..[i] = c[0]
        ..[i + 1] = c[1]
        ..[i + 2] = c[2]
        ..[i + 3] = 255;
    }
  }
  return out;
}

List<int> pixel(Uint8List rgba, int width, int x, int y) {
  final i = (y * width + x) * 4;
  return [rgba[i], rgba[i + 1], rgba[i + 2]];
}

const blue = [30, 58, 138];
const white = [255, 255, 255];
const ink = [20, 20, 20];

void main() {
  const w = 20;
  const h = 200;

  test('cuts a long solid band and keeps the content around it', () {
    // Busy rows 0-39 (header) and 180-199 (footer), solid blue between.
    final img = image(w, h, (x, y) {
      final busy = y < 40 || y >= 180;
      return busy && x.isEven ? ink : blue;
    });
    final band = ImageBandTrimmer.longestBand(img, w, h);
    expect(band, (start: 40, end: 180));

    final out = ImageBandTrimmer.trim(img, w, h);
    final keep = (h * ImageBandTrimmer.keepFraction).round();
    expect(out.height, h - (140 - 2 * keep));
    // The header and the footer are untouched.
    expect(pixel(out.pixels, w, 0, 0), ink);
    expect(pixel(out.pixels, w, 0, out.height - 1), ink);
    // The kept strip is still solid blue, so there is no seam.
    expect(pixel(out.pixels, w, 1, 40 + keep), blue);
  });

  test('leaves a page without a long solid band unchanged', () {
    final img = image(w, h, (x, y) => (x + y).isEven ? ink : white);
    final out = ImageBandTrimmer.trim(img, w, h);
    expect(out.height, h);
    expect(identical(out.pixels, img), isTrue);
  });

  test('ignores a short solid band', () {
    final img = image(w, h, (x, y) {
      final solid = y >= 100 && y < 110; // 5% of the page
      return solid || x.isOdd ? white : ink;
    });
    expect(ImageBandTrimmer.longestBand(img, w, h), isNull);
  });

  test('does not join two solid bands of different colours', () {
    // 0-99 white, 100-199 blue: two bands of 100, never one of 200.
    final img = image(w, h, (x, y) => y < 100 ? white : blue);
    final band = ImageBandTrimmer.longestBand(img, w, h)!;
    expect(band.end - band.start, 100);
  });

  test('a diagonal decoration is not a solid band', () {
    // Every row has a blue/white edge at a different x.
    final img = image(w, h, (x, y) => x < y % w ? blue : white);
    expect(ImageBandTrimmer.longestBand(img, w, h), isNull);
  });

  test('flattens see-through pixels onto white', () {
    final rgba = Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 255, 200, 0, 0, 128]);
    final out = ImageBandTrimmer.flattenOnWhite(rgba);
    expect(out.sublist(0, 4), [255, 255, 255, 255]); // clear -> white
    expect(out.sublist(4, 8), [0, 0, 0, 255]); // opaque unchanged
    expect(out[11], 255);
    expect(out[8], (200 * 128 + 255 * 127) ~/ 255);
    expect(rgba[3], 0, reason: 'input is not modified');
  });
}
