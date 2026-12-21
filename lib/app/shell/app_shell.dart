import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/ads/list_ad_banner.dart';
import '../../core/utils/extensions/l10n_extension.dart';
import '../../core/widgets/feedback/confirm_dialog.dart';
import '../../core/widgets/layout/app_nav_bar.dart';
import '../router/route_names.dart';
import 'create_choice_sheet.dart';

/// The four tabs that stay on screen: Home, Invoices, Estimates, Clients,
/// with the create button between them. Nested screens cover the bar.
///
/// Android back: pop nested routes, else jump to Home, else confirm exit.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, required this.path, super.key});

  final StatefulNavigationShell shell;

  /// Current location. The tab bar shows only on the tab roots.
  final String path;

  static bool showsTabBar(String path) =>
      path == RouteNames.homePath ||
      path == RouteNames.invoicesPath ||
      path == RouteNames.quotesPath ||
      path == RouteNames.clientsPath;

  Future<void> _onBack(BuildContext context) async {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
      return;
    }
    if (shell.currentIndex != 0) {
      shell.goBranch(0);
      return;
    }
    final l10n = context.l10n;
    final shouldExit = await ConfirmDialog.show(
      context,
      title: l10n.exitAppTitle,
      message: l10n.exitAppMessage,
      confirmLabel: l10n.exitAppConfirm,
      destructive: true,
    );
    if (shouldExit) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = showsTabBar(path);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onBack(context);
      },
      child: Scaffold(
        // Pages show their own snackbars. Without this messenger the shell
        // scaffold would draw them over a Save bar.
        // The page runs down to the dock; the create button and its
        // cradle rise over the page, which shows on both sides of them.
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(
                bottom: tabs ? AppNavBar.reservedHeight(context) : 0,
              ),
              child: Column(
                children: [
                  Expanded(
                    // The dock already keeps clear of the system bar, so
                    // pages must not add that space again above it.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: tabs,
                      child: ScaffoldMessenger(child: shell),
                    ),
                  ),
                  if (path == RouteNames.invoicesPath ||
                      path == RouteNames.quotesPath)
                    ListAdBanner(bottomGap: tabs ? AppNavBar.overlap : 0),
                ],
              ),
            ),
            if (tabs)
              Align(
                alignment: Alignment.bottomCenter,
                child: AppNavBar(
                  index: shell.currentIndex,
                  labels: [
                    l10n.navHome,
                    l10n.invoicesTitle,
                    l10n.quotesTitle,
                    l10n.clientsTitle,
                  ],
                  createLabel: l10n.createChooseTitle,
                  onSelected: (index) => shell.goBranch(
                    index,
                    initialLocation: index == shell.currentIndex,
                  ),
                  onCreate: () => CreateChoiceSheet.show(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
