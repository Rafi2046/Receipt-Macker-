import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_radius.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/pdf_template.dart';
import '../display/premium_crown_badge.dart';
import 'mini_layout_thumbnail.dart';

/// One design in the template catalog: the full page thumbnail and its name.
/// Nothing covers the page. A Pro design a free user has not unlocked shows
/// a small gold crown before its name; tapping it offers Pro or an ad.
class TemplateCatalogTile extends StatelessWidget {
  const TemplateCatalogTile({
    required this.title,
    required this.selected,
    required this.premium,
    required this.accent,
    required this.layout,
    required this.onTap,
    super.key,
  });

  final String title;
  final bool selected;

  /// Show the crown. Callers pass false for Pro users.
  final bool premium;
  final Color accent;
  final PdfTemplate layout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      elevation: selected ? 2 : 1,
      shadowColor: colors.textPrimary.withValues(alpha: 0.18),
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: Border.all(
              color: selected ? colors.primary : colors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.xs,
                    0,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => MiniLayoutThumbnail(
                      template: layout,
                      accentColor: accent,
                      width: constraints.maxWidth,
                      height: constraints.maxHeight,
                      framed: false,
                    ),
                  ),
                ),
              ),
              _Name(title: title, premium: premium),
            ],
          ),
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.title, required this.premium});

  final String title;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          if (premium) const PremiumCrownBadge(),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textStyles.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
