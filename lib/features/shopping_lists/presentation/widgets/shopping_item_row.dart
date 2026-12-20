import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/logic/shopping_list_calculator.dart';
import '../../domain/logic/shopping_quantity.dart';
import '../../domain/models/shopping_list_item.dart';
import 'shopping_quantity_stepper.dart';

/// A checkbox, the item and its quantity. Items still to buy get a − / +
/// stepper; bought items are struck through and show "5 kg · ৳450".
class ShoppingItemRow extends StatelessWidget {
  const ShoppingItemRow({
    required this.item,
    required this.currencyCode,
    required this.onToggle,
    required this.onTap,
    this.onStep,
    super.key,
  });

  final ShoppingListItem item;
  final String currencyCode;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  /// − / + pressed (`up` true for +). Null hides the stepper.
  final void Function({required bool up})? onStep;

  String _quantity(AppFormatters format) {
    final qty = format.quantity(item.quantityMilli);
    return item.unit.isEmpty ? qty : '$qty ${item.unit}';
  }

  String? _price(AppFormatters format) {
    final line = ShoppingListCalculator.lineMinor(item);
    return line == null ? null : format.currency(line, currencyCode);
  }

  /// Bought rows: "5 kg · ৳450", or null for a plain item.
  String? _boughtDetails(AppFormatters format) {
    final price = _price(format);
    final plain =
        item.quantityMilli == ShoppingQuantity.minimum && item.unit.isEmpty;
    if (plain) return price;
    return price == null ? _quantity(format) : '${_quantity(format)} · $price';
  }

  @override
  Widget build(BuildContext context) {
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final checked = item.isChecked;
    final step = onStep;
    final details = step == null ? _boughtDetails(format) : _price(format);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            end: AppSpacing.xs,
            top: AppSpacing.xxs,
            bottom: AppSpacing.xxs,
          ),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: (_) => onToggle(),
                semanticLabel: item.name,
              ),
              Expanded(
                child: _NameAndDetails(
                  name: item.name,
                  details: details,
                  checked: checked,
                ),
              ),
              if (step != null)
                ShoppingQuantityStepper(
                  itemName: item.name,
                  label: _quantity(format),
                  canDecrease: ShoppingQuantity.canDecrease(item.quantityMilli),
                  onDecrease: () => step(up: false),
                  onIncrease: () => step(up: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameAndDetails extends StatelessWidget {
  const _NameAndDetails({
    required this.name,
    required this.details,
    required this.checked,
  });

  final String name;
  final String? details;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final line = details;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: context.textStyles.bodyLarge?.copyWith(
            color: checked ? colors.textSecondary : colors.textPrimary,
            decoration: checked ? TextDecoration.lineThrough : null,
          ),
        ),
        if (line != null)
          Text(
            line,
            style: context.textStyles.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
      ],
    );
  }
}
