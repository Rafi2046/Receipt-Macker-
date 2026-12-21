import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/services/pdf/models/pdf_stamp_color.dart';
import 'package:receipt_maker/features/invoices/domain/models/invoice_status.dart';
import 'package:receipt_maker/features/invoices/invoice_stamp_ink.dart';

void main() {
  test('Auto inks the seal by status', () {
    String? auto(InvoiceStatus s) => invoiceStampInk(PdfStampColor.auto, s);
    expect(auto(InvoiceStatus.paid), PdfStampColor.paidInk);
    expect(auto(InvoiceStatus.partiallyPaid), PdfStampColor.partialInk);
    expect(auto(InvoiceStatus.sent), PdfStampColor.dueInk);
    expect(auto(InvoiceStatus.overdue), PdfStampColor.dueInk);
    expect(auto(InvoiceStatus.draft), PdfStampColor.draftInk);
  });

  test('Invoice color leaves the ink to the accent', () {
    for (final s in InvoiceStatus.values) {
      expect(invoiceStampInk(PdfStampColor.invoice, s), isNull);
    }
  });

  test('a fixed ink ignores the status', () {
    expect(
      invoiceStampInk(PdfStampColor.blue, InvoiceStatus.paid),
      PdfStampColor.blue.hex,
    );
    expect(
      invoiceStampInk(PdfStampColor.black, InvoiceStatus.overdue),
      PdfStampColor.black.hex,
    );
  });
}
