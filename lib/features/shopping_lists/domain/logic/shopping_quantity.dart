import '../../../../core/utils/money.dart';

/// The − / + stepper on a shopping row: one whole unit per tap, never
/// below one. Quantities are in thousandths (1500 = 1.5).
abstract final class ShoppingQuantity {
  static const int step = Money.quantityScale;
  static const int minimum = Money.quantityScale;

  static int increase(int quantityMilli) => quantityMilli + step;

  /// One less, but not under [minimum]; 1.5 goes to 1, not 0.5.
  static int decrease(int quantityMilli) =>
      quantityMilli - step < minimum ? minimum : quantityMilli - step;

  static bool canDecrease(int quantityMilli) => quantityMilli > minimum;
}
