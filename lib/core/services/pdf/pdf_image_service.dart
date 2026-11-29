import 'dart:io';
import 'dart:isolate';

import 'package:printing/printing.dart';

import 'image_band_trimmer.dart';
import 'models/rendered_pdf.dart';

/// Turns a made PDF into PNG pictures for chat apps: one per page, on
/// white, with a long solid empty band cut out (see [ImageBandTrimmer]).
class PdfImageService {
  /// Sharp on any phone and when zoomed in chat, still a small file.
  static const double shareDpi = 200;

  static const String mimeType = 'image/png';

  static const String _pdfExtension = '.pdf';

  /// Writes the pictures next to the PDF and returns their paths, in page
  /// order: `INV-0001.png`, or `INV-0001-1.png`, `INV-0001-2.png`…
  Future<List<String>> writePages(RenderedPdf pdf) async {
    final dir = File(pdf.path).parent.path;
    final base = pdf.fileName.endsWith(_pdfExtension)
        ? pdf.fileName.substring(0, pdf.fileName.length - _pdfExtension.length)
        : pdf.fileName;
    final paths = <String>[];
    var page = 0;
    await for (final raster in Printing.raster(pdf.bytes, dpi: shareDpi)) {
      page++;
      final width = raster.width;
      final height = raster.height;
      final pixels = raster.pixels;
      final trimmed = await Isolate.run(
        () => ImageBandTrimmer.trim(
          ImageBandTrimmer.flattenOnWhite(pixels),
          width,
          height,
        ),
      );
      final png = await PdfRaster(
        width,
        trimmed.height,
        trimmed.pixels,
      ).toPng();
      final suffix = pdf.pageCount > 1 ? '-$page' : '';
      final path = '$dir/$base$suffix.png';
      await File(path).writeAsBytes(png, flush: true);
      paths.add(path);
    }
    return paths;
  }
}
