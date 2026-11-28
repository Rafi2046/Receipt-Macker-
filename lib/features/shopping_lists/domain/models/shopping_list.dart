import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_list.freezed.dart';

/// A named shopping (bazar or restock) list. Its items live in
/// [ShoppingListItem]s; prices on them are in [currencyCode].
@freezed
abstract class ShoppingList with _$ShoppingList {
  const factory ShoppingList({
    required String id,
    required String name,
    required String currencyCode,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ShoppingList;
}
