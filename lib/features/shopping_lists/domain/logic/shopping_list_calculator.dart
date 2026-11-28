import '../../../../core/utils/money.dart';
import '../models/shopping_list_item.dart';
import '../models/shopping_list_totals.dart';

/// Estimated totals of a shopping list.
///
/// Each line is rounded on its own (unit price × quantity, half-up, see
/// [Money.timesQuantity]); the totals are plain sums of those lines.
/// Items without a price add nothing and set `hasMissingPrices`.
abstract final class ShoppingListCalculator {
  /// Estimated cost of one item, or null when it has no price.
  static int? lineMinor(ShoppingListItem item) {
    final price = item.estPriceMinor;
    if (price == null) return null;
    return Money.divideHalfUp(price, item.quantityMilli, Money.quantityScale);
  }

  static ShoppingListTotals totals(Iterable<ShoppingListItem> items) {
    var estimated = 0;
    var bought = 0;
    var missing = false;
    for (final item in items) {
      final line = lineMinor(item);
      if (line == null) {
        missing = true;
        continue;
      }
      estimated += line;
      if (item.isChecked) bought += line;
    }
    return ShoppingListTotals(
      estimatedMinor: estimated,
      boughtMinor: bought,
      hasMissingPrices: missing,
    );
  }
}
