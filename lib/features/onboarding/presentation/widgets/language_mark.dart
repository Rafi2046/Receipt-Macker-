import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';

/// Decorative "অ A" in a soft circle: Bangla and English side by side.
/// Hidden from screen readers and fixed in size (it ignores the system font
/// scale), since the cards below carry the meaning.
class LanguageMark extends StatelessWidget {
  const LanguageMark({super.key});

  static const String _bangla = 'অ';
  static const String _latin = 'A';

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final glyph = context.textStyles.displaySmall?.copyWith(
      fontSize: AppSizes.languageGlyph,
      height: 1,
    );
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: AppSizes.languageMark,
          height: AppSizes.languageMark,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.primary.withValues(alpha: 0.06),
            border: Border.all(color: c.primary.withValues(alpha: 0.12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_bangla, style: glyph?.copyWith(color: c.primary)),
              Container(
                width: AppSizes.borderWidth,
                height: AppSizes.languageGlyph,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                color: c.border,
              ),
              Text(_latin, style: glyph?.copyWith(color: c.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}
