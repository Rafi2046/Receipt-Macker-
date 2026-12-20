import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../view_models/onboarding_state.dart';

/// Back (quiet, after step 1) and the main action on one line.
class OnboardingNavBar extends StatelessWidget {
  const OnboardingNavBar({
    required this.state,
    required this.hasImages,
    required this.onBack,
    required this.onNext,
    super.key,
  });

  final OnboardingState state;

  /// On the last step the forward label is "Skip for now" until a logo or
  /// signature is added.
  final bool hasImages;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = state.isFinishing;
    final skipLast = state.isLast && !hasImages;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Row(
          children: [
            if (!state.isFirst) ...[
              AppButton(
                label: l10n.back,
                variant: AppButtonVariant.text,
                onPressed: busy ? null : onBack,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Expanded(
              child: AppButton(
                label: state.isLast
                    ? (skipLast ? l10n.skipForNow : l10n.finishSetup)
                    : l10n.next,
                icon: state.isLast && !skipLast ? AppIcons.check : null,
                expand: true,
                isLoading: busy,
                variant: skipLast
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                onPressed: onNext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
