import '../../../../core/errors/result.dart';
import '../models/shopping_list.dart';
import '../models/shopping_list_detail.dart';
import '../models/shopping_list_item.dart';
import '../models/shopping_list_summary.dart';

abstract interface class ShoppingListRepository {
  /// All lists, most recently changed first.
  Stream<List<ShoppingListSummary>> watchSummaries();

  /// One list with its items, or null once it is deleted.
  Stream<ShoppingListDetail?> watchDetail(String id);

  Future<Result<int>> countLists();

  /// Item names used before on any list, most often used first.
  Stream<List<String>> watchFrequentNames({int limit = 30});

  Future<Result<ShoppingList>> saveList(ShoppingList list);

  Future<Result<void>> deleteList(String id);

  /// Adds [name] at the end of the list.
  Future<Result<ShoppingListItem>> addItem(String listId, String name);

  Future<Result<void>> updateItem(ShoppingListItem item);

  Future<Result<void>> setChecked(String itemId, {required bool checked});

  Future<Result<void>> deleteItem(String itemId);

  /// Unticks every item, to reuse the list for the next trip.
  Future<Result<void>> uncheckAll(String listId);

  /// Removes the items already bought.
  Future<Result<void>> clearChecked(String listId);
}
