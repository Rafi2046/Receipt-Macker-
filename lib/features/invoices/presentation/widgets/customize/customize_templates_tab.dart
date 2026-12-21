import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_radius.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/brand_swatch.dart';
import '../../../../../core/services/pdf/pdf_template.dart';
import '../../../../../core/services/pdf/pdf_template_catalog.dart';
import '../../../../../core/services/pdf/pdf_template_catalog_entry.dart';
import '../../../../../core/services/pdf/pdf_template_category.dart';
import '../../../../../core/utils/color_from_hex.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/display/premium_crown_badge.dart';
import '../../../../../core/widgets/inputs/filter_pill.dart';
import '../../../../../core/widgets/pdf/mini_layout_thumbnail.dart';
import '../../../../../core/widgets/pdf/pdf_template_labels.dart';

/// Category pills over a sideways strip of designs, one per layout, in the
/// invoice's color (the Color tab changes it). For free users a Pro
/// design has a small crown before its name; picking one is left to
/// [onPick] (which may offer an ad or Pro).
class CustomizeTemplatesTab extends StatefulWidget {
  const CustomizeTemplatesTab({
    required this.template,
    required this.accentHex,
    required this.isPro,
    required this.onPick,
    super.key,
  });

  final PdfTemplate template;
  final String? accentHex;
  final bool isPro;
  final ValueChanged<PdfTemplateCatalogEntry> onPick;

  @override
  State<CustomizeTemplatesTab> createState() => _CustomizeTemplatesTabState();
}

class _CustomizeTemplatesTabState extends State<CustomizeTemplatesTab> {
  late PdfTemplateCategory _category = PdfTemplateCatalog.resolve(
    layout: widget.template,
    accentHex: widget.accentHex,
  ).category;

  // Keys for the selected pill and design, so both start in view even when
  // they sit past the right edge.
  final Map<PdfTemplateCategory, GlobalKey> _pillKeys = {
    for (final category in PdfTemplateCategory.values) category: GlobalKey(),
  };
  final GlobalKey _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reveal(_pillKeys[_category]);
      _reveal(_selectedKey);
    });
  }

  void _reveal(GlobalKey? key) {
    final target = key?.currentContext;
    if (target == null || !target.mounted) return;
    Scrollable.ensureVisible(target, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = PdfTemplateCatalog.layoutsByCategory(_category);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
          ),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              for (final c in PdfTemplateCategory.values)
                FilterPill(
                  key: _pillKeys[c],
                  label: l10n.templateCategoryName(c),
                  selected: c == _category,
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
        ),
        // Sized by its content, so names stay whole at any font size.
        SingleChildScrollView(
          key: ValueKey(_category),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              for (final entry in entries)
                _StripItem(
                  key: entry.layout == widget.template ? _selectedKey : null,
                  entry: entry,
                  selected: entry.layout == widget.template,
                  // Every layout is shown in the invoice's own color.
                  accentHex: widget.accentHex,
                  // Pro users own every design, so they see no marks.
                  premium: entry.requiresPro && !widget.isPro,
                  onTap: () => widget.onPick(entry),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One design in the strip: its page and, under it, its name.
class _StripItem extends StatelessWidget {
  const _StripItem({
    required this.entry,
    required this.selected,
    required this.accentHex,
    required this.premium,
    required this.onTap,
    super.key,
  });

  static const double thumbWidth = 84;
  static const double thumbHeight = 112;

  final PdfTemplateCatalogEntry entry;
  final bool selected;
  final String? accentHex;
  final bool premium;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        spacing: AppSpacing.xs,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            decoration: BoxDecoration(
              borderRadius: AppRadius.card,
              border: Border.all(
                color: selected ? colors.primary : colors.border,
                width: selected
                    ? AppSizes.selectedBorderWidth
                    : AppSizes.borderWidth,
              ),
            ),
            child: MiniLayoutThumbnail(
              template: entry.layout,
              accentColor: colorFromHex(
                accentHex ?? BrandSwatch.coral.hex,
                fallback: colors.primary,
              ),
              width: thumbWidth,
              height: thumbHeight,
            ),
          ),
          SizedBox(
            width: thumbWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                if (premium) const PremiumCrownBadge(),
                Flexible(
                  child: Text(
                    context.l10n.templateName(entry.layout),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: selected ? colors.primary : colors.textSecondary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
