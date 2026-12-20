import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';

/// Calm setup layout that matches the tour: one neutral background, a thin
/// progress line, the step title, the step content and the actions.
class OnboardingSetupFrame extends StatelessWidget {
  const OnboardingSetupFrame({
    required this.progress,
    required this.body,
    this.hero,
    this.bottomBar,
    super.key,
  });

  final Widget progress;

  /// Optional title block above the content.
  final Widget? hero;
  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.appColors.background,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  0,
                ),
                child: progress,
              ),
              // The title takes only what it needs (capped, so very large
              // fonts scroll); the content gets all the rest and the
              // actions stay at the bottom.
              if (hero case final hero?)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight:
                        constraints.maxHeight * AppSizes.setupTitleMaxFraction,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xxxl,
                      AppSpacing.xl,
                      AppSpacing.lg,
                    ),
                    child: hero,
                  ),
                ),
              Expanded(child: body),
              ?bottomBar,
            ],
          ),
        ),
      ),
    );
  }
}
