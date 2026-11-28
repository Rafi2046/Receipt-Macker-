import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/extensions/failure_message_extension.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../../../core/widgets/layout/section_header.dart';
import '../../domain/models/shopping_list_item.dart';
import '../view_models/shopping_list_view_model.dart';
import '../view_models/shopping_list_view_state.dart';
import 'shopping_item_row.dart';
import 'shopping_item_sheet.dart';
import 'shopping_totals_card.dart';

/// The list screen's content: totals, items to buy, then bought ones.
/// Items are added from the screen's bottom bar.
class ShoppingListBody extends ConsumerWidget {
  const ShoppingListBody({
    required this.listId,
    required this.state,
    super.key,
  });

  final String listId;
  final ShoppingListViewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(shoppingListViewModelProvider(listId).notifier);
    final l10n = context.l10n;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final currency = state.list.currencyCode;

    Future<void> run(Future<Result<void>> call) async {
      if (await call case Err(:final failure) when context.mounted) {
        AppSnackbar.show(
          context,
          l10n.messageFor(failure),
          tone: AppSnackbarTone.error,
        );
      }
    }

    Future<void> edit(ShoppingListItem item) async {
      // Otherwise the add box gets focus back and the keyboard pops up
      // when the sheet closes.
      FocusManager.instance.primaryFocus?.unfocus();
      final edited = await ShoppingItemSheet.show(
        context,
        item: item,
        currencyCode: currency,
        onDelete: () => run(vm.deleteItem(item.id)),
      );
      if (edited != null) await run(vm.updateItem(edited));
    }

    Widget rows(List<ShoppingListItem> items, {required bool stepper}) =>
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              for (final item in items)
                ShoppingItemRow(
                  item: item,
                  currencyCode: currency,
                  onToggle: () => run(vm.toggle(item)),
                  onTap: () => edit(item),
                  onStep: stepper
                      ? ({required up}) => run(vm.stepQuantity(item, up: up))
                      : null,
                ),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.sm,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      children: [
        if (state.showsTotals) ...[
          ShoppingTotalsCard(totals: state.totals, currencyCode: currency),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (state.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Text(
              l10n.shoppingListNoItems,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
        if (state.toBuy.isNotEmpty) rows(state.toBuy, stepper: true),
        if (state.bought.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sectionGap),
          SectionHeader(
            title: l10n.shoppingListBoughtHeader(
              format.integer(state.bought.length),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          rows(state.bought, stepper: false),
        ],
      ],
    );
  }
}
