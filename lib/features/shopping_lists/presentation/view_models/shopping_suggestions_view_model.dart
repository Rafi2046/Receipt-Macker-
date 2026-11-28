import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/logic/shopping_suggestions.dart';
import '../../providers.dart';
import 'shopping_list_view_model.dart';

part 'shopping_suggestions_view_model.g.dart';

/// What is typed in a list's add bar; it filters the chips.
@riverpod
class ShoppingAddQuery extends _$ShoppingAddQuery {
  @override
  String build(String listId) => '';

  void set(String query) => state = query;
}

/// Item names used before on any list, most often used first.
@riverpod
Stream<List<String>> shoppingHistory(Ref ref) =>
    ref.watch(shoppingListRepositoryProvider).watchFrequentNames();

/// One-tap chips for a list: past items, then [commonCsv] (the UI
/// language's comma-separated common bazar items), minus what is already
/// on the list, filtered by the typed text.
@riverpod
List<String> shoppingSuggestions(Ref ref, String listId, String commonCsv) {
  final onList =
      ref.watch(shoppingListViewModelProvider(listId)).value?.detail.items ??
      const [];
  return ShoppingSuggestions.pick(
    history: ref.watch(shoppingHistoryProvider).value ?? const [],
    common: commonCsv.split(','),
    onList: [for (final i in onList) i.name],
    query: ref.watch(shoppingAddQueryProvider(listId)),
  );
}
