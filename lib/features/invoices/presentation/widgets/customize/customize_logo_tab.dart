import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/constants/app_radius.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/inputs/segmented_choice.dart';
import '../../../../business_profile/business_profile.dart';

/// The business logo (tap to add or change it in the profile) and how big
/// it prints.
class CustomizeLogoTab extends ConsumerWidget {
  const CustomizeLogoTab({
    required this.style,
    required this.onChanged,
    required this.onEditLogo,
    super.key,
  });

  final PdfStyle style;
  final ValueChanged<PdfStyle> onChanged;
  final VoidCallback onEditLogo;

  static const double _box = 96;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final relative = ref.watch(currentBusinessProfileProvider).value?.logoPath;
    final path = relative == null || relative.isEmpty
        ? null
        : ref.watch(profileImagePathProvider(relative)).value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          Semantics(
            button: true,
            label: path == null ? l10n.logoAdd : l10n.logoChange,
            child: InkWell(
              onTap: onEditLogo,
              borderRadius: AppRadius.card,
              child: Container(
                width: _box,
                height: _box,
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: path == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: AppSpacing.xs,
                        children: [
                          Icon(AppIcons.add, color: colors.textSecondary),
                          Text(
                            l10n.logoAdd,
                            textAlign: TextAlign.center,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Image.file(File(path), fit: BoxFit.contain),
                      ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  l10n.logoSizeLabel,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SegmentedChoice<PdfLogoSize>(
                  value: style.logoSize,
                  onChanged: (size) =>
                      onChanged(style.copyWith(logoSize: size)),
                  options: const [
                    (PdfLogoSize.small, 'S'),
                    (PdfLogoSize.medium, 'M'),
                    (PdfLogoSize.large, 'L'),
                    (PdfLogoSize.extraLarge, 'XL'),
                  ],
                ),
                TextButton.icon(
                  onPressed: onEditLogo,
                  icon: const Icon(AppIcons.edit, size: AppSizes.iconSm),
                  label: Text(path == null ? l10n.logoAdd : l10n.logoChange),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
