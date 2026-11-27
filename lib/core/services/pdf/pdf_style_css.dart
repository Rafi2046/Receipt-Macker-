import 'models/pdf_style.dart';

/// Applies a [PdfStyle]'s text and logo size to finished template HTML.
///
/// Every template sizes its text in `pt`, so scaling those values scales the
/// whole document evenly without touching each template.
abstract final class PdfStyleCss {
  static final RegExp _fontSize = RegExp(r'font-size:\s*([0-9.]+)pt');

  static String apply(String html, PdfStyle style) {
    var out = html;
    final factor = style.fontScale.factor;
    if (factor != 1) {
      out = out.replaceAllMapped(_fontSize, (m) {
        final pt = double.parse(m.group(1)!) * factor;
        return 'font-size: ${pt.toStringAsFixed(2)}pt';
      });
    }
    final logo = style.logoSize;
    if (logo != PdfLogoSize.medium) {
      out = out.replaceFirst(
        '</style>',
        '.logo { max-height: ${logo.maxHeightMm}mm !important; '
            'max-width: ${logo.maxWidthMm}mm !important; }</style>',
      );
    }
    return out;
  }
}
