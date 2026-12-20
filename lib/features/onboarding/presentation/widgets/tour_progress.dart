import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';

/// Thin segmented line showing which tour slide is open. Slides already
/// seen stay filled, so it reads as progress rather than dots.
class TourProgress extends StatelessWidget {
  const TourProgress({required this.count, required this.index, super.key});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          AnimatedContainer(
            duration: AppDurations.medium,
            curve: Curves.easeOutCubic,
            width: i == index
                ? AppSizes.tourProgressSegment * 2
                : AppSizes.tourProgressSegment,
            height: AppSizes.progressBar,
            decoration: BoxDecoration(
              color: i <= index ? colors.primary : colors.border,
              borderRadius: AppRadius.chip,
            ),
          ),
        ],
      ],
    );
  }
}
