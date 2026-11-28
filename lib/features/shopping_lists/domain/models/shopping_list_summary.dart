import 'package:freezed_annotation/freezed_annotation.dart';

import 'shopping_list_totals.dart';

part 'shopping_list_summary.freezed.dart';

/// One row of the lists overview: name, progress and estimated totals.
@freezed
abstract class ShoppingListSummary with _$ShoppingListSummary {
  const factory ShoppingListSummary({
    required String id,
    required String name,
    required String currencyCode,
    required int itemCount,
    required int checkedCount,
    required ShoppingListTotals totals,
    required DateTime updatedAt,
  }) = _ShoppingListSummary;
}
