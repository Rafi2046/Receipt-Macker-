import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/backup/presentation/views/backup_view.dart';
import '../../features/business_profile/presentation/views/business_profile_view.dart';
import '../../features/clients/presentation/views/client_detail_view.dart';
import '../../features/clients/presentation/views/client_editor_view.dart';
import '../../features/clients/presentation/views/client_list_view.dart';
import '../../features/dashboard/presentation/views/home_view.dart';
import '../../features/debug/presentation/views/design_directions_view.dart';
import '../../features/debug/presentation/views/theme_preview_view.dart';
import '../../features/debug/presentation/views/widget_gallery_view.dart';
import '../../features/items/presentation/views/item_editor_view.dart';
import '../../features/items/presentation/views/item_list_view.dart';
import '../../features/onboarding/presentation/views/onboarding_view.dart';
import '../../features/onboarding/providers.dart';
import '../../features/paywall/presentation/views/paywall_view.dart';
import '../../features/paywall/presentation/views/pro_welcome_view.dart';
import '../../features/settings/presentation/views/privacy_policy_view.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../../features/settings/presentation/views/support_view.dart';
import '../../features/settings/presentation/views/terms_view.dart';
import '../../features/shopping_lists/presentation/views/shopping_list_view.dart';
import '../../features/shopping_lists/presentation/views/shopping_lists_view.dart';
import '../shell/app_shell.dart';
import 'invoice_routes.dart';
import 'quote_routes.dart';
import 'route_names.dart';

part 'app_router.g.dart';

/// Until onboarding is complete every location redirects to it; afterwards
/// onboarding redirects home. The router itself is built once.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final onboarded = ValueNotifier<bool>(ref.read(onboardingStatusProvider));
  ref
    ..listen(onboardingStatusProvider, (_, next) => onboarded.value = next)
    ..onDispose(onboarded.dispose);
  return GoRouter(
    initialLocation: RouteNames.homePath,
    refreshListenable: onboarded,
    redirect: (_, state) {
      final atOnboarding = state.matchedLocation == RouteNames.onboardingPath;
      if (!onboarded.value && !atOnboarding) return RouteNames.onboardingPath;
      if (onboarded.value && atOnboarding) return RouteNames.homePath;
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) =>
            AppShell(shell: shell, path: state.uri.path),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.home,
                path: RouteNames.homePath,
                builder: (_, _) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(routes: [invoiceRoutes]),
          StatefulShellBranch(routes: [quoteRoutes]),
          StatefulShellBranch(routes: [_clientRoutes]),
        ],
      ),
      GoRoute(
        name: RouteNames.onboarding,
        path: RouteNames.onboardingPath,
        builder: (_, _) => const OnboardingView(),
      ),
      GoRoute(
        name: RouteNames.businessProfile,
        path: RouteNames.businessProfilePath,
        builder: (_, _) => const BusinessProfileView(),
      ),
      GoRoute(
        name: RouteNames.backup,
        path: RouteNames.backupPath,
        builder: (_, _) => const BackupView(),
      ),
      GoRoute(
        name: RouteNames.paywall,
        path: RouteNames.paywallPath,
        builder: (_, _) => const PaywallView(),
      ),
      GoRoute(
        name: RouteNames.proWelcome,
        path: RouteNames.proWelcomePath,
        builder: (_, _) => const ProWelcomeView(),
      ),
      GoRoute(
        name: RouteNames.privacy,
        path: RouteNames.privacyPath,
        builder: (_, _) => const PrivacyPolicyView(),
      ),
      GoRoute(
        name: RouteNames.support,
        path: RouteNames.supportPath,
        builder: (_, _) => const SupportView(),
      ),
      GoRoute(
        name: RouteNames.terms,
        path: RouteNames.termsPath,
        builder: (_, _) => const TermsView(),
      ),
      GoRoute(
        name: RouteNames.settings,
        path: RouteNames.settingsPath,
        builder: (_, _) => const SettingsView(),
      ),
      _itemRoutes,
      _shoppingListRoutes,
      if (kDebugMode) ..._debugRoutes,
    ],
  );
}

// "new" is listed before ":id" so it never matches as an id.
final GoRoute _clientRoutes = GoRoute(
  name: RouteNames.clients,
  path: RouteNames.clientsPath,
  builder: (_, _) => const ClientListView(),
  routes: [
    GoRoute(
      name: RouteNames.clientNew,
      path: RouteNames.clientNewPath,
      builder: (_, _) => const ClientEditorView(),
    ),
    GoRoute(
      name: RouteNames.clientDetail,
      path: RouteNames.clientDetailPath,
      builder: (_, state) => ClientDetailView(
        clientId: state.pathParameters[RouteNames.idParam] ?? '',
      ),
      routes: [
        GoRoute(
          name: RouteNames.clientEdit,
          path: RouteNames.clientEditPath,
          builder: (_, state) => ClientEditorView(
            clientId: state.pathParameters[RouteNames.idParam],
          ),
        ),
      ],
    ),
  ],
);

final GoRoute _itemRoutes = GoRoute(
  name: RouteNames.items,
  path: RouteNames.itemsPath,
  builder: (_, _) => const ItemListView(),
  routes: [
    GoRoute(
      name: RouteNames.itemNew,
      path: RouteNames.itemNewPath,
      builder: (_, _) => const ItemEditorView(),
    ),
    GoRoute(
      name: RouteNames.itemEdit,
      path: RouteNames.itemEditPath,
      builder: (_, state) =>
          ItemEditorView(itemId: state.pathParameters[RouteNames.idParam]),
    ),
  ],
);

final GoRoute _shoppingListRoutes = GoRoute(
  name: RouteNames.shoppingLists,
  path: RouteNames.shoppingListsPath,
  builder: (_, _) => const ShoppingListsView(),
  routes: [
    GoRoute(
      name: RouteNames.shoppingList,
      path: RouteNames.shoppingListPath,
      builder: (_, state) => ShoppingListView(
        listId: state.pathParameters[RouteNames.idParam] ?? '',
      ),
    ),
  ],
);

final List<GoRoute> _debugRoutes = [
  GoRoute(
    name: RouteNames.themePreview,
    path: RouteNames.themePreviewPath,
    builder: (_, _) => const ThemePreviewView(),
  ),
  GoRoute(
    name: RouteNames.widgetGallery,
    path: RouteNames.widgetGalleryPath,
    builder: (_, _) => const WidgetGalleryView(),
  ),
  GoRoute(
    name: RouteNames.designDirections,
    path: RouteNames.designDirectionsPath,
    builder: (_, _) => const DesignDirectionsView(),
  ),
];
