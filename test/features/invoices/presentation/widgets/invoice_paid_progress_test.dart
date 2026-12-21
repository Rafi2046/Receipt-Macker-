import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receipt_maker/features/invoices/domain/models/invoice_totals.dart';
import 'package:receipt_maker/features/invoices/presentation/widgets/invoice_paid_progress.dart';

import '../../../../helpers/pump_app.dart';

InvoiceTotals _totals({required int paid}) => InvoiceTotals(
  currencyCode: 'BDT',
  lines: const [],
  subtotal: 1300000,
  discount: 0,
  tax: 0,
  shipping: 0,
  total: 1300000,
  paid: paid,
  balance: 1300000 - paid,
);

void main() {
  testWidgets('fully paid shows "Paid in full" and no balance', (tester) async {
    await tester.pumpApp(InvoicePaidProgress(totals: _totals(paid: 1300000)));

    expect(find.text('Paid in full'), findsOneWidget);
    expect(find.text('Balance due'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('partly paid shows the bar, "X of Y paid" and the balance', (
    tester,
  ) async {
    await tester.pumpApp(InvoicePaidProgress(totals: _totals(paid: 650000)));

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
    expect(find.text('৳6,500 of ৳13,000 paid'), findsOneWidget);
    expect(find.text('Balance due'), findsOneWidget);
    expect(find.text('৳6,500'), findsOneWidget);
    expect(find.text('Paid in full'), findsNothing);
  });

  testWidgets('Bangla uses Bangla digits', (tester) async {
    await tester.pumpApp(
      InvoicePaidProgress(totals: _totals(paid: 650000)),
      language: 'bn',
    );

    expect(find.text('৳১৩,০০০ এর মধ্যে ৳৬,৫০০ পরিশোধিত'), findsOneWidget);
  });
}
