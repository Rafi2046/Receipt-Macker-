import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

/// Step title and a short explanation, left-aligned like the tour.
class StepIntro extends StatelessWidget {
  const StepIntro({required this.title, required this.body, super.key});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.textStyles.headlineSmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        Text(
          body,
          style: context.textStyles.bodyLarge?.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
