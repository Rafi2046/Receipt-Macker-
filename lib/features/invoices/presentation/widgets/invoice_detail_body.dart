import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/layout/section_header.dart';
import '../../../payments/presentation/widgets/invoice_payments_section.dart';
import '../view_models/invoice_detail_state.dart';
import 'bill_to_card.dart';
import 'invoice_detail_header.dart';
import 'invoice_receipt_card.dart';

/// Read-only invoice: header, bill to, lines, totals and notes.
class InvoiceDetailBody extends StatelessWidget {
  const InvoiceDetailBody({
    required this.state,
    required this.onPreview,
    super.key,
  });

  final InvoiceDetailState state;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invoice = state.invoice;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final notes = [
      (l10n.fieldNotes, invoice.notes),
      (l10n.fieldTerms, invoice.terms),
      (l10n.fieldPaymentInstructions, invoice.paymentInstructions),
    ].where((n) => n.$2.trim().isNotEmpty).toList();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        InvoiceDetailHeader(state: state),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.previewAndShare,
          icon: AppIcons.pdf,
          variant: AppButtonVariant.tonal,
          expand: true,
          onPressed: onPreview,
        ),
        _Header(title: l10n.sectionBillTo),
        BillToCard(billTo: invoice.billTo),
        _Header(
          title: l10n.itemsTitle,
          trailing: l10n.editorItemsCount(
            invoice.lines.length,
            format.integer(invoice.lines.length),
          ),
        ),
        InvoiceReceiptCard(state: state),
        InvoicePaymentsSection(state: state),
        for (final (label, text) in notes) ...[
          _Header(title: label),
          Text(text, style: context.textStyles.bodyMedium),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, this.trailing});

  final String title;

  /// Small muted note at the end, such as the item count.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final note = trailing;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.sectionGap,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(child: SectionHeader(title: title)),
          if (note != null)
            Text(
              note,
              style: context.textStyles.labelMedium?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
