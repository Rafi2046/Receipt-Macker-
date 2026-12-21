import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/display/amount_text.dart';
import '../../domain/models/invoice_totals.dart';
import 'invoice_paid_progress.dart';

/// Subtotal, discount, tax, shipping and the total on a navy ink band.
/// Rows that are zero are left out, except subtotal and total. Once a
/// payment exists, [InvoicePaidProgress] follows. No card of its own: it
/// sits inside the invoice's receipt card.
class TotalsSummary extends StatelessWidget {
  const TotalsSummary({
    required this.totals,
    this.taxRateBasisPoints,
    this.taxInclusive = false,
    super.key,
  });

  final InvoiceTotals totals;
  final int? taxRateBasisPoints;
  final bool taxInclusive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rate = taxRateBasisPoints;
    final rateText = rate == null
        ? ''
        : AppFormatters(Localizations.localeOf(context).languageCode)
              .percent(rate);
    final t = totals;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          _Row(
            label: l10n.totalSubtotal,
            minor: t.subtotal,
            currency: t.currencyCode,
          ),
          if (t.discount != 0)
            _Row(
              label: l10n.totalDiscount,
              minor: -t.discount,
              currency: t.currencyCode,
            ),
          if (t.tax != 0)
            _Row(
              label: taxInclusive
                  ? l10n.totalTaxIncluded(rateText)
                  : l10n.totalTax(rateText),
              minor: t.tax,
              currency: t.currencyCode,
            ),
          if (t.shipping != 0)
            _Row(
              label: l10n.totalShipping,
              minor: t.shipping,
              currency: t.currencyCode,
            ),
          const SizedBox(height: AppSpacing.xxs),
          _TotalBand(
            label: l10n.totalTotal,
            minor: t.total,
            currency: t.currencyCode,
          ),
          if (t.paid != 0) InvoicePaidProgress(totals: t),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.minor,
    required this.currency,
  });

  final String label;
  final int minor;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final style = context.textStyles.bodyMedium?.copyWith(
      color: context.appColors.textSecondary,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: AppSpacing.md,
      children: [
        Expanded(child: Text(label, style: style)),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AmountText(
              minor: minor,
              currencyCode: currency,
              alignment: AlignmentDirectional.centerEnd,
            ),
          ),
        ),
      ],
    );
  }
}

/// The grand total on a navy ink band, so it reads first without adding
/// more coral to the screen.
class _TotalBand extends StatelessWidget {
  const _TotalBand({
    required this.label,
    required this.minor,
    required this.currency,
  });

  final String label;
  final int minor;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.ink,
        borderRadius: AppRadius.input,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: Text(
                label,
                style: context.textStyles.titleSmall?.copyWith(
                  color: colors.onInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmountText(
                  minor: minor,
                  currencyCode: currency,
                  size: AmountTextSize.lg,
                  color: colors.onInk,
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
