import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_maker/app/provider_retry.dart';
import 'package:receipt_maker/core/errors/failure.dart';
import 'package:receipt_maker/core/errors/result.dart';
import 'package:receipt_maker/core/services/clock.dart';
import 'package:receipt_maker/core/services/purchases/purchase_providers.dart';
import 'package:receipt_maker/core/services/service_providers.dart';
import 'package:receipt_maker/core/services/telemetry/analytics_service.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_detail.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_item.dart';
import 'package:receipt_maker/features/shopping_lists/domain/repositories/shopping_list_repository.dart';
import 'package:receipt_maker/features/shopping_lists/presentation/view_models/shopping_list_creator.dart';
import 'package:receipt_maker/features/shopping_lists/presentation/view_models/shopping_list_view_model.dart';
import 'package:receipt_maker/features/shopping_lists/providers.dart';

import '../../../helpers/fake_app_preferences.dart';

class _MockRepo extends Mock implements ShoppingListRepository {}

class _FakeProStatus extends ProStatus {
  _FakeProStatus(this._isPro);
  final bool _isPro;

  @override
  bool build() => _isPro;
}

void main() {
  final now = DateTime.utc(2026, 11, 28, 9);
  final list = ShoppingList(
    id: 'l',
    name: 'Bazar',
    currencyCode: 'BDT',
    createdAt: now,
    updatedAt: now,
  );
  ShoppingListItem item(String id, {bool checked = false, int? price}) =>
      ShoppingListItem(
        id: id,
        listId: 'l',
        name: id,
        position: 0,
        isChecked: checked,
        estPriceMinor: price,
      );

  late _MockRepo repo;
  late FakeAnalyticsService analytics;

  setUpAll(() {
    registerFallbackValue(list);
    registerFallbackValue(item('x'));
  });

  setUp(() {
    repo = _MockRepo();
    analytics = FakeAnalyticsService();
    when(
      () => repo.saveList(any()),
    ).thenAnswer((i) async => Ok(i.positionalArguments.first as ShoppingList));
  });

  ProviderContainer container({bool isPro = false, String? currency}) {
    final c = ProviderContainer(
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repo),
        proStatusProvider.overrideWith(() => _FakeProStatus(isPro)),
        appPreferencesProvider.overrideWithValue(
          FakeAppPreferences(defaultCurrency: currency),
        ),
        analyticsServiceProvider.overrideWithValue(analytics),
        clockProvider.overrideWithValue(() => now),
      ],
      retry: appProviderRetry,
    );
    addTearDown(c.dispose);
    return c;
  }

  group('ShoppingListCreator', () {
    test('a free user can start their first list but not a second', () async {
      final c = container();
      final creator = c.read(shoppingListCreatorProvider.notifier);
      when(() => repo.countLists()).thenAnswer((_) async => const Ok(0));
      expect(await creator.canCreate(), isTrue);
      when(() => repo.countLists()).thenAnswer((_) async => const Ok(1));
      expect(await creator.canCreate(), isFalse);
    });

    test('Pro users can always start a list', () async {
      final c = container(isPro: true);
      when(() => repo.countLists()).thenAnswer((_) async => const Ok(9));
      expect(
        await c.read(shoppingListCreatorProvider.notifier).canCreate(),
        isTrue,
      );
    });

    test('a failed count never blocks the user', () async {
      final c = container();
      when(() => repo.countLists())
          .thenAnswer((_) async => const Err(DatabaseFailure()));
      expect(
        await c.read(shoppingListCreatorProvider.notifier).canCreate(),
        isTrue,
      );
    });

    test('create uses the default currency and logs the event', () async {
      final c = container(currency: 'USD');
      final result = await c
          .read(shoppingListCreatorProvider.notifier)
          .create('Restock');
      final saved = result.valueOrNull!;
      expect(saved.name, 'Restock');
      expect(saved.currencyCode, 'USD');
      expect(saved.createdAt, now);
      expect(analytics.recordedEvents.single.$1, 'shopping_list_created');
      expect(analytics.recordedEvents.single.$2, isNull);
    });
  });

  group('ShoppingListViewModel', () {
    test('splits items into to-buy and bought with totals', () async {
      when(() => repo.watchDetail('l')).thenAnswer(
        (_) => Stream.value(
          ShoppingListDetail(
            list: list,
            items: [
              item('rice', price: 9000),
              item('oil', checked: true, price: 19000),
              item('salt'),
            ],
          ),
        ),
      );
      final c = container();
      c.listen(shoppingListViewModelProvider('l'), (_, _) {});
      final state = (await c.read(shoppingListViewModelProvider('l').future))!;
      expect(state.toBuy.map((i) => i.id), ['rice', 'salt']);
      expect(state.bought.map((i) => i.id), ['oil']);
      expect(state.showsTotals, isTrue);
      expect(state.totals.estimatedMinor, 28000);
      expect(state.totals.boughtMinor, 19000);
      expect(state.totals.hasMissingPrices, isTrue);
    });

    test('blank quick-add input is ignored; toggle flips the tick', () async {
      when(() => repo.watchDetail('l')).thenAnswer(
        (_) => Stream.value(ShoppingListDetail(list: list, items: [])),
      );
      when(() => repo.setChecked(any(), checked: any(named: 'checked')))
          .thenAnswer((_) async => const Ok(null));
      final c = container();
      final vm = c.read(shoppingListViewModelProvider('l').notifier);

      expect((await vm.addItem('   ')).isOk, isTrue);
      verifyNever(() => repo.addItem(any(), any()));

      await vm.toggle(item('rice'));
      verify(() => repo.setChecked('rice', checked: true)).called(1);
    });

    test('stepper adds one, and never drops below one', () async {
      when(() => repo.watchDetail('l')).thenAnswer(
        (_) => Stream.value(ShoppingListDetail(list: list, items: [])),
      );
      when(() => repo.updateItem(any()))
          .thenAnswer((_) async => const Ok(null));
      final vm = container().read(shoppingListViewModelProvider('l').notifier);

      await vm.stepQuantity(item('rice'), up: true);
      final saved =
          verify(() => repo.updateItem(captureAny())).captured.single
              as ShoppingListItem;
      expect(saved.quantityMilli, 2000);

      await vm.stepQuantity(item('rice'), up: false);
      verifyNever(() => repo.updateItem(any()));
    });
  });
}
