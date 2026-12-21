import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_radius.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/brand_swatch.dart';
import '../../services/pdf/pdf_template.dart';
import '../../services/purchases/purchase_providers.dart';
import '../../services/purchases/template_choice.dart';
import '../../services/service_providers.dart';
import '../../utils/color_from_hex.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../layout/app_card.dart';
import 'mini_layout_thumbnail.dart';
import 'pdf_template_labels.dart';
import 'template_catalog_picker.dart';

/// The document design in an editor: the current template and its color.
/// Tapping opens the catalog, where both are picked. They are stored in app
/// preferences, so they apply to every document.
class TemplatePickerCard extends ConsumerStatefulWidget {
  const TemplatePickerCard({this.logoAccentHex, super.key});

  /// The logo's main color, offered first in the catalog's color row.
  final String? logoAccentHex;

  @override
  ConsumerState<TemplatePickerCard> createState() => _TemplatePickerCardState();
}

class _TemplatePickerCardState extends ConsumerState<TemplatePickerCard> {
  late PdfTemplate _layout;
  late String _accentHex;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(appPreferencesProvider);
    _layout = PdfTemplate.fromId(prefs.pdfTemplate);
    _accentHex = prefs.brandAccentColor ?? BrandSwatch.coral.hex;
  }

  Future<void> _openCatalog() async {
    final prefs = ref.read(appPreferencesProvider);
    final entry = await TemplateCatalogPicker.open(
      context,
      selectedLayout: _layout,
      selectedAccentHex: _accentHex,
      isPro: ref.read(proStatusProvider),
      logoAccentHex: widget.logoAccentHex,
    );
    if (entry == null || !mounted) return;
    await TemplateChoice.remember(prefs, entry.layout);
    await prefs.setBrandAccentColor(entry.accentHex);
    setState(() {
      _layout = entry.layout;
      _accentHex = entry.accentHex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final accent = colorFromHex(_accentHex, fallback: colors.primary);
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: _openCatalog,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(AppIcons.template, color: colors.textPrimary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Title(
                  title: l10n.editorTemplates,
                  subtitle: l10n.templateName(_layout),
                  accent: accent,
                ),
              ),
              MiniLayoutThumbnail(
                template: _layout,
                accentColor: accent,
                width: 44,
                height: 58,
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(AppIcons.chevronRight, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({
    required this.title,
    required this.subtitle,
    required this.accent,
  });

  final String title;
  final String subtitle;

  /// The invoice color, shown as a dot before the template name.
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textStyles.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          spacing: AppSpacing.xs,
          children: [
            Container(
              width: AppSpacing.md,
              height: AppSpacing.md,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                border: Border.all(color: context.appColors.border),
              ),
            ),
            Flexible(
              child: Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
