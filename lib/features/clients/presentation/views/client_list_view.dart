import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_bar_variant.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/services/ads/list_ad_banner.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/feedback/empty_state.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/feedback/list_skeleton.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../../../../core/widgets/layout/searchable_list.dart';
import '../view_models/client_list_state.dart';
import '../view_models/client_list_view_model.dart';
import '../widgets/client_launcher.dart';
import '../widgets/client_list_tile.dart';

/// All clients, searchable. Tap a client to edit it.
class ClientListView extends ConsumerWidget {
  const ClientListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final clients = ref.watch(clientListViewModelProvider);
    final state = clients.asData?.value;
    final showSearch = state != null && !state.isEmpty;
    return AppScaffold(
      // A list screen: the one place a banner ad may show (CLAUDE §9.2).
      bottomBar: const ListAdBanner(),
      title: l10n.clientsTitle,
      variant: AppBarVariant.search,
      searchHint: l10n.clientsSearchHint,
      searchQuery: state?.query ?? '',
      onSearch: showSearch
          ? ref.read(clientListViewModelProvider.notifier).search
          : null,
      // Adding a client lives in the dock's create sheet, like everything
      // else; the empty state below offers it directly too.
      // Keep the list on screen while a new search runs.
      body: clients.when(
        skipLoadingOnReload: true,
        data: (listState) => _ClientList(state: listState),
        loading: () =>
            const ListSkeleton(showSearch: false, showFilters: false),
        error: (e, _) => ErrorView.fromError(
          e,
          onRetry: () => ref.invalidate(clientListViewModelProvider),
        ),
      ),
    );
  }
}

class _ClientList extends ConsumerWidget {
  const _ClientList({required this.state});

  final ClientListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SearchableList(
      searchHint: l10n.clientsSearchHint,
      query: state.query,
      onSearch: ref.read(clientListViewModelProvider.notifier).search,
      showSearch: false,
      onRefresh: () async {
        ref.invalidate(clientListViewModelProvider);
        await ref.read(clientListViewModelProvider.future);
      },
      isEmpty: state.isEmpty,
      empty: EmptyState(
        icon: AppIcons.client,
        title: l10n.clientsEmptyTitle,
        message: l10n.clientsEmptyBody,
        actionLabel: l10n.clientsEmptyAction,
        onAction: () => ClientLauncher.startNew(context),
      ),
      cards: true,
      itemCount: state.clients.length,
      itemBuilder: (context, i) {
        final client = state.clients[i];
        return ClientListTile(
          client: client,
          onTap: () => context.pushNamed(
            RouteNames.clientDetail,
            pathParameters: {RouteNames.idParam: client.id},
          ),
        );
      },
    );
  }
}
