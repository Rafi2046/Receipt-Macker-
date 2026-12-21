import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_opacity.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/models/invoice_status.dart';
import '../view_models/invoice_detail_state.dart';
import 'invoice_status_chip.dart';

/// Number, status, total and dates at the top of the invoice detail, on
/// a navy ink panel.
class InvoiceDetailHeader extends StatelessWidget {
  const InvoiceDetailHeader({required this.state, super.key});

  final InvoiceDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final invoice = state.invoice;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.ink,
        borderRadius: AppRadius.card,
        boxShadow: [
          BoxShadow(
            color: colors.shadowOf(AppOpacity.shadow),
            blurRadius: AppSpacing.xl,
            offset: const Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    format.localizeDigits(invoice.number),
                    style: context.textStyles.labelLarge?.copyWith(
                      color: colors.onInkMuted,
                    ),
                  ),
                ),
                // On a white pill, so every status color keeps the contrast
                // it was tuned for on cards.
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.chip,
                  ),
                  child: InvoiceStatusChip(status: state.status),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                format.currency(state.totals.total, invoice.currencyCode),
                maxLines: 1,
                style: context.textStyles.displaySmall?.copyWith(
                  color: colors.onInk,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            Divider(
              height: AppSpacing.xxl,
              color: colors.onInk.withValues(alpha: AppOpacity.tint),
            ),
            Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: _Date(
                    label: l10n.fieldIssueDate,
                    value: format.calendarDate(invoice.issueDate),
                  ),
                ),
                Expanded(
                  child: _Date(
                    label: l10n.fieldDueDate,
                    value: format.calendarDate(invoice.dueDate),
                    alert: state.status == InvoiceStatus.overdue,
                    end: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Date extends StatelessWidget {
  const _Date({
    required this.label,
    required this.value,
    this.alert = false,
    this.end = false,
  });

  final String label;
  final String value;

  /// Overdue: the due date turns the danger color (the chip says why).
  final bool alert;

  /// Lines up with the card's end edge (under the status chip).
  final bool end;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle = context.textStyles.labelSmall?.copyWith(
      color: alert ? colors.onInkDanger : colors.onInkMuted,
    );
    return Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      spacing: AppSpacing.xxs,
      children: [
        Text(label, style: labelStyle),
        Text(
          value,
          textAlign: end ? TextAlign.end : TextAlign.start,
          style: context.textStyles.bodyMedium?.copyWith(
            color: alert ? colors.onInkDanger : colors.onInk,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
