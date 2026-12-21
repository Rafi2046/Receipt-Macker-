import 'package:freezed_annotation/freezed_annotation.dart';

import '../stamp_placement.dart';
import 'pdf_field.dart';
import 'pdf_line.dart';
import 'pdf_party.dart';

part 'pdf_document.freezed.dart';

/// Everything a template prints, already localized and formatted, so
/// templates only lay it out. Used for invoices now and receipts in M6.
@freezed
abstract class PdfDocument with _$PdfDocument {
  const PdfDocument._();

  const factory PdfDocument({
    /// `en` or `bn`: the HTML language and the page-number digits.
    required String languageCode,

    /// "Invoice", "ইনভয়েস", "Receipt"…
    required String title,
    required String number,
    required PdfParty seller,

    /// Issue date, due date… under the title.
    required List<PdfField> meta,

    /// Table headings: item, quantity, price, amount.
    required List<String> columns,
    required List<PdfLine> lines,

    /// Subtotal, discount, tax, shipping…
    required List<PdfField> totals,

    /// The emphasized amount: total (or balance due).
    required PdfField grandTotal,

    /// "Page {page} of {pages}" split around the two numbers.
    required List<String> pageLabelParts,
    PdfParty? buyer,
    @Default('') String buyerHeading,

    /// Paid / balance rows after the total.
    @Default([]) List<PdfField> afterTotal,

    /// Notes, terms, payment instructions: heading and text.
    @Default([]) List<PdfField> notes,
    String? signatureDataUri,
    @Default('') String signatureLabel,

    /// Status label (e.g. Paid, Unpaid). With [stampPlacement] → circular
    /// seal; without placement → small title badge (receipts).
    String? stamp,

    /// When set with [stamp] and [StampPlacement.showsSeal], draws the
    /// circular seal on page 1. [StampPlacement.none] hides every seal.
    StampPlacement? stampPlacement,

    /// With [StampPlacement.custom]: the seal's centre as a fraction of the
    /// paper's width and height (0–1), on page 1.
    @Default(0.5) double stampX,
    @Default(0.3) double stampY,

    /// Diameter of the circular seal.
    @Default(42) double stampSizeMm,

    /// Seal ink as CSS hex; null uses the brand accent.
    String? stampColor,
  }) = _PdfDocument;

  /// Small title badge; null when invoice stamp placement is set (incl. none).
  String? get badgeStamp => stampPlacement != null ? null : stamp;
}
