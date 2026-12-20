import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_radius.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/pdf_template.dart';
import '../display/premium_crown_badge.dart';
import 'mini_layout_thumbnail.dart';

/// One design in the template catalog: a page thumbnail and its name.
/// Pro designs carry a gold crown on the card's corner, clear of the page.
class TemplateCatalogTile extends StatelessWidget {
  const TemplateCatalogTile({
    required this.title,
    required this.selected,
    required this.locked,
    required this.premium,
    required this.accent,
    required this.layout,
    required this.onTap,
    super.key,
  });

  /// How far the crown sits outside the card's top-right corner.
  static const double badgeOverhang = AppSpacing.xs;

  final String title;
  final bool selected;
  final bool locked;
  final bool premium;
  final Color accent;
  final PdfTemplate layout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: _Card(
            title: title,
            selected: selected,
            locked: locked,
            accent: accent,
            layout: layout,
            onTap: onTap,
          ),
        ),
        if (premium)
          const Positioned(
            top: -badgeOverhang,
            right: -badgeOverhang,
            child: PremiumCrownBadge(),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.selected,
    required this.locked,
    required this.accent,
    required this.layout,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final bool locked;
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
                  child: _Page(locked: locked, accent: accent, layout: layout),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.md,
                ),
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
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.locked,
    required this.accent,
    required this.layout,
  });

  final bool locked;
  final Color accent;
  final PdfTemplate layout;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) => MiniLayoutThumbnail(
            template: layout,
            accentColor: accent,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            framed: false,
          ),
        ),
        if (locked)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.textPrimary.withValues(alpha: 0.28),
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppSpacing.xs),
                ),
              ),
              child: Icon(AppIcons.lock, color: colors.surface),
            ),
          ),
      ],
    );
  }
}
