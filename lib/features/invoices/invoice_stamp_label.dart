import '../../l10n/gen/app_localizations.dart';
import 'domain/models/invoice_status.dart';

/// The word on an invoice's status seal, in the PDF and its live preview.
/// `sent` reads Unpaid so it matches the list filter.
String invoiceStampLabel(AppLocalizations l10n, InvoiceStatus status) =>
    switch (status) {
      InvoiceStatus.draft => l10n.statusDraft,
      InvoiceStatus.sent => l10n.filterUnpaid,
      InvoiceStatus.partiallyPaid => l10n.statusPartiallyPaid,
      InvoiceStatus.paid => l10n.statusPaid,
      InvoiceStatus.overdue => l10n.statusOverdue,
    };
