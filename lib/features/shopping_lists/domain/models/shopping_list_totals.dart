import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_list_totals.freezed.dart';

/// Estimated money for a list, in minor units of its currency.
/// [hasMissingPrices] is true when some item has no estimated price, so the
/// totals are lower than the real bill will be.
@freezed
abstract class ShoppingListTotals with _$ShoppingListTotals {
  const factory ShoppingListTotals({
    @Default(0) int estimatedMinor,
    @Default(0) int boughtMinor,
    @Default(false) bool hasMissingPrices,
  }) = _ShoppingListTotals;

  const ShoppingListTotals._();

  /// Estimated cost of the items not yet bought.
  int get remainingMinor => estimatedMinor - boughtMinor;
}
