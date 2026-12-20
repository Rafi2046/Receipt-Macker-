import 'package:material_ui/material_ui.dart';

import '../../constants/app_radius.dart';
import '../../constants/app_spacing.dart';

/// Bordered surface (or borderless with [outlined] false). Tappable when
/// [onTap] is set.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.onTap,
    this.padding,
    this.color,
    this.borderColor,
    this.outlined = true,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;

  /// False drops the outline, for cards with ticket notches: an outline
  /// would run around the cut and spoil it. [borderColor] still wins.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      shape: switch ((borderColor, outlined)) {
        (final Color c, _) => RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: c),
        ),
        (null, false) => const RoundedRectangleBorder(
          borderRadius: AppRadius.card,
        ),
        _ => null,
      },
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
          child: child,
        ),
      ),
    );
  }
}
