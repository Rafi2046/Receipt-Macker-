import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_sizes.dart';
import '../../utils/extensions/l10n_extension.dart';

/// Round gold crown that marks a Pro (premium) design. A white ring keeps it
/// clear on any thumbnail; screen readers hear "Pro".
class PremiumCrownBadge extends StatelessWidget {
  const PremiumCrownBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: context.l10n.templateProBadge,
      excludeSemantics: true,
      child: Container(
        width: AppSizes.premiumBadge,
        height: AppSizes.premiumBadge,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          // Gold is the Pro color app-wide (paywall tag, banners).
          color: colors.warning,
          border: Border.all(color: colors.surface, width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.22),
              blurRadius: AppSizes.pageShadowBlur,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          AppIcons.proBadge,
          size: AppSizes.premiumBadgeIcon,
          // Dark ink on gold in both themes, like the paywall tag.
          color: colors.panel,
        ),
      ),
    );
  }
}
