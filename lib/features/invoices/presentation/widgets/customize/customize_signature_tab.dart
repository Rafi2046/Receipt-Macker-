import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/buttons/app_button.dart';
import '../../../../../core/widgets/inputs/app_switch.dart';

/// Show or hide the signature, and a way to draw or change it.
class CustomizeSignatureTab extends StatelessWidget {
  const CustomizeSignatureTab({
    required this.style,
    required this.onChanged,
    required this.onEditSignature,
    super.key,
  });

  final PdfStyle style;
  final ValueChanged<PdfStyle> onChanged;
  final VoidCallback onEditSignature;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = style.shows(PdfPart.signature);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.signatureShow,
                  style: context.textStyles.bodyLarge?.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              AppSwitch(
                value: shown,
                onChanged: (v) =>
                    onChanged(style.toggled(PdfPart.signature, show: v)),
              ),
            ],
          ),
          AppButton(
            label: l10n.signatureEdit,
            icon: AppIcons.signature,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: onEditSignature,
          ),
        ],
      ),
    );
  }
}
