import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/pdf_template_category.dart';
import '../../utils/extensions/l10n_extension.dart';
import 'pdf_template_labels.dart';

/// Scrolling row of template categories. The trailing edge fades so it
/// reads as "more to the right", and the selected chip starts in view.
class TemplateCategoryChips extends StatefulWidget {
  const TemplateCategoryChips({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PdfTemplateCategory selected;
  final ValueChanged<PdfTemplateCategory> onSelected;

  @override
  State<TemplateCategoryChips> createState() => _TemplateCategoryChipsState();
}

class _TemplateCategoryChipsState extends State<TemplateCategoryChips> {
  final Map<PdfTemplateCategory, GlobalKey> _keys = {
    for (final category in PdfTemplateCategory.values) category: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    final chip = _keys[widget.selected]?.currentContext;
    if (chip == null || !chip.mounted) return;
    Scrollable.ensureVisible(chip, alignment: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final fadeStop =
        1 - AppSizes.chipRowFade / MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: AppSizes.minTapTarget,
      // Only alpha matters for dstIn, so any opaque theme color works.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [colors.textPrimary, colors.textPrimary.withValues(alpha: 0)],
          stops: [fadeStop.clamp(0, 1), 1],
        ).createShader(bounds),
        // Built all at once (eight chips), so the selected one can scroll
        // into view even when it starts off screen.
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(
            left: AppSpacing.pagePadding,
            right: AppSpacing.pagePadding + AppSizes.chipRowFade,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              for (final category in PdfTemplateCategory.values)
                _Chip(
                  key: _keys[category],
                  category: category,
                  selected: category == widget.selected,
                  onTap: () => widget.onSelected(category),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.category,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PdfTemplateCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ChoiceChip(
      label: Text(context.l10n.templateCategoryName(category)),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: colors.ink,
      checkmarkColor: colors.onInk,
      labelStyle: context.textStyles.labelLarge?.copyWith(
        color: selected ? colors.onInk : colors.textSecondary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(color: selected ? colors.ink : colors.border),
      backgroundColor: colors.surface,
    );
  }
}
