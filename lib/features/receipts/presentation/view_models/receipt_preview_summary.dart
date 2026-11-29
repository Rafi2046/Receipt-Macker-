import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/pdf/document_preview_summary.dart';
import '../../../invoices/providers.dart';
import '../../../payments/payments.dart';

part 'receipt_preview_summary.g.dart';

/// The receipt's number, amount received, date paid and client, for the
/// panel under its PDF. Null when the payment is gone.
@riverpod
Future<DocumentPreviewSummary?> receiptPreviewSummary(
  Ref ref,
  String paymentId,
) async {
  final payment = (await ref.read(paymentRepositoryProvider).find(paymentId))
      .valueOrNull;
  if (payment == null) return null;
  final invoice =
      (await ref.read(invoiceRepositoryProvider).find(payment.invoiceId))
          .valueOrNull;
  return (
    number: payment.receiptNumber,
    amountMinor: payment.amountMinor,
    currencyCode: invoice?.currencyCode ?? AppConstants.defaultCurrencyCode,
    date: payment.paidOn,
    party: invoice?.billTo?.name,
  );
}
