import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_opacity.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/display/amount_text.dart';
import '../../domain/models/invoice_totals.dart';

/// Under the total once money came in: "Paid in full" when nothing is
/// left, otherwise a bar with "X of Y paid" and the balance due.
class InvoicePaidProgress extends StatelessWidget {
  const InvoicePaidProgress({required this.totals, super.key});

  final InvoiceTotals totals;

  @override
  Widget build(BuildContext context) {
    if (totals.balance <= 0) return _PaidInFull(totals: totals);
    final l10n = context.l10n;
    final colors = context.appColors;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final code = totals.currencyCode;
    final share = totals.total > 0
        ? (totals.paid / totals.total).clamp(0.0, 1.0)
        : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: AppRadius.chip,
          child: LinearProgressIndicator(
            value: share,
            semanticsLabel: l10n.totalPaid,
            minHeight: AppSizes.progressBar,
            backgroundColor: colors.border,
            color: colors.success,
          ),
        ),
        Text(
          l10n.paidOfTotal(
            format.currency(totals.paid, code),
            format.currency(totals.total, code),
          ),
          style: context.textStyles.bodySmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Text(
                l10n.totalBalance,
                style: context.textStyles.titleMedium,
              ),
            ),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmountText(
                  minor: totals.balance,
                  currencyCode: code,
                  size: AmountTextSize.lg,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PaidInFull extends StatelessWidget {
  const _PaidInFull({required this.totals});

  final InvoiceTotals totals;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = context.textStyles.titleSmall?.copyWith(
      color: colors.success,
      fontWeight: FontWeight.w700,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.success.withValues(alpha: AppOpacity.tint),
        borderRadius: AppRadius.input,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(
              AppIcons.success,
              size: AppSizes.iconRow,
              color: colors.success,
            ),
            Expanded(child: Text(context.l10n.paidInFull, style: style)),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmountText(
                  minor: totals.paid,
                  currencyCode: totals.currencyCode,
                  color: colors.success,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
