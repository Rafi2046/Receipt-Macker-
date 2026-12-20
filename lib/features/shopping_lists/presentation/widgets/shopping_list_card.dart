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
import '../../../../core/widgets/display/icon_badge.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../domain/models/shopping_list_summary.dart';

/// One list on the overview: name, "3 of 8 bought", a progress bar and
/// the estimated total when any item has a price.
class ShoppingListCard extends StatelessWidget {
  const ShoppingListCard({
    required this.summary,
    required this.onTap,
    super.key,
  });

  final ShoppingListSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final total = summary.itemCount;
    final done = total > 0 && summary.checkedCount == total;
    final tone = done ? colors.success : colors.primary;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              IconBadge(
                icon: done ? AppIcons.check : AppIcons.shoppingList,
                color: tone,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      total == 0
                          ? context.l10n.shoppingListCardEmpty
                          : context.l10n.shoppingListProgress(
                              format.integer(summary.checkedCount),
                              format.integer(total),
                            ),
                      style: context.textStyles.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (summary.totals.estimatedMinor > 0)
                AmountText(
                  minor: summary.totals.estimatedMinor,
                  currencyCode: summary.currencyCode,
                  alignment: AlignmentDirectional.centerEnd,
                ),
            ],
          ),
          if (total > 0)
            ClipRRect(
              borderRadius: AppRadius.chip,
              child: LinearProgressIndicator(
                value: summary.checkedCount / total,
                minHeight: AppSizes.progressBar,
                backgroundColor: tone.withValues(alpha: AppOpacity.tint),
                color: tone,
              ),
            ),
        ],
      ),
    );
  }
}
