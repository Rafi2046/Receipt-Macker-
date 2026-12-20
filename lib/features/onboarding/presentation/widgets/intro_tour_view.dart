import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_durations.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import 'tour_page.dart';
import 'tour_page_data.dart';
import 'tour_progress.dart';
import 'tour_skip_button.dart';

/// Marketing slides shown once before language / business setup: artwork
/// edge to edge on top, calm text below, one accent-colored action.
class IntroTourView extends StatefulWidget {
  const IntroTourView({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  State<IntroTourView> createState() => _IntroTourViewState();
}

class _IntroTourViewState extends State<IntroTourView> {
  final _controller = PageController();
  var _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext(int pageCount) {
    if (_page >= pageCount - 1) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: AppDurations.slow,
      curve: Curves.easeOutCubic,
    );
  }

  List<TourPageData> _pages(BuildContext context) {
    final l10n = context.l10n;
    return [
      TourPageData(
        image: AppImages.onboardingWelcome,
        title: l10n.onboardingTourWelcomeTitle,
        body: l10n.onboardingTourWelcomeBody,
      ),
      TourPageData(
        image: AppImages.onboardingOffline,
        title: l10n.onboardingTourOfflineTitle,
        body: l10n.onboardingTourOfflineBody,
      ),
      TourPageData(
        image: AppImages.onboardingTemplates,
        title: l10n.onboardingTourTemplatesTitle,
        body: l10n.onboardingTourTemplatesBody,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages(context);
    final isLast = _page == pages.length - 1;
    final l10n = context.l10n;
    // The artwork is light at the top in both themes, so the status bar
    // icons stay dark over it.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: context.appColors.background,
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => TourPage(data: pages[i]),
                  ),
                ),
                _TourFooter(
                  count: pages.length,
                  index: _page,
                  label: isLast
                      ? l10n.onboardingTourGetStarted
                      : l10n.onboardingTourNext,
                  onPressed: () => _goNext(pages.length),
                ),
              ],
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: TourSkipButton(onPressed: widget.onFinished),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TourFooter extends StatelessWidget {
  const _TourFooter({
    required this.count,
    required this.index,
    required this.label,
    required this.onPressed,
  });

  final int count;
  final int index;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TourProgress(count: count, index: index),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: label, expand: true, onPressed: onPressed),
          ],
        ),
      ),
    );
  }
}
