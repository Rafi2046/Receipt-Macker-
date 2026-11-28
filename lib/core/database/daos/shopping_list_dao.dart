import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/shopping_list_items_table.dart';
import '../tables/shopping_lists_table.dart';

part 'shopping_list_dao.g.dart';

/// A list and its items (empty when it has none).
typedef ShoppingListWithItems = ({
  ShoppingListRow list,
  List<ShoppingListItemRow> items,
});

@DriftAccessor(tables: [ShoppingListsTable, ShoppingListItemsTable])
class ShoppingListDao extends DatabaseAccessor<AppDatabase>
    with _$ShoppingListDaoMixin {
  ShoppingListDao(super.attachedDatabase);

  /// Every list with its items, most recently changed list first.
  Stream<List<ShoppingListWithItems>> watchAllWithItems() =>
      _joined().watch().map(_group);

  /// One list with its items, or null once it is deleted.
  Stream<ShoppingListWithItems?> watchOneWithItems(String id) {
    final query = _joined()..where(shoppingListsTable.id.equals(id));
    return query.watch().map((rows) => _group(rows).firstOrNull);
  }

  JoinedSelectStatement<HasResultSet, dynamic> _joined() =>
      select(shoppingListsTable).join([
        leftOuterJoin(
          shoppingListItemsTable,
          shoppingListItemsTable.listId.equalsExp(shoppingListsTable.id),
        ),
      ])..orderBy([
        OrderingTerm.desc(shoppingListsTable.updatedAt),
        OrderingTerm.asc(shoppingListItemsTable.position),
      ]);

  List<ShoppingListWithItems> _group(List<TypedResult> rows) {
    final lists = <String, ShoppingListRow>{};
    final items = <String, List<ShoppingListItemRow>>{};
    for (final row in rows) {
      final list = row.readTable(shoppingListsTable);
      lists.putIfAbsent(list.id, () => list);
      final bucket = items.putIfAbsent(list.id, () => []);
      final item = row.readTableOrNull(shoppingListItemsTable);
      if (item != null) bucket.add(item);
    }
    return [
      for (final list in lists.values) (list: list, items: items[list.id]!),
    ];
  }

  Future<ShoppingListRow?> findList(String id) => (select(
    shoppingListsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<ShoppingListItemRow?> findItem(String id) => (select(
    shoppingListItemsTable,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Item names used across all lists, most often used first (then most
  /// recently added). Spelling of the latest use wins.
  Stream<List<String>> watchFrequentNames({required int limit}) =>
      customSelect(
        'SELECT name FROM shopping_list_items '
        'GROUP BY LOWER(TRIM(name)) '
        'ORDER BY COUNT(*) DESC, MAX(rowid) DESC LIMIT ?',
        variables: [Variable.withInt(limit)],
        readsFrom: {shoppingListItemsTable},
      ).watch().map((rows) => [for (final r in rows) r.read<String>('name')]);

  Future<int> countLists() async {
    final count = shoppingListsTable.id.count();
    final query = selectOnly(shoppingListsTable)..addColumns([count]);
    return (await query.getSingle()).read(count) ?? 0;
  }

  Future<void> upsertList(ShoppingListRow row) =>
      into(shoppingListsTable).insertOnConflictUpdate(row);

  Future<void> deleteList(String id) =>
      (delete(shoppingListsTable)..where((t) => t.id.equals(id))).go();

  /// Position after the last item of [listId].
  Future<int> nextPosition(String listId) async {
    final max = shoppingListItemsTable.position.max();
    final query = selectOnly(shoppingListItemsTable)
      ..addColumns([max])
      ..where(shoppingListItemsTable.listId.equals(listId));
    final current = (await query.getSingle()).read(max);
    return current == null ? 0 : current + 1;
  }

  Future<void> upsertItem(ShoppingListItemRow row) =>
      into(shoppingListItemsTable).insertOnConflictUpdate(row);

  Future<void> setChecked(String itemId, {required bool checked}) =>
      (update(shoppingListItemsTable)..where((t) => t.id.equals(itemId))).write(
        ShoppingListItemsTableCompanion(isChecked: Value(checked)),
      );

  Future<void> deleteItem(String itemId) =>
      (delete(shoppingListItemsTable)..where((t) => t.id.equals(itemId))).go();

  Future<void> uncheckAll(String listId) =>
      (update(
        shoppingListItemsTable,
      )..where((t) => t.listId.equals(listId))).write(
        const ShoppingListItemsTableCompanion(isChecked: Value(false)),
      );

  Future<void> clearChecked(String listId) => (delete(
    shoppingListItemsTable,
  )..where((t) => t.listId.equals(listId) & t.isChecked.equals(true))).go();

  /// Marks [listId] as just changed so it sorts first.
  Future<void> touch(String listId, DateTime at) =>
      (update(shoppingListsTable)..where((t) => t.id.equals(listId))).write(
        ShoppingListsTableCompanion(updatedAt: Value(at)),
      );
}
