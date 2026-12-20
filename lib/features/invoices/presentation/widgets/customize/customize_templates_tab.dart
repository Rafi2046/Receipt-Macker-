import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/constants/app_radius.dart';
import '../../../../../core/constants/app_sizes.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/pdf_template.dart';
import '../../../../../core/services/pdf/pdf_template_catalog.dart';
import '../../../../../core/services/pdf/pdf_template_catalog_entry.dart';
import '../../../../../core/services/pdf/pdf_template_category.dart';
import '../../../../../core/utils/color_from_hex.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/inputs/filter_pill.dart';
import '../../../../../core/widgets/pdf/mini_layout_thumbnail.dart';
import '../../../../../core/widgets/pdf/pdf_template_labels.dart';

/// Category pills over a sideways strip of designs. Pro designs show a
/// badge; picking one is left to [onPick] (which may offer an ad or Pro).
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

  static const double _thumbWidth = 84;
  static const double _thumbHeight = 112;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final entries = PdfTemplateCatalog.byCategory(_category);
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
                  label: l10n.templateCategoryName(c),
                  selected: c == _category,
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
        ),
        SizedBox(
          height: _thumbHeight + AppSpacing.md,
          child: ListView.separated(
            key: ValueKey(_category),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final entry = entries[i];
              final selected =
                  entry.layout == widget.template &&
                  entry.accentHex.toLowerCase() ==
                      (widget.accentHex ?? '').toLowerCase();
              return GestureDetector(
                onTap: () => widget.onPick(entry),
                child: Stack(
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
                          entry.accentHex,
                          fallback: colors.primary,
                        ),
                        width: _thumbWidth,
                        height: _thumbHeight,
                      ),
                    ),
                    if (entry.requiresPro && !widget.isPro)
                      Positioned(
                        top: AppSpacing.xs,
                        right: AppSpacing.xs,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.xxs),
                          decoration: BoxDecoration(
                            color: colors.warning,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            AppIcons.proBadge,
                            size: AppSizes.iconSm,
                            color: colors.panel,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
