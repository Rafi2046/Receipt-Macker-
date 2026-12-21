import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_spacing.dart';
import '../../services/pdf/pdf_template.dart';
import '../../utils/extensions/l10n_extension.dart';
import 'accent_color_row.dart';

/// Bottom panel of the design screen: the invoice color, picked right
/// where the design is picked, and an optional [footer] (the action
/// button). The color applies to every document.
class TemplateColorPanel extends StatelessWidget {
  const TemplateColorPanel({
    required this.selectedHex,
    required this.template,
    required this.onSelected,
    this.logoHex,
    this.footer,
    super.key,
  });

  final String selectedHex;
  final PdfTemplate template;
  final String? logoHex;
  final ValueChanged<String> onSelected;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.md,
            bottom: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(AppIcons.palette, color: colors.textPrimary),
                    Expanded(
                      child: Text(
                        l10n.accentColorTitle,
                        style: context.textStyles.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: AccentColorRow(
                  selectedHex: selectedHex,
                  template: template,
                  logoHex: logoHex,
                  onSelected: onSelected,
                ),
              ),
              if (footer case final footer?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    AppSpacing.sm,
                    AppSpacing.pagePadding,
                    0,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
