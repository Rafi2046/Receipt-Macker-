import 'package:material_ui/material_ui.dart';

import '../../constants/app_icons.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_spacing.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../feedback/app_refresh.dart';
import '../feedback/empty_state.dart';
import '../inputs/app_search_field.dart';
import 'app_divider.dart';

/// List screen body: a search box over the rows, a "no matches" message
/// while searching, and [empty] (with a first action) when nothing is saved.
class SearchableList extends StatelessWidget {
  const SearchableList({
    required this.searchHint,
    required this.query,
    required this.onSearch,
    required this.isEmpty,
    required this.empty,
    required this.itemCount,
    required this.itemBuilder,
    this.cards = false,
    this.header,
    this.onRefresh,
    this.showSearch = true,
    super.key,
  });

  final String searchHint;
  final String query;
  final ValueChanged<String> onSearch;

  /// Nothing saved at all; shows [empty] without a search box.
  final bool isEmpty;
  final Widget empty;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Optional header placed between search and the list (e.g. filter chips).
  final Widget? header;

  /// Rows are cards: inset to the page margin with gaps between them
  /// instead of full-width rows with dividers.
  final bool cards;

  /// Reloads the list when the user pulls down; null disables the pull.
  final Future<void> Function()? onRefresh;

  /// When false, the AppBar owns search (e.g. [AppBarVariant.search]).
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    if (isEmpty) return empty;
    return Column(
      children: [
        if (showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              AppSpacing.sm,
            ),
            child: AppSearchField(
              hint: searchHint,
              initialValue: query,
              onChanged: onSearch,
            ),
          ),
        ?header,
        Expanded(child: _refreshable(_list())),
      ],
    );
  }

  Widget _refreshable(Widget list) {
    final refresh = onRefresh;
    return refresh == null ? list : AppRefresh(onRefresh: refresh, child: list);
  }

  /// The rows, or "no matches" kept scrollable so it can still be pulled.
  Widget _list() {
    if (itemCount == 0) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: _NoMatches(query: query.trim()),
          ),
        ),
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        cards ? AppSpacing.pagePadding : 0,
        cards ? AppSpacing.xs : 0,
        cards ? AppSpacing.pagePadding : 0,
        AppSizes.fabClearance,
      ),
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      separatorBuilder: (_, _) => cards
          ? const SizedBox(height: AppSpacing.sm)
          : const AppDivider(
              spacing: AppSpacing.xxs,
              indent: AppSpacing.pagePadding,
            ),
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      icon: AppIcons.search,
      title: l10n.searchNoResultsTitle,
      message: l10n.searchNoResultsBody(query),
    );
  }
}
