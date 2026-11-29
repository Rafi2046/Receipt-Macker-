import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/display/amount_text.dart';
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
    final colors = context.appColors;
    final d = detail;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.xxl),
        ),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.lg,
            AppSpacing.pagePadding,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              if (d != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.previewDueOn(
                          format.calendarDate(d.invoice.dueDate),
                        ),
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    _StatusMenu(
                      detail: d,
                      onMarkPaid: onMarkPaid,
                      onMarkUnpaid: onMarkUnpaid,
                      onStage: onStage,
                    ),
                  ],
                ),
                AmountText(
                  minor: d.totals.balance > 0
                      ? d.totals.balance
                      : d.totals.total,
                  currencyCode: d.invoice.currencyCode,
                  size: AmountTextSize.lg,
                ),
                Text(
                  d.invoice.billTo?.name ?? l10n.noClient,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  // Keep a copy on this phone (Downloads or any folder).
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: l10n.previewSavePdf,
                      icon: AppIcons.download,
                      variant: AppButtonVariant.tonal,
                      expand: true,
                      onPressed: ready ? onDownload : null,
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: AppButton(
                      label: l10n.previewSendInvoice,
                      icon: AppIcons.send,
                      expand: true,
                      onPressed: ready ? onSend : null,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _Action(
                    icon: AppIcons.print,
                    label: l10n.previewPrint,
                    onTap: ready ? onPrint : null,
                  ),
                  _Action(
                    icon: AppIcons.shareImage,
                    label: l10n.previewShareImage,
                    onTap: ready ? onShareImage : null,
                  ),
                  _Action(icon: AppIcons.edit, label: l10n.edit, onTap: onEdit),
                  _Action(
                    icon: AppIcons.adjust,
                    label: l10n.previewCustomize,
                    onTap: onCustomize,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onTap != null;
    final tint = enabled ? colors.textPrimary : colors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.md)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              Container(
                width: AppSizes.minTapTarget,
                height: AppSizes.minTapTarget,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surfaceAlt,
                ),
                child: Icon(icon, size: AppSizes.iconRow, color: tint),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelSmall?.copyWith(color: tint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
