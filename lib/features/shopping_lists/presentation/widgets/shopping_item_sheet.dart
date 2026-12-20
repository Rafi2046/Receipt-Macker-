import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/inputs/amount_field.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../../../core/widgets/inputs/decimal_field.dart';
import '../../../../core/widgets/inputs/unit_field.dart';
import '../../domain/models/shopping_list_item.dart';

/// Edit an item's name, quantity, unit and estimated price. Returns the
/// edited item, or null when cancelled or deleted ([onDelete] runs first).
class ShoppingItemSheet extends StatefulWidget {
  const ShoppingItemSheet({
    required this.item,
    required this.currencyCode,
    required this.onDelete,
    super.key,
  });

  final ShoppingListItem item;
  final String currencyCode;
  final VoidCallback onDelete;

  static Future<ShoppingListItem?> show(
    BuildContext context, {
    required ShoppingListItem item,
    required String currencyCode,
    required VoidCallback onDelete,
  }) => showModalBottomSheet<ShoppingListItem>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ShoppingItemSheet(
      item: item,
      currencyCode: currencyCode,
      onDelete: onDelete,
    ),
  );

  @override
  State<ShoppingItemSheet> createState() => _ShoppingItemSheetState();
}

class _ShoppingItemSheetState extends State<ShoppingItemSheet> {
  late String _name = widget.item.name;
  late int _qtyMilli = widget.item.quantityMilli;
  late String _unit = widget.item.unit;
  late int? _price = widget.item.estPriceMinor;

  void _save() {
    final name = _name.trim();
    if (name.isEmpty) return Navigator.of(context).pop();
    Navigator.of(context).pop(
      widget.item.copyWith(
        name: name,
        quantityMilli: _qtyMilli <= 0 ? Money.quantityScale : _qtyMilli,
        unit: _unit.trim(),
        estPriceMinor: _price,
      ),
    );
  }

  void _delete() {
    widget.onDelete();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.pagePadding,
        right: AppSpacing.pagePadding,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.shoppingListItemTitle,
            style: context.textStyles.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppTextField(
            label: l10n.shoppingListItemName,
            initialValue: _name,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (v) => _name = v,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: DecimalField(
                  label: l10n.shoppingListQuantity,
                  decimalDigits: 3,
                  value: _qtyMilli,
                  onChanged: (v) => _qtyMilli = v ?? Money.quantityScale,
                ),
              ),
              Expanded(
                child: UnitField(
                  value: _unit,
                  onChanged: (v) => setState(() => _unit = v),
                ),
              ),
            ],
          ),
          AmountField(
            label: l10n.shoppingListPrice,
            currencyCode: widget.currencyCode,
            initialMinor: _price,
            onChanged: (v) => _price = v,
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.shoppingListDeleteItem,
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: _delete,
                ),
              ),
              Expanded(
                child: AppButton(
                  label: l10n.save,
                  expand: true,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
