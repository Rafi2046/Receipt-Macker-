import '../../../../core/services/pdf/models/pdf_document.dart';
import '../../../../core/services/pdf/models/pdf_field.dart';
import '../../../../core/services/pdf/models/pdf_line.dart';
import '../../../../core/services/pdf/models/pdf_party.dart';
import '../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../core/services/pdf/stamp_placement.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../business_profile/business_profile.dart';
import '../../domain/models/discount.dart';
import '../../domain/models/discount_type.dart';
import '../../domain/models/invoice.dart';
import '../../domain/models/invoice_status.dart';
import '../../domain/models/invoice_totals.dart';
import '../../invoice_stamp_ink.dart';
import '../../invoice_stamp_label.dart';

/// Builds the printable document of an invoice: every label in the PDF's
/// language and every number, date and amount formatted for it.
class InvoicePdfMapper {
  InvoicePdfMapper(this.l10n, this.format);

  final AppLocalizations l10n;
  final AppFormatters format;

  /// Placeholders swapped for page counters by the template CSS.
  static const String _page = '\u0001';
  static const String _pages = '\u0002';

  /// Filter-aligned stamp text for the PDF badge and watermark.
  static String stampLabel(AppLocalizations l10n, InvoiceStatus status) =>
      invoiceStampLabel(l10n, status);

  PdfDocument map({
    required Invoice invoice,
    required InvoiceTotals totals,
    required BusinessProfile seller,
    String? logoDataUri,
    String? signatureDataUri,
    String? documentTitle,
    InvoiceStatus? status,
    StampPlacement? stampPlacement,
    PdfStyle style = const PdfStyle(),
  }) {
    final currency = invoice.currencyCode;
    String money(int minor) => format.currency(minor, currency);
    final bill = style.shows(PdfPart.billTo) ? invoice.billTo : null;
    bool on(PdfPart part) => style.shows(part);
    return PdfDocument(
      languageCode: format.languageCode,
      title: documentTitle ?? l10n.pdfInvoiceTitle,
      number: format.localizeDigits(invoice.number),
      seller: PdfParty(
        name: seller.name,
        logoDataUri: on(PdfPart.logo) ? logoDataUri : null,
        lines: [
          if (on(PdfPart.businessAddress)) seller.address,
          if (on(PdfPart.businessContact))
            _digits([seller.phone, seller.email].join('   ')),
          if (on(PdfPart.businessWebsite)) seller.website,
          if (on(PdfPart.businessTaxId) && seller.taxId.trim().isNotEmpty)
            l10n.pdfTaxId(format.localizeDigits(seller.taxId)),
        ],
      ),
      meta: [
        if (on(PdfPart.issueDate))
          PdfField(
            label: l10n.fieldIssueDate,
            value: format.calendarDate(invoice.issueDate),
          ),
        if (on(PdfPart.dueDate))
          PdfField(
            label: l10n.fieldDueDate,
            value: format.calendarDate(invoice.dueDate),
          ),
      ],
      buyer: bill == null
          ? null
          : PdfParty(
              name: bill.name,
              lines: [
                if (on(PdfPart.clientAddress)) bill.address,
                if (on(PdfPart.clientContact))
                  _digits([bill.phone, bill.email].join('   ')),
              ],
            ),
      // Hidden in Customize: no heading, so the block is left out.
      buyerHeading: on(PdfPart.billTo) ? l10n.sectionBillTo : '',
      columns: [
        l10n.pdfColItem,
        l10n.pdfColQty,
        l10n.pdfColPrice,
        l10n.pdfColAmount,
      ],
      lines: [
        for (final (i, line) in invoice.lines.indexed)
          PdfLine(
            name: line.name,
            description: on(PdfPart.itemDescription) ? line.description : '',
            quantity: [
              format.quantity(line.quantityMilli),
              if (on(PdfPart.itemUnit) && line.unit.isNotEmpty) line.unit,
            ].join(' '),
            unitPrice: money(line.unitPriceMinor),
            amount: money(totals.lines[i].net),
            discountNote: _discountNote(line.discount, currency),
          ),
      ],
      totals: _totals(invoice, totals, money),
      grandTotal: PdfField(label: l10n.totalTotal, value: money(totals.total)),
      afterTotal: totals.paid == 0
          ? const []
          : [
              PdfField(label: l10n.totalPaid, value: money(-totals.paid)),
              PdfField(label: l10n.totalBalance, value: money(totals.balance)),
            ],
      notes: [
        for (final (label, text) in [
          if (on(PdfPart.notes)) (l10n.fieldNotes, invoice.notes),
          if (on(PdfPart.terms)) (l10n.fieldTerms, invoice.terms),
          if (on(PdfPart.paymentInstructions))
            (l10n.fieldPaymentInstructions, invoice.paymentInstructions),
        ])
          if (text.trim().isNotEmpty)
            PdfField(label: label, value: _digits(text)),
      ],
      signatureDataUri: on(PdfPart.signature) ? signatureDataUri : null,
      signatureLabel: l10n.pdfSignature,
      pageLabelParts: l10n
          .pdfPageOf(_page, _pages)
          .split(RegExp('[$_page$_pages]')),
      stamp: status == null ? null : stampLabel(l10n, status),
      stampPlacement: status == null
          ? null
          : (on(PdfPart.stamp)
                ? _placement(stampPlacement, style)
                : StampPlacement.none),
      stampX: style.stampX,
      stampY: style.stampY,
      stampSizeMm: style.stampSize.mm,
      stampColor: status == null
          ? null
          : invoiceStampInk(style.stampColor, status),
    );
  }

  /// A seal the user never moved sits beside the totals, so it cannot
  /// cover the items; once dragged in Customize it stays where they put it.
  static StampPlacement? _placement(
    StampPlacement? placement,
    PdfStyle style,
  ) => placement == StampPlacement.custom && style.stampAtDefault
      ? StampPlacement.auto
      : placement;

  List<PdfField> _totals(
    Invoice invoice,
    InvoiceTotals t,
    String Function(int) money,
  ) {
    final rate = invoice.taxRateBasisPoints;
    final rateText = rate == null ? '' : format.percent(rate);
    return [
      PdfField(label: l10n.totalSubtotal, value: money(t.subtotal)),
      if (t.discount != 0)
        PdfField(label: l10n.totalDiscount, value: money(-t.discount)),
      if (t.tax != 0)
        PdfField(
          label: invoice.taxInclusive
              ? l10n.totalTaxIncluded(rateText)
              : l10n.totalTax(rateText),
          value: money(t.tax),
        ),
      if (t.shipping != 0)
        PdfField(label: l10n.totalShipping, value: money(t.shipping)),
    ];
  }

  String? _discountNote(Discount? d, String currency) => switch (d) {
    null || Discount(value: 0) => null,
    Discount(type: DiscountType.percent, :final value) => l10n.pdfLineDiscount(
      format.percent(value),
    ),
    Discount(type: DiscountType.flat, :final value) => l10n.pdfLineDiscount(
      format.currency(value, currency),
    ),
  };

  /// Phone numbers and other typed digits follow the PDF's language.
  String _digits(String text) => format.localizeDigits(text.trim());
}
