import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/services/clock.dart';
import '../../../business_profile/business_profile.dart';
import '../../../clients/clients.dart';
import '../../../invoices/providers.dart';
import '../../../items/items.dart';
import '../../../payments/payments.dart';
import '../../data/sample_invoice_seeder.dart';
import '../../data/showcase_seeder.dart';

part 'sample_data_view_model.g.dart';

/// Debug builds only: adds sample invoices. State is true while working.
@riverpod
class SampleDataViewModel extends _$SampleDataViewModel {
  @override
  bool build() => false;

  Future<Result<void>> addSampleInvoices() async {
    state = true;
    final result = await Result.guard(
      () => SampleInvoiceSeeder(
        ref.read(invoiceRepositoryProvider),
        ref.read(clientRepositoryProvider),
      ).seed(ref.read(clockProvider)()),
    );
    if (ref.mounted) state = false;
    return result;
  }

  /// Realistic clients, items, invoices in every status and payments, for
  /// screenshots.
  Future<Result<void>> addShowcaseData() async {
    state = true;
    final result = await Result.guard(
      () => ShowcaseSeeder(
        profiles: ref.read(businessProfileRepositoryProvider),
        clients: ref.read(clientRepositoryProvider),
        items: ref.read(itemRepositoryProvider),
        invoices: ref.read(invoiceRepositoryProvider),
        payments: ref.read(paymentRepositoryProvider),
      ).seed(ref.read(clockProvider)()),
    );
    if (ref.mounted) state = false;
    return result;
  }
}
