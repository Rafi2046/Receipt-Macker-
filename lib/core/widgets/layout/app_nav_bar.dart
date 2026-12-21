import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_opacity.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_spacing.dart';
import 'cradle_dock_painter.dart';
import 'nav_bar_create_button.dart';
import 'nav_bar_tab.dart';

/// Floating pill dock: two tabs, the create button in a raised round
/// cradle in the middle, two tabs. Only the dock itself takes layout space
/// ([reservedHeight]); the cradle and button rise over the page above it
/// ([overlap]), so the page shows on both sides of the button. The selected tab gets a colored
/// circle that animates in.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    required this.index,
    required this.labels,
    required this.createLabel,
    required this.onSelected,
    required this.onCreate,
    super.key,
  }) : assert(labels.length == 4, 'The dock has exactly four tabs.');

  final int index;
  final List<String> labels;
  final String createLabel;
  final ValueChanged<int> onSelected;
  final VoidCallback onCreate;

  static const _icons = [
    AppIcons.dashboard,
    AppIcons.invoice,
    AppIcons.quote,
    AppIcons.clients,
  ];

  /// The cradle leaves a small ring of dock around the create button.
  static const double _cradleRadius =
      AppSizes.navCreateSize / 2 + AppSpacing.sm;

  /// How far the button and cradle rise above the dock, over the page.
  static const double overlap = AppSizes.navCreateSize / 2;

  /// Height the page must leave free at the bottom for the dock.
  static double reservedHeight(BuildContext context) =>
      AppSizes.navDockHeight +
      AppSpacing.md +
      MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget tab(int i) => Expanded(
      child: NavBarTab(
        icon: _icons[i],
        label: labels[i],
        selected: index == i,
        onTap: () => onSelected(i),
      ),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          0,
          AppSpacing.pagePadding,
          AppSpacing.md,
        ),
        child: SizedBox(
          height: AppSizes.navDockHeight + AppSizes.navCreateSize / 2,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: AppSizes.navCreateSize / 2,
                child: CustomPaint(
                  painter: CradleDockPainter(
                    color: colors.surface,
                    borderColor: colors.border,
                    shadowColor: colors.shadowOf(AppOpacity.shadow * 3),
                    cradleRadius: _cradleRadius,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        tab(0),
                        tab(1),
                        const SizedBox(width: _cradleRadius * 2),
                        tab(2),
                        tab(3),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: NavBarCreateButton(
                  tooltip: createLabel,
                  onPressed: onCreate,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
