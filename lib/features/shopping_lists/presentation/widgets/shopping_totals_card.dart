import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/display/amount_text.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../domain/models/shopping_list_totals.dart';

/// Estimated total, bought so far and still to buy.
class ShoppingTotalsCard extends StatelessWidget {
  const ShoppingTotalsCard({
    required this.totals,
    required this.currencyCode,
    super.key,
  });

  final ShoppingListTotals totals;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.shoppingListEstimated,
            style: context.textStyles.labelMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          AmountText(
            minor: totals.estimatedMinor,
            currencyCode: currencyCode,
            size: AmountTextSize.lg,
          ),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: _Figure(
                  label: l10n.shoppingListBought,
                  minor: totals.boughtMinor,
                  currencyCode: currencyCode,
                  color: colors.success,
                ),
              ),
              Expanded(
                child: _Figure(
                  label: l10n.shoppingListRemaining,
                  minor: totals.remainingMinor,
                  currencyCode: currencyCode,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
          if (totals.hasMissingPrices)
            Row(
              spacing: AppSpacing.xs,
              children: [
                Icon(
                  AppIcons.info,
                  size: AppSizes.iconSm,
                  color: colors.textSecondary,
                ),
                Expanded(
                  child: Text(
                    l10n.shoppingListMissingPrices,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.minor,
    required this.currencyCode,
    required this.color,
  });

  final String label;
  final int minor;
  final String currencyCode;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        AmountText(minor: minor, currencyCode: currencyCode, color: color),
      ],
    );
  }
}
