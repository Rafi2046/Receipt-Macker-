import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import 'tour_progress.dart';

/// Thin segmented line (same as the tour) with a quiet "Step 2 of 3".
class StepProgress extends StatelessWidget {
  const StepProgress({required this.current, required this.total, super.key});

  /// 1-based.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.onboardingStep(current, total);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        children: [
          TourProgress(count: total, index: current - 1),
          const Spacer(),
          Text(
            label,
            style: context.textStyles.labelMedium?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
