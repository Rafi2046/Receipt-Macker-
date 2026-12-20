import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../services/ads/ad_providers.dart';
import '../../services/pdf/pdf_template.dart';
import '../../services/pdf/pdf_template_catalog.dart';
import '../../services/pdf/pdf_template_catalog_entry.dart';
import '../../services/pdf/pdf_template_category.dart';
import '../../services/purchases/free_plan.dart';
import '../../services/purchases/template_choice.dart';
import '../../services/service_providers.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../layout/app_scaffold.dart';
import 'pdf_template_labels.dart';
import 'pro_gate_sheet.dart';
import 'template_catalog_tile.dart';
import 'template_category_chips.dart';

/// Full-screen category grid for picking a layout + accent catalog entry.
class TemplateCatalogPicker extends ConsumerStatefulWidget {
  const TemplateCatalogPicker({
    required this.selectedLayout,
    required this.selectedAccentHex,
    required this.isPro,
    super.key,
  });

  final PdfTemplate selectedLayout;
  final String? selectedAccentHex;
  final bool isPro;

  /// Opens the picker. Returns the chosen entry, or null if cancelled.
  static Future<PdfTemplateCatalogEntry?> open(
    BuildContext context, {
    required PdfTemplate selectedLayout,
    required String? selectedAccentHex,
    required bool isPro,
  }) {
    return Navigator.of(context).push<PdfTemplateCatalogEntry>(
      MaterialPageRoute(
        builder: (_) => TemplateCatalogPicker(
          selectedLayout: selectedLayout,
          selectedAccentHex: selectedAccentHex,
          isPro: isPro,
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
  late PdfTemplateCatalogEntry _draft;

  @override
  void initState() {
    super.initState();
    _draft = PdfTemplateCatalog.resolve(
      layout: widget.selectedLayout,
      accentHex: widget.selectedAccentHex,
    );
    _category = _draft.category;
  }

  Color _accentColor(String hex) {
    final clean = hex.replaceAll('#', '');
    final val = int.tryParse(clean, radix: 16) ?? 0xFF5738;
    return Color(0xFF000000 | val);
  }

  /// A Pro design a free user may not use yet. The one opened with a
  /// rewarded ad counts as unlocked.
  bool _locked(PdfTemplateCatalogEntry entry) => !FreePlan.canUse(
    entry.layout,
    isPro: widget.isPro,
    adUnlockedId: ref.read(appPreferencesProvider).adUnlockedTemplate,
  );

  Future<void> _onTap(PdfTemplateCatalogEntry entry) async {
    if (_locked(entry)) {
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
        entry.layout,
      );
      if (!mounted) return;
    }
    setState(() => _draft = entry);
  }

  void _save() => Navigator.of(context).pop(_draft);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final items = PdfTemplateCatalog.byCategory(_category);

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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TemplateCategoryChips(
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: GridView.builder(
              // A new tab starts at its top, not at the last scroll offset.
              key: ValueKey(_category),
              // Top room for the crown that sits over each card's corner.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                TemplateCatalogTile.badgeOverhang,
                AppSpacing.pagePadding,
                AppSpacing.xxxl,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.64,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final entry = items[index];
                final selected = entry.id == _draft.id;
                final locked = _locked(entry);
                final accent = _accentColor(entry.accentHex);
                return TemplateCatalogTile(
                  title:
                      '${l10n.templateName(entry.layout)} · '
                      '${l10n.swatchName(entry.swatch.id)}',
                  selected: selected,
                  locked: locked,
                  premium: entry.requiresPro,
                  accent: accent,
                  layout: entry.layout,
                  onTap: () => _onTap(entry),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
