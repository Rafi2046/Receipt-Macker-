import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/widgets/pdf/document_preview_summary.dart';
import '../../../invoices/domain/logic/invoice_calculator.dart';
import '../../domain/logic/quote_to_invoice.dart';
import '../../providers.dart';

part 'quote_preview_summary.g.dart';

/// The estimate's number, total, valid-until date and client, for the
/// panel under its PDF; follows edits. Null when the estimate is gone.
@riverpod
Stream<DocumentPreviewSummary?> quotePreviewSummary(Ref ref, String quoteId) =>
    ref
        .watch(quoteRepositoryProvider)
        .watch(quoteId)
        .map(
          (q) => q == null
              ? null
              : (
                  number: q.number,
                  amountMinor: InvoiceCalculator.calculate(
                    QuoteToInvoice.asInvoice(q),
                  ).total,
                  currencyCode: q.currencyCode,
                  date: q.validUntil,
                  party: q.billTo?.name,
                ),
        );
