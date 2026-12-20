import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import 'customize_tab.dart';

/// The row of tools at the bottom of Customize; scrolls sideways when the
/// labels do not fit.
class CustomizeTabBar extends StatelessWidget {
  const CustomizeTabBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final CustomizeTab selected;
  final ValueChanged<CustomizeTab> onSelected;

  static const double _itemWidth = 76;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              for (final tab in CustomizeTab.values)
                Semantics(
                  selected: tab == selected,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelected(tab),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppSpacing.md),
                    ),
                    child: SizedBox(
                      width: _itemWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        child: Column(
                          spacing: AppSpacing.xs,
                          children: [
                            Icon(
                              tab.icon,
                              size: AppSizes.iconMd,
                              color: tab == selected
                                  ? colors.primary
                                  : colors.textSecondary,
                            ),
                            Text(
                              tab.label(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.labelSmall?.copyWith(
                                color: tab == selected
                                    ? colors.primary
                                    : colors.textSecondary,
                                fontWeight: tab == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
