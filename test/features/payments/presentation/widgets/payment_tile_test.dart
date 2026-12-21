import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/utils/calendar_date.dart';
import 'package:receipt_maker/features/payments/domain/models/payment.dart';
import 'package:receipt_maker/features/payments/domain/models/payment_method.dart';
import 'package:receipt_maker/features/payments/presentation/widgets/payment_tile.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  final payment = Payment(
    id: 'p1',
    invoiceId: 'i1',
    amountMinor: 650000,
    paidOn: CalendarDate(2026, 11, 27),
    method: PaymentMethod.cash,
    createdAt: DateTime.utc(2026, 11, 27),
    updatedAt: DateTime.utc(2026, 11, 27),
  );

  testWidgets('Receipt opens the receipt; Edit and Delete sit in the menu', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpApp(
      PaymentTile(
        payment: payment,
        currencyCode: 'BDT',
        onEdit: () => calls.add('edit'),
        onDelete: () => calls.add('delete'),
        onReceipt: () => calls.add('receipt'),
      ),
    );

    expect(find.text('৳6,500'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);

    await tester.tap(find.text('Receipt'));
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(calls, ['receipt', 'edit', 'delete']);
  });

  testWidgets('Receipt keeps a 48dp tap target', (tester) async {
    await tester.pumpApp(
      PaymentTile(
        payment: payment,
        currencyCode: 'BDT',
        onEdit: () {},
        onDelete: () {},
        onReceipt: () {},
      ),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
