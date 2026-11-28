import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/features/shopping_lists/domain/logic/shopping_quantity.dart';
import 'package:receipt_maker/features/shopping_lists/domain/logic/shopping_suggestions.dart';

void main() {
  group('ShoppingSuggestions.pick', () {
    test('history first, then common items, without duplicates', () {
      final picked = ShoppingSuggestions.pick(
        history: ['Mustard oil', 'rice'],
        common: ['Rice', 'Dal', 'Onion'],
        onList: const [],
      );
      expect(picked, ['Mustard oil', 'rice', 'Dal', 'Onion']);
    });

    test('skips names already on the list, ignoring case and spaces', () {
      final picked = ShoppingSuggestions.pick(
        history: const [],
        common: ['Rice', 'Soybean oil', 'Dal'],
        onList: [' rice ', 'soybean  OIL'],
      );
      expect(picked, ['Dal']);
    });

    test('filters by the typed text', () {
      final picked = ShoppingSuggestions.pick(
        history: ['Green chili'],
        common: ['Chicken', 'Rice'],
        onList: const [],
        query: 'chi',
      );
      expect(picked, ['Green chili', 'Chicken']);
    });

    test('works with Bangla names and stops at the limit', () {
      final picked = ShoppingSuggestions.pick(
        history: const [],
        common: ['চাল', 'ডাল', 'আলু', 'ডিম'],
        onList: ['ডাল'],
        limit: 2,
      );
      expect(picked, ['চাল', 'আলু']);
    });
  });

  group('ShoppingQuantity', () {
    test('steps by one whole unit', () {
      expect(ShoppingQuantity.increase(1000), 2000);
      expect(ShoppingQuantity.decrease(5000), 4000);
    });

    test('never goes below one', () {
      expect(ShoppingQuantity.decrease(1000), 1000);
      expect(ShoppingQuantity.decrease(1500), 1000);
      expect(ShoppingQuantity.canDecrease(1000), isFalse);
      expect(ShoppingQuantity.canDecrease(1500), isTrue);
    });
  });
}
