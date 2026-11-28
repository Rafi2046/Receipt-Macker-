/// Picks the one-tap item chips under a shopping list.
///
/// Names the user bought before come first (in the order given, most
/// frequent first), then [common] bazar items. Duplicates (ignoring case
/// and spaces), names already on the list, and names not matching [query]
/// are dropped.
abstract final class ShoppingSuggestions {
  static List<String> pick({
    required List<String> history,
    required List<String> common,
    required Iterable<String> onList,
    String query = '',
    int limit = 12,
  }) {
    final taken = {for (final n in onList) _key(n)};
    final needle = _key(query);
    final picked = <String>[];
    for (final name in [...history, ...common]) {
      final key = _key(name);
      if (key.isEmpty || taken.contains(key)) continue;
      if (needle.isNotEmpty && !key.contains(needle)) continue;
      taken.add(key);
      picked.add(name.trim());
      if (picked.length == limit) break;
    }
    return picked;
  }

  static String _key(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
