import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/inputs/app_switch.dart';
import '../../../../../core/widgets/inputs/segmented_choice.dart';

/// Paid / Unpaid seal: on or off, its size, and back to the default spot.
/// It is moved by tapping the page above.
class CustomizeStampTab extends StatelessWidget {
  const CustomizeStampTab({
    required this.style,
    required this.onChanged,
    super.key,
  });

  final PdfStyle style;
  final ValueChanged<PdfStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final shown = style.shows(PdfPart.stamp);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.stampShow,
                style: context.textStyles.bodyLarge?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            AppSwitch(
              value: shown,
              onChanged: (v) =>
                  onChanged(style.toggled(PdfPart.stamp, show: v)),
            ),
          ],
        ),
        if (shown) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  AppIcons.stamp,
                  size: AppSizes.iconSm,
                  color: colors.primary,
                ),
                Expanded(
                  child: Text(
                    l10n.stampHint,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SegmentedChoice<PdfStampSize>(
            value: style.stampSize,
            onChanged: (size) => onChanged(style.copyWith(stampSize: size)),
            options: [
              (PdfStampSize.small, l10n.fontSizeSmall),
              (PdfStampSize.medium, l10n.fontSizeMedium),
              (PdfStampSize.large, l10n.fontSizeLarge),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => onChanged(
                style.copyWith(
                  stampX: PdfStyle.defaultStampX,
                  stampY: PdfStyle.defaultStampY,
                ),
              ),
              icon: const Icon(AppIcons.reset, size: AppSizes.iconSm),
              label: Text(l10n.stampReset),
            ),
          ),
        ],
      ],
    );
  }
}
