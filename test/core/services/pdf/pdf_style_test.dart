import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/services/pdf/models/pdf_style.dart';
import 'package:receipt_maker/core/services/pdf/pdf_style_css.dart';

void main() {
  group('PdfStyle', () {
    test('round-trips through JSON', () {
      const style = PdfStyle(
        fontScale: PdfFontScale.large,
        logoSize: PdfLogoSize.extraLarge,
        hidden: {PdfPart.dueDate, PdfPart.billTo},
      );
      expect(PdfStyle.fromJson(style.toJson()), style);
    });

    test('bad or missing JSON falls back to defaults', () {
      expect(PdfStyle.fromJson(null), const PdfStyle());
      expect(PdfStyle.fromJson('not json'), const PdfStyle());
      expect(
        PdfStyle.fromJson('{"fontScale":"huge","hidden":["nope","terms"]}'),
        const PdfStyle(hidden: {PdfPart.terms}),
      );
    });

    test('toggling hides and shows a part', () {
      final hidden = const PdfStyle().toggled(PdfPart.logo, show: false);
      expect(hidden.shows(PdfPart.logo), isFalse);
      expect(
        hidden.toggled(PdfPart.logo, show: true).shows(PdfPart.logo),
        true,
      );
    });
  });

  group('PdfStyleCss', () {
    const html = '<style>p { font-size: 10pt; }</style><p>x</p>';

    test('default style leaves the HTML alone', () {
      expect(PdfStyleCss.apply(html, const PdfStyle()), html);
    });

    test('scales every pt font size', () {
      final out = PdfStyleCss.apply(
        html,
        const PdfStyle(fontScale: PdfFontScale.small),
      );
      expect(out, contains('font-size: 9.00pt'));
    });

    test('sets the logo size', () {
      final out = PdfStyleCss.apply(
        html,
        const PdfStyle(logoSize: PdfLogoSize.small),
      );
      expect(out, contains('.logo { max-height: 12mm !important;'));
    });
  });
}
