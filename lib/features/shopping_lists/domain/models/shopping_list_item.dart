import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/money.dart';

part 'shopping_list_item.freezed.dart';

/// One thing to buy. [quantityMilli] is in thousandths (1500 = 1.5) and
/// [estPriceMinor] is an optional estimated unit price in minor units.
@freezed
abstract class ShoppingListItem with _$ShoppingListItem {
  const factory ShoppingListItem({
    required String id,
    required String listId,
    required String name,
    required int position,
    @Default(Money.quantityScale) int quantityMilli,
    @Default('') String unit,
    int? estPriceMinor,
    @Default(false) bool isChecked,
  }) = _ShoppingListItem;
}
