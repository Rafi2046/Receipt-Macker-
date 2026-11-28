import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/features/shopping_lists/domain/logic/shopping_list_calculator.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_item.dart';

ShoppingListItem _item({int? price, int qty = 1000, bool checked = false}) =>
    ShoppingListItem(
      id: 'i',
      listId: 'l',
      name: 'Rice',
      position: 0,
      quantityMilli: qty,
      estPriceMinor: price,
      isChecked: checked,
    );

void main() {
  group('ShoppingListCalculator.lineMinor', () {
    test('multiplies price by quantity', () {
      expect(
        ShoppingListCalculator.lineMinor(_item(price: 12000, qty: 2000)),
        24000,
      );
    });

    test('rounds each line half-up', () {
      // 0.333 x 1.5 = 0.4995 -> 0.50
      expect(
        ShoppingListCalculator.lineMinor(_item(price: 333, qty: 1500)),
        500,
      );
      // 0.01 x 0.25 = 0.0025 -> 0.00
      expect(ShoppingListCalculator.lineMinor(_item(price: 1, qty: 250)), 0);
    });

    test('works for zero-decimal currencies (JPY minor = yen)', () {
      // 155 yen x 0.5 = 77.5 -> 78
      expect(ShoppingListCalculator.lineMinor(_item(price: 155, qty: 500)), 78);
    });

    test('is null without a price', () {
      expect(ShoppingListCalculator.lineMinor(_item()), isNull);
    });
  });

  group('ShoppingListCalculator.totals', () {
    test('empty list is all zero', () {
      final t = ShoppingListCalculator.totals(const []);
      expect(t.estimatedMinor, 0);
      expect(t.boughtMinor, 0);
      expect(t.remainingMinor, 0);
      expect(t.hasMissingPrices, isFalse);
    });

    test('sums estimated, bought and remaining', () {
      final t = ShoppingListCalculator.totals([
        _item(price: 10000, qty: 2000, checked: true),
        _item(price: 5000),
        _item(price: 333, qty: 1500, checked: true),
      ]);
      expect(t.estimatedMinor, 20000 + 5000 + 500);
      expect(t.boughtMinor, 20500);
      expect(t.remainingMinor, 5000);
      expect(t.hasMissingPrices, isFalse);
    });

    test('items without a price add nothing and flag the totals', () {
      final t = ShoppingListCalculator.totals([
        _item(price: 4000),
        _item(checked: true),
      ]);
      expect(t.estimatedMinor, 4000);
      expect(t.boughtMinor, 0);
      expect(t.hasMissingPrices, isTrue);
    });
  });
}
