import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/shopping_list_dao.dart';
import '../../domain/logic/shopping_list_calculator.dart';
import '../../domain/models/shopping_list.dart';
import '../../domain/models/shopping_list_detail.dart';
import '../../domain/models/shopping_list_item.dart';
import '../../domain/models/shopping_list_summary.dart';

extension ShoppingListRowMapper on ShoppingListRow {
  ShoppingList toDomain() => ShoppingList(
    id: id,
    name: name,
    currencyCode: currencyCode,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension ShoppingListItemRowMapper on ShoppingListItemRow {
  ShoppingListItem toDomain() => ShoppingListItem(
    id: id,
    listId: listId,
    name: name,
    position: position,
    quantityMilli: quantityMilli,
    unit: unit,
    estPriceMinor: estPriceMinor,
    isChecked: isChecked,
  );
}

extension ShoppingListWithItemsMapper on ShoppingListWithItems {
  ShoppingListDetail toDetail() => ShoppingListDetail(
    list: list.toDomain(),
    items: [for (final i in items) i.toDomain()],
  );

  ShoppingListSummary toSummary() {
    final domainItems = [for (final i in items) i.toDomain()];
    return ShoppingListSummary(
      id: list.id,
      name: list.name,
      currencyCode: list.currencyCode,
      itemCount: items.length,
      checkedCount: items.where((i) => i.isChecked).length,
      totals: ShoppingListCalculator.totals(domainItems),
      updatedAt: list.updatedAt,
    );
  }
}

extension ShoppingListToRow on ShoppingList {
  ShoppingListRow toRow() => ShoppingListRow(
    id: id,
    name: name.trim(),
    currencyCode: currencyCode,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension ShoppingListItemToRow on ShoppingListItem {
  ShoppingListItemRow toRow() => ShoppingListItemRow(
    id: id,
    listId: listId,
    position: position,
    name: name.trim(),
    quantityMilli: quantityMilli,
    unit: unit.trim(),
    estPriceMinor: estPriceMinor,
    isChecked: isChecked,
  );
}
