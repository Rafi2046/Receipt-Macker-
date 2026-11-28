import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/clock.dart';
import '../../../../core/services/purchases/free_plan.dart';
import '../../../../core/services/purchases/purchase_providers.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/services/telemetry/analytics_service.dart';
import '../../../../core/utils/id_generator.dart';
import '../../domain/models/shopping_list.dart';
import '../../providers.dart';

part 'shopping_list_creator.g.dart';

/// Starts new shopping lists: checks the free-plan limit, then saves.
/// Shared by the lists screen and the dock's create sheet.
// Kept alive: its async work must outlive the sheet that started it.
@Riverpod(keepAlive: true)
class ShoppingListCreator extends _$ShoppingListCreator {
  @override
  void build() {}

  /// False when a free user already has their one list.
  Future<bool> canCreate() async {
    final count = await ref.read(shoppingListRepositoryProvider).countLists();
    return switch (count) {
      // Never block someone because the count failed.
      Err() => true,
      Ok(:final value) => FreePlan.canAddShoppingList(
        isPro: ref.read(proStatusProvider),
        count: value,
      ),
    };
  }

  Future<Result<ShoppingList>> create(String name) async {
    final now = ref.read(clockProvider)().toUtc();
    final currency =
        ref.read(appPreferencesProvider).defaultCurrency ??
        AppConstants.defaultCurrencyCode;
    final result = await ref
        .read(shoppingListRepositoryProvider)
        .saveList(
          ShoppingList(
            id: IdGenerator.next(),
            name: name,
            currencyCode: currency,
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (result.isOk) {
      unawaited(ref.read(analyticsServiceProvider).logShoppingListCreated());
    }
    return result;
  }
}
