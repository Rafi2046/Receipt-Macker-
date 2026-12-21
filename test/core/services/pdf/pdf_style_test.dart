import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/services/pdf/models/pdf_style.dart';
import 'package:receipt_maker/core/services/pdf/pdf_style_css.dart';
import 'package:receipt_maker/core/services/pdf/stamp_placement.dart';
import 'package:receipt_maker/core/services/pdf/status_stamp_svg.dart';

void main() {
  group('PdfStyle', () {
    test('round-trips through JSON', () {
      const style = PdfStyle(
        fontScale: PdfFontScale.large,
        logoSize: PdfLogoSize.extraLarge,
        hidden: {PdfPart.dueDate, PdfPart.billTo},
        stampX: 0.2,
        stampY: 0.8,
        stampSize: PdfStampSize.large,
        stampColor: PdfStampColor.blue,
      );
      expect(PdfStyle.fromJson(style.toJson()), style);
    });

    test('stamp color is Auto unless saved otherwise', () {
      expect(const PdfStyle().stampColor, PdfStampColor.auto);
      // Styles saved before the stamp color existed.
      expect(
        PdfStyle.fromJson('{"stampSize":"large"}').stampColor,
        PdfStampColor.auto,
      );
      expect(
        PdfStyle.fromJson('{"stampColor":"purple"}').stampColor,
        PdfStampColor.auto,
      );
    });

    test('bad or missing JSON falls back to defaults', () {
      expect(PdfStyle.fromJson(null), const PdfStyle());
      expect(PdfStyle.fromJson('not json'), const PdfStyle());
      expect(
        PdfStyle.fromJson('{"fontScale":"huge","hidden":["nope","terms"]}'),
        const PdfStyle(hidden: {PdfPart.terms}),
      );
    });

    test('sameExceptStamp ignores only the seal', () {
      const a = PdfStyle();
      final moved = a
          .copyWith(
            stampX: 0.1,
            stampSize: PdfStampSize.large,
            stampColor: PdfStampColor.black,
          )
          .toggled(PdfPart.stamp, show: false);
      expect(a.sameExceptStamp(moved), isTrue);
      expect(a.sameExceptStamp(a.toggled(PdfPart.logo, show: false)), isFalse);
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

  test('a custom stamp sits where the user put it, minus the page margin', () {
    final html = StatusStampSvg.overlay(
      label: 'Paid',
      placement: StampPlacement.custom,
      x: 0.25,
      y: 0.5,
      sizeMm: 40,
    );
    expect(
      html,
      contains('left: calc(52.50mm - var(--qb-page-left) - 20.00mm)'),
    );
    expect(
      html,
      contains('top: calc(148.50mm - var(--qb-page-top) - 20.00mm)'),
    );
    expect(html, contains('width: 40.00mm'));
  });
}
