import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';

/// Edge-to-edge tour artwork that fades softly into the page background,
/// so the slide reads as one surface instead of a card on a colored page.
class TourImage extends StatelessWidget {
  const TourImage({required this.path, super.key});

  final String path;

  @override
  Widget build(BuildContext context) {
    final background = context.appColors.background;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(path, fit: BoxFit.cover),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: AppSizes.tourImageFade,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [background.withValues(alpha: 0), background],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
