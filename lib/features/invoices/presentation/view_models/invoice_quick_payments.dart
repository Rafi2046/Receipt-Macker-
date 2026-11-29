import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../payments/payments.dart';
import '../../domain/logic/invoice_calculator.dart';
import '../../domain/repositories/invoice_repository.dart';

/// The preview's one-tap payment shortcuts: "Mark as paid" records a cash
/// payment for the whole balance, "Mark as unpaid" removes every payment.
class InvoiceQuickPayments {
  const InvoiceQuickPayments(this._invoices, this._payments, this._now);

  final InvoiceRepository _invoices;
  final PaymentRepository _payments;
  final DateTime Function() _now;

  /// Records a cash payment for the whole balance. Does nothing when
  /// nothing is owed.
  Future<Result<void>> payInFull(String invoiceId) async {
    final invoice = (await _invoices.find(invoiceId)).valueOrNull;
    if (invoice == null) return const Err(NotFoundFailure());
    final due = InvoiceCalculator.calculate(
      invoice,
      paidMinor: invoice.paidMinor,
    ).balance;
    if (due <= 0) return const Ok(null);
    final now = _now();
    final paid = await _payments.save(
      Payment(
        id: IdGenerator.next(),
        invoiceId: invoice.id,
        amountMinor: due,
        paidOn: CalendarDate.fromLocal(now),
        method: PaymentMethod.cash,
        createdAt: now,
        updatedAt: now,
      ),
    );
    if (paid case Err(:final failure)) return Err(failure);
    return const Ok(null);
  }

  /// The payments recorded on the invoice.
  Future<List<Payment>> of(String invoiceId) =>
      _payments.watchForInvoice(invoiceId).first;

  /// Removes every recorded payment, so the invoice is unpaid again.
  Future<Result<void>> removeAll(String invoiceId) async {
    for (final payment in await of(invoiceId)) {
      final removed = await _payments.delete(payment.id);
      if (removed case Err(:final failure)) return Err(failure);
    }
    return const Ok(null);
  }
}
