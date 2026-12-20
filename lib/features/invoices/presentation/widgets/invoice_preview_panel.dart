import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/pdf/document_preview_panel.dart';
import '../../domain/models/invoice_stage.dart';
import '../../domain/models/invoice_status.dart';
import '../view_models/invoice_detail_state.dart';
import 'invoice_status_chip.dart';

/// What the user can do with a saved invoice, under its PDF preview:
/// the due date and status (tap to change it), the amount owed, the
/// client, Save and Send buttons, and three quick actions.
class InvoicePreviewPanel extends StatelessWidget {
  const InvoicePreviewPanel({
    required this.detail,
    required this.ready,
    required this.onSend,
    required this.onShareImage,
    required this.onDownload,
    required this.onPrint,
    required this.onEdit,
    required this.onCustomize,
    required this.onMarkPaid,
    required this.onMarkUnpaid,
    required this.onStage,
    super.key,
  });

  final InvoiceDetailState? detail;

  /// The PDF is made, so it can be sent, saved or printed.
  final bool ready;
  final VoidCallback onSend;

  /// Sends the pages as pictures instead of a PDF.
  final VoidCallback onShareImage;
  final VoidCallback onDownload;
  final VoidCallback onPrint;
  final VoidCallback onEdit;
  final VoidCallback onCustomize;
  final VoidCallback onMarkPaid;
  final VoidCallback onMarkUnpaid;
  final ValueChanged<InvoiceStage> onStage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = detail;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    return DocumentPreviewPanel(
      headline: d == null
          ? null
          : l10n.previewDueOn(format.calendarDate(d.invoice.dueDate)),
      trailing: d == null
          ? null
          : _StatusMenu(
              detail: d,
              onMarkPaid: onMarkPaid,
              onMarkUnpaid: onMarkUnpaid,
              onStage: onStage,
            ),
      amountMinor: d == null
          ? null
          : (d.totals.balance > 0 ? d.totals.balance : d.totals.total),
      currencyCode: d?.invoice.currencyCode,
      party: d == null ? null : (d.invoice.billTo?.name ?? l10n.noClient),
      sendLabel: l10n.previewSendInvoice,
      ready: ready,
      onSave: onDownload,
      onSend: onSend,
      actions: [
        DocumentPreviewAction(
          icon: AppIcons.print,
          label: l10n.previewPrint,
          onTap: ready ? onPrint : null,
        ),
        DocumentPreviewAction(
          icon: AppIcons.shareImage,
          label: l10n.previewShareImage,
          onTap: ready ? onShareImage : null,
        ),
        DocumentPreviewAction(
          icon: AppIcons.edit,
          label: l10n.edit,
          onTap: onEdit,
        ),
        DocumentPreviewAction(
          icon: AppIcons.adjust,
          label: l10n.previewCustomize,
          onTap: onCustomize,
        ),
      ],
    );
  }
}

/// The status chip; tapping it offers Mark as paid / sent / draft.
class _StatusMenu extends StatelessWidget {
  const _StatusMenu({
    required this.detail,
    required this.onMarkPaid,
    required this.onMarkUnpaid,
    required this.onStage,
  });

  final InvoiceDetailState detail;
  final VoidCallback onMarkPaid;
  final VoidCallback onMarkUnpaid;
  final ValueChanged<InvoiceStage> onStage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = detail.status;
    final draft = detail.invoice.stage == InvoiceStage.draft;
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.previewChangeStatus,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (status != InvoiceStatus.paid && detail.totals.balance > 0)
          PopupMenuItem(value: onMarkPaid, child: Text(l10n.previewMarkPaid)),
        if (detail.invoice.paidMinor > 0)
          PopupMenuItem(
            value: onMarkUnpaid,
            child: Text(l10n.previewMarkUnpaid),
          ),
        if (draft)
          PopupMenuItem(
            value: () => onStage(InvoiceStage.sent),
            child: Text(l10n.invoiceMarkSent),
          )
        else if (detail.invoice.paidMinor == 0)
          PopupMenuItem(
            value: () => onStage(InvoiceStage.draft),
            child: Text(l10n.invoiceMarkDraft),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xxs,
        children: [
          InvoiceStatusChip(status: status),
          Icon(
            AppIcons.dropdown,
            size: AppSizes.iconSm,
            color: context.appColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
