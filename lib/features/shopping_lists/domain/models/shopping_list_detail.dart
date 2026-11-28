import 'package:freezed_annotation/freezed_annotation.dart';

import 'shopping_list.dart';
import 'shopping_list_item.dart';

part 'shopping_list_detail.freezed.dart';

/// A list with its items, ordered by position.
@freezed
abstract class ShoppingListDetail with _$ShoppingListDetail {
  const factory ShoppingListDetail({
    required ShoppingList list,
    required List<ShoppingListItem> items,
  }) = _ShoppingListDetail;
}
