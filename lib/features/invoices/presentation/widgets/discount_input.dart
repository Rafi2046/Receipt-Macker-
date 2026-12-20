import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/inputs/amount_field.dart';
import '../../../../core/widgets/inputs/percent_field.dart';
import '../../../../core/widgets/inputs/segmented_choice.dart';
import '../../domain/models/discount.dart';
import '../../domain/models/discount_type.dart';

/// No discount, a percentage, or a fixed amount in [currencyCode].
/// Reports null for no discount.
class DiscountInput extends StatelessWidget {
  const DiscountInput({
    required this.label,
    required this.currencyCode,
    required this.discount,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final String currencyCode;
  final Discount? discount;
  final ValueChanged<Discount?> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = discount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(label, style: context.textStyles.labelLarge),
        SegmentedChoice<DiscountType?>(
          value: current?.type,
          options: [
            (null, l10n.discountNone),
            (DiscountType.percent, l10n.percentSymbol),
            (DiscountType.flat, l10n.discountFlat),
          ],
          onChanged: (type) {
            if (type == current?.type) return;
            onChanged(type == null ? null : Discount(type: type, value: 0));
          },
        ),
        // Label is already shown above the segments — keep the value field
        // unlabeled so SoftInputBorder cannot cut through floating text.
        switch (current?.type) {
          null => const SizedBox.shrink(),
          DiscountType.percent => PercentField(
            key: const ValueKey(DiscountType.percent),
            label: '',
            basisPoints: _initial(current),
            errorText: errorText,
            onChanged: (v) =>
                onChanged(Discount(type: DiscountType.percent, value: v ?? 0)),
          ),
          DiscountType.flat => AmountField(
            key: const ValueKey(DiscountType.flat),
            label: '',
            currencyCode: currencyCode,
            initialMinor: _initial(current),
            errorText: errorText,
            onChanged: (v) =>
                onChanged(Discount(type: DiscountType.flat, value: v ?? 0)),
          ),
        },
      ],
    );
  }

  /// A just-chosen type starts empty rather than showing 0.
  static int? _initial(Discount? d) =>
      d == null || d.value == 0 ? null : d.value;
}
