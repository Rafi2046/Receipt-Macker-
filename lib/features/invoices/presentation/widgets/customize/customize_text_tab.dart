import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../../core/services/pdf/pdf_page_size.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/inputs/segmented_choice.dart';

/// Text size, plus the PDF's language and paper size.
class CustomizeTextTab extends StatelessWidget {
  const CustomizeTextTab({
    required this.style,
    required this.languageCode,
    required this.pageSize,
    required this.onStyle,
    required this.onLanguage,
    required this.onPageSize,
    super.key,
  });

  final PdfStyle style;
  final String languageCode;
  final PdfPageSize pageSize;
  final ValueChanged<PdfStyle> onStyle;
  final ValueChanged<String> onLanguage;
  final ValueChanged<PdfPageSize> onPageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      children: [
        _Labelled(
          label: l10n.customizeTabFontSize,
          child: SegmentedChoice<PdfFontScale>(
            value: style.fontScale,
            onChanged: (scale) => onStyle(style.copyWith(fontScale: scale)),
            options: [
              (PdfFontScale.small, l10n.fontSizeSmall),
              (PdfFontScale.normal, l10n.fontSizeMedium),
              (PdfFontScale.large, l10n.fontSizeLarge),
            ],
          ),
        ),
        _Labelled(
          label: l10n.pdfLanguageLabel,
          child: SegmentedChoice<String>(
            value: languageCode,
            onChanged: onLanguage,
            options: [
              ('en', l10n.languageEnglish),
              ('bn', l10n.languageBangla),
            ],
          ),
        ),
        _Labelled(
          label: l10n.pdfPageSizeLabel,
          child: SegmentedChoice<PdfPageSize>(
            value: pageSize,
            onChanged: onPageSize,
            options: [
              (PdfPageSize.a4, l10n.pdfPageSizeA4),
              (PdfPageSize.letter, l10n.pdfPageSizeLetter),
              (PdfPageSize.legal, l10n.pdfPageSizeLegal),
              (PdfPageSize.a5, l10n.pdfPageSizeA5),
            ],
          ),
        ),
      ],
    );
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            label,
            style: context.textStyles.labelLarge?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
