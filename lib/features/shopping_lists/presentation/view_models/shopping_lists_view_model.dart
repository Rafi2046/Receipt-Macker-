import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/shopping_list_summary.dart';
import '../../providers.dart';

part 'shopping_lists_view_model.g.dart';

/// Every shopping list, most recently changed first. Updates live.
@riverpod
class ShoppingListsViewModel extends _$ShoppingListsViewModel {
  @override
  Stream<List<ShoppingListSummary>> build() =>
      ref.watch(shoppingListRepositoryProvider).watchSummaries();
}
