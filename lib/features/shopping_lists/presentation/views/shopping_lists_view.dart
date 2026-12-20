import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/buttons/app_fab.dart';
import '../../../../core/widgets/feedback/empty_state.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/feedback/list_skeleton.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../../domain/models/shopping_list_summary.dart';
import '../view_models/shopping_list_creator.dart';
import '../view_models/shopping_lists_view_model.dart';
import '../widgets/shopping_list_card.dart';
import '../widgets/shopping_list_launcher.dart';

/// All shopping lists. Tap one to open it; + starts a new one.
class ShoppingListsView extends ConsumerWidget {
  const ShoppingListsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lists = ref.watch(shoppingListsViewModelProvider);
    final hasLists = lists.asData?.value.isNotEmpty ?? false;
    void startNew() => ShoppingListLauncher.startNew(
      context,
      ref.read(shoppingListCreatorProvider.notifier),
    );
    return AppScaffold(
      title: l10n.shoppingListsTitle,
      floatingActionButton: hasLists
          ? AppFab(label: l10n.shoppingListNew, onPressed: startNew)
          : null,
      body: lists.when(
        data: (summaries) => summaries.isEmpty
            ? EmptyState(
                icon: AppIcons.shoppingList,
                title: l10n.shoppingListsEmptyTitle,
                message: l10n.shoppingListsEmptyBody,
                actionLabel: l10n.shoppingListsEmptyAction,
                onAction: startNew,
              )
            : _Lists(summaries: summaries),
        loading: () =>
            const ListSkeleton(showSearch: false, showFilters: false),
        error: (e, _) => ErrorView.fromError(
          e,
          onRetry: () => ref.invalidate(shoppingListsViewModelProvider),
        ),
      ),
    );
  }
}

class _Lists extends StatelessWidget {
  const _Lists({required this.summaries});

  final List<ShoppingListSummary> summaries;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.sm,
        AppSpacing.pagePadding,
        AppSizes.fabClearance,
      ),
      itemCount: summaries.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, i) {
        final summary = summaries[i];
        return ShoppingListCard(
          summary: summary,
          onTap: () => context.pushNamed(
            RouteNames.shoppingList,
            pathParameters: {RouteNames.idParam: summary.id},
          ),
        );
      },
    );
  }
}
