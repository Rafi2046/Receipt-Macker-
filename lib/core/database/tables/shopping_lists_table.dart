import 'package:drift/drift.dart';

@DataClassName('ShoppingListRow')
class ShoppingListsTable extends Table {
  @override
  String get tableName => 'shopping_lists';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get currencyCode => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
