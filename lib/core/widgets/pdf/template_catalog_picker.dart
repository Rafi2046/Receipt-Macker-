import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../services/ads/ad_providers.dart';
import '../../services/pdf/brand_swatch.dart';
import '../../services/pdf/pdf_template.dart';
import '../../services/pdf/pdf_template_catalog.dart';
import '../../services/pdf/pdf_template_catalog_entry.dart';
import '../../services/pdf/pdf_template_category.dart';
import '../../services/purchases/free_plan.dart';
import '../../services/purchases/template_choice.dart';
import '../../services/service_providers.dart';
import '../../utils/color_from_hex.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../layout/app_scaffold.dart';
import 'pdf_template_labels.dart';
import 'pro_gate_sheet.dart';
import 'template_catalog_tile.dart';
import 'template_category_chips.dart';
import 'template_color_panel.dart';

/// Full-screen picker for the document design: one card per layout, all
/// painted in the chosen invoice color, with the color row at the bottom.
/// Returns the layout and color together when the user saves.
class TemplateCatalogPicker extends ConsumerStatefulWidget {
  const TemplateCatalogPicker({
    required this.selectedLayout,
    required this.selectedAccentHex,
    required this.isPro,
    this.logoAccentHex,
    super.key,
  });

  final PdfTemplate selectedLayout;
  final String? selectedAccentHex;
  final bool isPro;

  /// The logo's main color, offered first in the color row.
  final String? logoAccentHex;

  /// Opens the picker. Returns the chosen layout and color, or null if
  /// cancelled.
  static Future<PdfTemplateCatalogEntry?> open(
    BuildContext context, {
    required PdfTemplate selectedLayout,
    required String? selectedAccentHex,
    required bool isPro,
    String? logoAccentHex,
  }) {
    return Navigator.of(context).push<PdfTemplateCatalogEntry>(
      MaterialPageRoute(
        builder: (_) => TemplateCatalogPicker(
          selectedLayout: selectedLayout,
          selectedAccentHex: selectedAccentHex,
          isPro: isPro,
          logoAccentHex: logoAccentHex,
        ),
      ),
    );
  }

  @override
  ConsumerState<TemplateCatalogPicker> createState() =>
      _TemplateCatalogPickerState();
}

class _TemplateCatalogPickerState extends ConsumerState<TemplateCatalogPicker> {
  late PdfTemplateCategory _category;
  late PdfTemplate _layout;
  late String _accentHex;

  @override
  void initState() {
    super.initState();
    _layout = widget.selectedLayout;
    _accentHex = widget.selectedAccentHex ?? BrandSwatch.coral.hex;
    _category = PdfTemplateCatalog.resolve(
      layout: _layout,
      accentHex: _accentHex,
    ).category;
  }

  /// A Pro design a free user may not use yet. The one opened with a
  /// rewarded ad counts as unlocked.
  bool _locked(PdfTemplate layout) => !FreePlan.canUse(
    layout,
    isPro: widget.isPro,
    adUnlockedId: ref.read(appPreferencesProvider).adUnlockedTemplate,
  );

  Future<void> _onTap(PdfTemplate layout) async {
    if (_locked(layout)) {
      final l10n = context.l10n;
      final earned = await ProGateSheet.show(
        context,
        title: l10n.templateProTitle,
        body: l10n.templateProBody,
        watchAd: ref.read(rewardedAdPresenterProvider).showForReward,
      );
      if (!earned || !mounted) return;
      await TemplateChoice.unlockWithAd(
        ref.read(appPreferencesProvider),
        layout,
      );
      if (!mounted) return;
    }
    setState(() => _layout = layout);
  }

  void _save() => Navigator.of(context).pop(
    PdfTemplateCatalogEntry(
      id: '${_layout.id}_${_accentHex.replaceAll('#', '').toLowerCase()}',
      layout: _layout,
      accentHex: _accentHex,
      category: _category,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return AppScaffold(
      title: l10n.templateCatalogTitle,
      actions: [
        TextButton(
          onPressed: _save,
          child: Text(
            l10n.save,
            style: context.textStyles.labelLarge?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
      bottomBar: TemplateColorPanel(
        selectedHex: _accentHex,
        template: _layout,
        logoHex: widget.logoAccentHex,
        onSelected: (hex) => setState(() => _accentHex = hex),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TemplateCategoryChips(
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: _LayoutGrid(
              category: _category,
              selected: _layout,
              accent: colorFromHex(_accentHex, fallback: colors.primary),
              isPro: widget.isPro,
              onTap: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _LayoutGrid extends StatelessWidget {
  const _LayoutGrid({
    required this.category,
    required this.selected,
    required this.accent,
    required this.isPro,
    required this.onTap,
  });

  final PdfTemplateCategory category;
  final PdfTemplate selected;
  final Color accent;
  final bool isPro;
  final ValueChanged<PdfTemplate> onTap;

  @override
  Widget build(BuildContext context) {
    final items = PdfTemplateCatalog.layoutsByCategory(category);
    return GridView.builder(
      // A new tab starts at its top, not at the last scroll offset.
      key: ValueKey(category),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        AppSpacing.lg,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.64,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final layout = items[index].layout;
        return TemplateCatalogTile(
          title: context.l10n.templateName(layout),
          selected: layout == selected,
          // Pro users own every design, so they see no marks.
          premium: layout.requiresPro && !isPro,
          accent: accent,
          layout: layout,
          onTap: () => onTap(layout),
        );
      },
    );
  }
}
