import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/database/app_database.dart';
import 'package:receipt_maker/core/errors/failure.dart';
import 'package:receipt_maker/core/errors/result.dart';
import 'package:receipt_maker/features/shopping_lists/data/repositories/shopping_list_repository_impl.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list.dart';

void main() {
  late AppDatabase db;
  late ShoppingListRepositoryImpl repo;
  var now = DateTime.utc(2026, 11, 2, 8);
  final created = DateTime.utc(2026, 10, 5);

  ShoppingList list(String id, String name) => ShoppingList(
    id: id,
    name: name,
    currencyCode: 'BDT',
    createdAt: created,
    updatedAt: created,
  );

  Future<List<String>> itemNames(String listId) async =>
      (await repo.watchDetail(listId).first)!.items.map((i) => i.name).toList();

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 11, 2, 8);
    repo = ShoppingListRepositoryImpl(db.shoppingListDao, now: () => now);
  });
  tearDown(() => db.close());

  test('saves a list, trims its name and counts it', () async {
    final saved = await repo.saveList(list('a', ' Monthly bazar '));
    expect(saved.valueOrNull?.name, 'Monthly bazar');
    expect(saved.valueOrNull?.updatedAt, now);
    expect((await repo.countLists()).valueOrNull, 1);
  });

  test('rejects an empty list or item name', () async {
    final result = await repo.saveList(list('a', '  '));
    expect(result, isA<Err<ShoppingList>>());
    expect((result as Err).failure, isA<ValidationFailure>());

    await repo.saveList(list('a', 'Bazar'));
    expect((await repo.addItem('a', ' ')).isOk, isFalse);
  });

  test('adds items in order with quantity one and no price', () async {
    await repo.saveList(list('a', 'Bazar'));
    await repo.addItem('a', 'Rice');
    await repo.addItem('a', ' Oil ');
    final detail = await repo.watchDetail('a').first;
    expect(detail!.items.map((i) => i.name), ['Rice', 'Oil']);
    expect(detail.items.map((i) => i.position), [0, 1]);
    expect(detail.items.first.quantityMilli, 1000);
    expect(detail.items.first.estPriceMinor, isNull);
  });

  test('summary counts bought items and sums estimates', () async {
    await repo.saveList(list('a', 'Bazar'));
    final rice = (await repo.addItem('a', 'Rice')).valueOrNull!;
    final oil = (await repo.addItem('a', 'Oil')).valueOrNull!;
    await repo.updateItem(
      rice.copyWith(quantityMilli: 5000, estPriceMinor: 8000),
    );
    await repo.updateItem(oil.copyWith(estPriceMinor: 19000));
    await repo.setChecked(rice.id, checked: true);

    final summary = (await repo.watchSummaries().first).single;
    expect(summary.itemCount, 2);
    expect(summary.checkedCount, 1);
    expect(summary.totals.estimatedMinor, 40000 + 19000);
    expect(summary.totals.boughtMinor, 40000);
    expect(summary.totals.remainingMinor, 19000);
  });

  test('an empty list still shows in the overview', () async {
    await repo.saveList(list('a', 'Bazar'));
    final summary = (await repo.watchSummaries().first).single;
    expect(summary.itemCount, 0);
  });

  test('most recently changed list comes first', () async {
    await repo.saveList(list('a', 'Old'));
    now = now.add(const Duration(hours: 1));
    await repo.saveList(list('b', 'New'));
    now = now.add(const Duration(hours: 1));
    await repo.addItem('a', 'Rice');
    final names = (await repo.watchSummaries().first).map((s) => s.name);
    expect(names, ['Old', 'New']);
  });

  test('uncheck all and clear bought', () async {
    await repo.saveList(list('a', 'Bazar'));
    final rice = (await repo.addItem('a', 'Rice')).valueOrNull!;
    final oil = (await repo.addItem('a', 'Oil')).valueOrNull!;
    await repo.setChecked(rice.id, checked: true);
    await repo.setChecked(oil.id, checked: true);
    await repo.uncheckAll('a');
    var items = (await repo.watchDetail('a').first)!.items;
    expect(items.every((i) => !i.isChecked), isTrue);

    await repo.setChecked(oil.id, checked: true);
    await repo.clearChecked('a');
    expect(await itemNames('a'), ['Rice']);
    items = (await repo.watchDetail('a').first)!.items;
    expect(items.single.isChecked, isFalse);
  });

  test('deleting a list deletes its items', () async {
    await repo.saveList(list('a', 'Bazar'));
    await repo.addItem('a', 'Rice');
    await repo.deleteList('a');
    expect(await repo.watchDetail('a').first, isNull);
    expect(await db.select(db.shoppingListItemsTable).get(), isEmpty);
  });

  test('frequent names count across lists, most used first', () async {
    await repo.saveList(list('a', 'November'));
    await repo.saveList(list('b', 'December'));
    await repo.addItem('a', 'Rice');
    await repo.addItem('a', 'Salt');
    await repo.addItem('b', 'rice');
    await repo.addItem('b', 'Eggs');
    final names = await repo.watchFrequentNames().first;
    expect(names.first.toLowerCase(), 'rice');
    expect(names.length, 3);
  });
}
