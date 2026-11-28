import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/money.dart';
import '../../domain/logic/shopping_list_calculator.dart';
import '../../domain/models/shopping_list_item.dart';

/// A checkbox and the item: "Rice" over "5 kg · ৳400". Bought items are
/// struck through and dimmed; the checkbox also says it to screen readers.
class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    required this.item,
    required this.currencyCode,
    required this.onToggle,
    required this.onTap,
    super.key,
  });

  final ShoppingListItem item;
  final String currencyCode;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  /// "5 kg · ৳450", or null for a plain item (one, no unit, no price).
  String? _details(AppFormatters format) {
    final plain =
        item.quantityMilli == Money.quantityScale &&
        item.unit.isEmpty &&
        item.estPriceMinor == null;
    if (plain) return null;
    final qty = format.quantity(item.quantityMilli);
    final unit = item.unit.isEmpty ? qty : '$qty ${item.unit}';
    final line = ShoppingListCalculator.lineMinor(item);
    return line == null
        ? unit
        : '$unit · ${format.currency(line, currencyCode)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final checked = item.isChecked;
    final details = _details(format);
    final muted = checked ? colors.textSecondary : colors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            end: AppSpacing.lg,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: (_) => onToggle(),
                semanticLabel: item.name,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: context.textStyles.bodyLarge?.copyWith(
                        color: muted,
                        decoration: checked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (details != null)
                      Text(
                        details,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
