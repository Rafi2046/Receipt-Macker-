import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/logic/shopping_list_calculator.dart';
import '../../domain/models/shopping_list.dart';
import '../../domain/models/shopping_list_detail.dart';
import '../../domain/models/shopping_list_item.dart';
import '../../domain/models/shopping_list_totals.dart';

part 'shopping_list_view_state.freezed.dart';

/// One list split into what is still to buy and what is already bought.
@freezed
abstract class ShoppingListViewState with _$ShoppingListViewState {
  const factory ShoppingListViewState({required ShoppingListDetail detail}) =
      _ShoppingListViewState;

  const ShoppingListViewState._();

  ShoppingList get list => detail.list;

  List<ShoppingListItem> get toBuy =>
      detail.items.where((i) => !i.isChecked).toList();

  List<ShoppingListItem> get bought =>
      detail.items.where((i) => i.isChecked).toList();

  bool get isEmpty => detail.items.isEmpty;

  ShoppingListTotals get totals => ShoppingListCalculator.totals(detail.items);

  /// Totals only mean something once at least one item has a price.
  bool get showsTotals => detail.items.any((i) => i.estPriceMinor != null);
}
