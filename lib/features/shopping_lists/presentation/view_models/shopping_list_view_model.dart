import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/result.dart';
import '../../domain/logic/shopping_quantity.dart';
import '../../domain/models/shopping_list_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../../providers.dart';
import 'shopping_list_view_state.dart';

part 'shopping_list_view_model.g.dart';

/// One shopping list: add, tick, edit and remove items. Null once the
/// list is deleted.
@riverpod
class ShoppingListViewModel extends _$ShoppingListViewModel {
  @override
  Stream<ShoppingListViewState?> build(String listId) => _repo
      .watchDetail(listId)
      .map((d) => d == null ? null : ShoppingListViewState(detail: d));

  ShoppingListRepository get _repo => ref.read(shoppingListRepositoryProvider);

  /// Adds [name] at the end. Blank input is ignored.
  Future<Result<void>> addItem(String name) async {
    if (name.trim().isEmpty) return const Ok(null);
    return _repo.addItem(listId, name);
  }

  Future<Result<void>> toggle(ShoppingListItem item) =>
      _repo.setChecked(item.id, checked: !item.isChecked);

  /// The row's − / + buttons.
  Future<Result<void>> stepQuantity(ShoppingListItem item, {required bool up}) {
    final qty = up
        ? ShoppingQuantity.increase(item.quantityMilli)
        : ShoppingQuantity.decrease(item.quantityMilli);
    if (qty == item.quantityMilli) return Future.value(const Ok(null));
    return _repo.updateItem(item.copyWith(quantityMilli: qty));
  }

  Future<Result<void>> updateItem(ShoppingListItem item) =>
      _repo.updateItem(item);

  Future<Result<void>> deleteItem(String itemId) => _repo.deleteItem(itemId);

  Future<Result<void>> rename(String name) async {
    final list = state.value?.list;
    if (list == null) return const Ok(null);
    return _repo.saveList(list.copyWith(name: name));
  }

  Future<Result<void>> uncheckAll() => _repo.uncheckAll(listId);

  Future<Result<void>> clearBought() => _repo.clearChecked(listId);

  Future<Result<void>> deleteList() => _repo.deleteList(listId);
}
