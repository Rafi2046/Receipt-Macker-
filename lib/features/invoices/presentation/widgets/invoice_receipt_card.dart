import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../../../core/widgets/layout/app_divider.dart';
import '../../../../core/widgets/layout/ticket_divider.dart';
import '../view_models/invoice_detail_state.dart';
import 'line_item_row.dart';
import 'totals_summary.dart';

/// The invoice's lines and totals as one receipt: items on top, a ticket
/// tear line, then the totals and what has been paid.
class InvoiceReceiptCard extends StatelessWidget {
  const InvoiceReceiptCard({required this.state, super.key});

  final InvoiceDetailState state;

  @override
  Widget build(BuildContext context) {
    final invoice = state.invoice;
    return AppCard(
      outlined: false,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Column(
              children: [
                for (final (i, line) in invoice.lines.indexed) ...[
                  if (i > 0) const AppDivider(spacing: AppSpacing.xxs),
                  LineItemRow(
                    line: line,
                    totals: state.totals.lines[i],
                    currencyCode: invoice.currencyCode,
                  ),
                ],
              ],
            ),
          ),
          const TicketDivider(),
          TotalsSummary(
            totals: state.totals,
            taxRateBasisPoints: invoice.taxRateBasisPoints,
            taxInclusive: invoice.taxInclusive,
          ),
        ],
      ),
    );
  }
}
