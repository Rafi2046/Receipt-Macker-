import '../../../../core/database/daos/shopping_list_dao.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/models/shopping_list.dart';
import '../../domain/models/shopping_list_detail.dart';
import '../../domain/models/shopping_list_item.dart';
import '../../domain/models/shopping_list_summary.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../mappers/shopping_list_mapper.dart';

class ShoppingListRepositoryImpl implements ShoppingListRepository {
  ShoppingListRepositoryImpl(this._dao, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ShoppingListDao _dao;
  final DateTime Function() _now;

  /// Field name a [ValidationFailure] reports for an empty name.
  static const String nameField = 'name';

  static Failure _db(Object e, StackTrace s) =>
      e is Failure ? e : DatabaseFailure(cause: e, stackTrace: s);

  DateTime get _utcNow => _now().toUtc();

  @override
  Stream<List<ShoppingListSummary>> watchSummaries() => _dao
      .watchAllWithItems()
      .map((lists) => [for (final l in lists) l.toSummary()]);

  @override
  Stream<ShoppingListDetail?> watchDetail(String id) =>
      _dao.watchOneWithItems(id).map((l) => l?.toDetail());

  @override
  Stream<List<String>> watchFrequentNames({int limit = 30}) =>
      _dao.watchFrequentNames(limit: limit);

  @override
  Future<Result<int>> countLists() =>
      Result.guard(_dao.countLists, onError: _db);

  @override
  Future<Result<ShoppingList>> saveList(ShoppingList list) =>
      Result.guard(() async {
        if (list.name.trim().isEmpty) throw const ValidationFailure(nameField);
        final row = list.copyWith(updatedAt: _utcNow).toRow();
        await _dao.upsertList(row);
        return row.toDomain();
      }, onError: _db);

  @override
  Future<Result<void>> deleteList(String id) =>
      Result.guard(() => _dao.deleteList(id), onError: _db);

  @override
  Future<Result<ShoppingListItem>> addItem(String listId, String name) =>
      Result.guard(() async {
        if (name.trim().isEmpty) throw const ValidationFailure(nameField);
        final item = ShoppingListItem(
          id: IdGenerator.next(),
          listId: listId,
          name: name.trim(),
          position: await _dao.nextPosition(listId),
        );
        await _dao.upsertItem(item.toRow());
        await _dao.touch(listId, _utcNow);
        return item;
      }, onError: _db);

  @override
  Future<Result<void>> updateItem(ShoppingListItem item) =>
      Result.guard(() async {
        if (item.name.trim().isEmpty) throw const ValidationFailure(nameField);
        await _dao.upsertItem(item.toRow());
        await _dao.touch(item.listId, _utcNow);
      }, onError: _db);

  @override
  Future<Result<void>> setChecked(String itemId, {required bool checked}) =>
      Result.guard(
        () => _dao.setChecked(itemId, checked: checked),
        onError: _db,
      );

  @override
  Future<Result<void>> deleteItem(String itemId) =>
      Result.guard(() => _dao.deleteItem(itemId), onError: _db);

  @override
  Future<Result<void>> uncheckAll(String listId) =>
      Result.guard(() => _dao.uncheckAll(listId), onError: _db);

  @override
  Future<Result<void>> clearChecked(String listId) =>
      Result.guard(() => _dao.clearChecked(listId), onError: _db);
}
