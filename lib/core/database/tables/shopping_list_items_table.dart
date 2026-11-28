import 'package:drift/drift.dart';

import 'shopping_lists_table.dart';

@DataClassName('ShoppingListItemRow')
class ShoppingListItemsTable extends Table {
  @override
  String get tableName => 'shopping_list_items';

  TextColumn get id => text()();
  TextColumn get listId =>
      text().references(ShoppingListsTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  IntColumn get quantityMilli => integer()();
  TextColumn get unit => text().withDefault(const Constant(''))();

  /// Estimated unit price in minor units, null when not set.
  IntColumn get estPriceMinor => integer().nullable()();
  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
