import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_opacity.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';

/// "− 5 kg +" on a shopping row. − is disabled at one.
class ShoppingQuantityStepper extends StatelessWidget {
  const ShoppingQuantityStepper({
    required this.itemName,
    required this.label,
    required this.canDecrease,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final String itemName;

  /// Quantity and unit, already formatted ("5 kg", "১২").
  final String label;
  final bool canDecrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: AppIcons.minus,
          tooltip: l10n.shoppingListLess(itemName),
          onPressed: canDecrease ? onDecrease : null,
        ),
        // Long quantities ("২৫ কেজি") at large font sizes shrink rather
        // than pushing the row off screen.
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSizes.iconLg,
            maxWidth: AppSizes.stepperLabelMax,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: context.textStyles.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        _StepButton(
          icon: AppIcons.add,
          tooltip: l10n.shoppingListMore(itemName),
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.minTapTarget,
        height: AppSizes.minTapTarget,
      ),
      icon: Container(
        width: AppSizes.stepperButton,
        height: AppSizes.stepperButton,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primary.withValues(
            alpha: onPressed == null ? 0 : AppOpacity.tint,
          ),
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          icon,
          size: AppSizes.iconSm,
          color: onPressed == null ? colors.textSecondary : colors.primary,
        ),
      ),
    );
  }
}
