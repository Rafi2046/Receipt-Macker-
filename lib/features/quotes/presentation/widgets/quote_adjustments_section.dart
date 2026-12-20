import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/inputs/amount_field.dart';
import '../../../../core/widgets/inputs/app_switch.dart';
import '../../../../core/widgets/inputs/percent_field.dart';
import '../../../../core/widgets/inputs/soft_input_theme.dart';
import '../../../../core/widgets/layout/form_group_card.dart';
import '../../../invoices/presentation/widgets/discount_input.dart';
import '../view_models/quote_editor_state.dart';
import '../view_models/quote_editor_view_model.dart';

/// Estimate discount, tax rate (inclusive or not) and shipping, laid out
/// like the invoice editor's Adjustment sheet.
class QuoteAdjustmentsSection extends StatelessWidget {
  const QuoteAdjustmentsSection({
    required this.form,
    required this.vm,
    super.key,
  });

  final QuoteEditorState form;
  final QuoteEditorViewModel vm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = form.draft;
    return FormGroupCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SoftInputTheme(
            style: SoftInputStyle.tile,
            child: DiscountInput(
              // Rebuild the field when the currency changes the amount's scale.
              key: ValueKey(draft.currencyCode),
              label: l10n.fieldDiscount,
              currencyCode: draft.currencyCode,
              discount: draft.discount,
              onChanged: vm.setDiscount,
            ),
          ),
        ),
        PercentField(
          label: l10n.fieldTaxRate,
          hint: l10n.fieldDefaultTaxHint,
          basisPoints: draft.taxRateBasisPoints,
          onChanged: vm.setTaxRate,
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          title: Text(
            l10n.taxInclusiveLabel,
            style: context.textStyles.bodyLarge,
          ),
          onTap: () => vm.setTaxInclusive(inclusive: !draft.taxInclusive),
          trailing: AppSwitch(
            value: draft.taxInclusive,
            onChanged: (v) => vm.setTaxInclusive(inclusive: v),
          ),
        ),
        AmountField(
          key: ValueKey('shipping-${draft.currencyCode}'),
          label: l10n.fieldShipping,
          currencyCode: draft.currencyCode,
          initialMinor: draft.shippingMinor == 0 ? null : draft.shippingMinor,
          onChanged: vm.setShipping,
        ),
      ],
    );
  }
}
