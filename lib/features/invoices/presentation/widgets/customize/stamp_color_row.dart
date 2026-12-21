import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_stamp_color.dart';
import '../../../../../core/utils/color_from_hex.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../l10n/gen/app_localizations.dart';

/// Choice of the seal's ink: Auto (by status), the invoice color, or a
/// fixed ink. Each chip shows the color it would print.
class StampColorRow extends StatelessWidget {
  const StampColorRow({
    required this.selected,
    required this.autoHex,
    required this.invoiceHex,
    required this.onSelected,
    super.key,
  });

  final PdfStampColor selected;

  /// What Auto prints for this invoice right now.
  final String autoHex;
  final String invoiceHex;
  final ValueChanged<PdfStampColor> onSelected;

  static String label(AppLocalizations l10n, PdfStampColor c) => switch (c) {
    PdfStampColor.auto => l10n.stampColorAuto,
    PdfStampColor.invoice => l10n.stampColorInvoice,
    PdfStampColor.red => l10n.stampColorRed,
    PdfStampColor.green => l10n.stampColorGreen,
    PdfStampColor.blue => l10n.stampColorBlue,
    PdfStampColor.black => l10n.stampColorBlack,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          l10n.stampColorTitle,
          style: context.textStyles.titleSmall?.copyWith(
            color: colors.textPrimary,
          ),
        ),
        if (selected == PdfStampColor.auto)
          Text(
            l10n.stampColorAutoHint,
            style: context.textStyles.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final c in PdfStampColor.values)
              _Chip(
                label: label(l10n, c),
                hex: switch (c) {
                  PdfStampColor.auto => autoHex,
                  PdfStampColor.invoice => invoiceHex,
                  _ => c.hex ?? invoiceHex,
                },
                selected: c == selected,
                onTap: () => onSelected(c),
              ),
          ],
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ChoiceChip(
      avatar: Container(
        width: AppSpacing.md,
        height: AppSpacing.md,
        decoration: BoxDecoration(
          color: colorFromHex(hex, fallback: colors.primary),
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
      ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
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
