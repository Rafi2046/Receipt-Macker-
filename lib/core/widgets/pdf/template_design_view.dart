import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/pdf_template.dart';
import '../../utils/color_from_hex.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../buttons/app_button.dart';
import '../display/premium_crown_badge.dart';
import '../layout/app_scaffold.dart';
import 'mini_layout_thumbnail.dart';
import 'pdf_template_labels.dart';
import 'template_color_panel.dart';

/// One design, large, with the invoice color under it. Picking a color
/// repaints the page at once; "Use this design" returns the color (after
/// [canUse] lets it through, e.g. the Pro gate). Back returns null.
class TemplateDesignView extends StatefulWidget {
  const TemplateDesignView({
    required this.layout,
    required this.initialAccentHex,
    required this.premium,
    required this.canUse,
    this.logoAccentHex,
    super.key,
  });

  final PdfTemplate layout;
  final String initialAccentHex;

  /// Shows the crown by the name (free user, Pro design).
  final bool premium;

  /// Asks for Pro or an ad when needed; true when the design may be used.
  final Future<bool> Function() canUse;
  final String? logoAccentHex;

  /// Opens the design. Returns the chosen color, or null if the user went
  /// back.
  static Future<String?> open(
    BuildContext context, {
    required PdfTemplate layout,
    required String initialAccentHex,
    required bool premium,
    required Future<bool> Function() canUse,
    String? logoAccentHex,
  }) => Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => TemplateDesignView(
        layout: layout,
        initialAccentHex: initialAccentHex,
        premium: premium,
        canUse: canUse,
        logoAccentHex: logoAccentHex,
      ),
    ),
  );

  @override
  State<TemplateDesignView> createState() => _TemplateDesignViewState();
}

class _TemplateDesignViewState extends State<TemplateDesignView> {
  late String _accentHex = widget.initialAccentHex;

  Future<void> _use() async {
    if (!await widget.canUse() || !mounted) return;
    Navigator.of(context).pop(_accentHex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return AppScaffold(
      title: l10n.templateName(widget.layout),
      bottomBar: TemplateColorPanel(
        selectedHex: _accentHex,
        template: widget.layout,
        logoHex: widget.logoAccentHex,
        onSelected: (hex) => setState(() => _accentHex = hex),
        footer: AppButton(
          label: l10n.templateUseDesign,
          onPressed: _use,
          expand: true,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: _Page(widget.layout, _accentHex)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                if (widget.premium) const PremiumCrownBadge(),
                Flexible(
                  child: Text(
                    l10n.templateDesc(widget.layout),
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The sample page as large as fits, keeping its paper shape.
class _Page extends StatelessWidget {
  const _Page(this.layout, this.accentHex);

  final PdfTemplate layout;
  final String accentHex;

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio:
          MiniLayoutThumbnail.designWidth / MiniLayoutThumbnail.designHeight,
      child: LayoutBuilder(
        builder: (context, constraints) => MiniLayoutThumbnail(
          template: layout,
          accentColor: colorFromHex(
            accentHex,
            fallback: context.appColors.primary,
          ),
          width: constraints.maxWidth,
          height: constraints.maxHeight,
        ),
      ),
    ),
  );
}
