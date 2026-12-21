import '../../core/services/pdf/models/pdf_stamp_color.dart';
import 'domain/models/invoice_status.dart';

/// The seal's ink as CSS hex for [status], in the PDF and its live
/// preview. Null means the invoice color.
///
/// Auto: Paid is green, Partially paid orange, Unpaid and Overdue red,
/// Draft grey.
String? invoiceStampInk(PdfStampColor choice, InvoiceStatus status) =>
    switch (choice) {
      PdfStampColor.invoice => null,
      PdfStampColor.auto => switch (status) {
        InvoiceStatus.paid => PdfStampColor.paidInk,
        InvoiceStatus.partiallyPaid => PdfStampColor.partialInk,
        InvoiceStatus.sent || InvoiceStatus.overdue => PdfStampColor.dueInk,
        InvoiceStatus.draft => PdfStampColor.draftInk,
      },
      _ => choice.hex,
    };
