import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import 'tour_image.dart';
import 'tour_page_data.dart';

/// One tour slide: a left-aligned title and body sit right above the
/// footer and the artwork fills all the space above them, so there is no
/// empty gap on any screen size or language. Very large fonts scroll.
class TourPage extends StatelessWidget {
  const TourPage({required this.data, super.key});

  final TourPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: TourImage(path: data.image)),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * AppSizes.tourTextMaxFraction,
            ),
            child: _TourText(data: data),
          ),
        ],
      ),
    );
  }
}

class _TourText extends StatelessWidget {
  const _TourText({required this.data});

  final TourPageData data;

  @override
  Widget build(BuildContext context) {
    final styles = context.textStyles;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.sm,
        AppSpacing.xxl,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.title,
            style: styles.headlineSmall?.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.body,
            style: styles.bodyLarge?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
