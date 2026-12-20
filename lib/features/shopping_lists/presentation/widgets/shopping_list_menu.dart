import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import 'shopping_list_action.dart';

/// The list screen's "⋮" menu. Actions that would do nothing are hidden.
class ShoppingListMenu extends StatelessWidget {
  const ShoppingListMenu({
    required this.hasBought,
    required this.onSelected,
    super.key,
  });

  final bool hasBought;
  final ValueChanged<ShoppingListAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PopupMenuItem<ShoppingListAction> item(
      ShoppingListAction action,
      String label, {
      Color? color,
    }) => PopupMenuItem(
      value: action,
      child: Text(label, style: TextStyle(color: color)),
    );
    return PopupMenuButton<ShoppingListAction>(
      icon: const Icon(AppIcons.moreVert),
      tooltip: l10n.shoppingListMenu,
      color: context.appColors.surface,
      surfaceTintColor: context.appColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: context.appColors.border),
      ),
      onSelected: onSelected,
      itemBuilder: (_) => [
        item(ShoppingListAction.rename, l10n.shoppingListRename),
        if (hasBought) ...[
          item(ShoppingListAction.uncheckAll, l10n.shoppingListUncheckAll),
          item(ShoppingListAction.clearBought, l10n.shoppingListClearBought),
        ],
        item(
          ShoppingListAction.delete,
          l10n.shoppingListDelete,
          color: context.appColors.danger,
        ),
      ],
    );
  }
}
