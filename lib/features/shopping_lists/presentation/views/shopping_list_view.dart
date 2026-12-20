import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/extensions/failure_message_extension.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/feedback/confirm_dialog.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/feedback/form_skeleton.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../view_models/shopping_list_view_model.dart';
import '../view_models/shopping_list_view_state.dart';
import '../widgets/shopping_add_bar.dart';
import '../widgets/shopping_list_action.dart';
import '../widgets/shopping_list_body.dart';
import '../widgets/shopping_list_menu.dart';
import '../widgets/shopping_list_name_sheet.dart';

/// One shopping list: items to buy, then bought ones, with an add bar
/// pinned above the keyboard.
class ShoppingListView extends ConsumerWidget {
  const ShoppingListView({required this.listId, super.key});

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shoppingListViewModelProvider(listId);
    final async = ref.watch(provider);
    final state = async.asData?.value;
    return AppScaffold(
      title: state?.list.name ?? '',
      actions: [
        if (state != null)
          ShoppingListMenu(
            hasBought: state.bought.isNotEmpty,
            onSelected: (a) => _onAction(context, ref, state, a),
          ),
      ],
      bottomBarAboveKeyboard: true,
      bottomBar: state == null
          ? null
          : ShoppingAddBar(
              listId: listId,
              onAdd: (name) => _add(context, ref, name),
            ),
      body: async.when(
        data: (s) => s == null
            ? const ErrorView.fromError(NotFoundFailure())
            : ShoppingListBody(listId: listId, state: s),
        loading: () => const FormSkeleton(),
        error: (e, _) =>
            ErrorView.fromError(e, onRetry: () => ref.invalidate(provider)),
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref, String name) async {
    final result = await ref
        .read(shoppingListViewModelProvider(listId).notifier)
        .addItem(name);
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      AppSnackbar.show(
        context,
        context.l10n.messageFor(failure),
        tone: AppSnackbarTone.error,
      );
    }
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    ShoppingListViewState state,
    ShoppingListAction action,
  ) async {
    final vm = ref.read(shoppingListViewModelProvider(listId).notifier);
    final l10n = context.l10n;
    final Future<Result<void>?> pending = switch (action) {
      ShoppingListAction.rename => _rename(context, vm, state),
      ShoppingListAction.uncheckAll => vm.uncheckAll(),
      ShoppingListAction.clearBought => vm.clearBought(),
      ShoppingListAction.delete => _delete(context, vm),
    };
    final result = await pending;
    if (!context.mounted || result == null) return;
    if (action == ShoppingListAction.delete && result.isOk) {
      context.pop();
      return;
    }
    if (result case Err(:final failure)) {
      AppSnackbar.show(
        context,
        l10n.messageFor(failure),
        tone: AppSnackbarTone.error,
      );
    }
  }

  /// Null when the user cancels.
  Future<Result<void>?> _rename(
    BuildContext context,
    ShoppingListViewModel vm,
    ShoppingListViewState state,
  ) async {
    final name = await ShoppingListNameSheet.show(
      context,
      title: context.l10n.shoppingListRename,
      initialName: state.list.name,
    );
    return name == null ? null : vm.rename(name);
  }

  /// Null when the user cancels.
  Future<Result<void>?> _delete(
    BuildContext context,
    ShoppingListViewModel vm,
  ) async {
    final l10n = context.l10n;
    final sure = await ConfirmDialog.show(
      context,
      title: l10n.shoppingListDeleteTitle,
      message: l10n.shoppingListDeleteMessage,
      confirmLabel: l10n.delete,
      destructive: true,
    );
    return sure ? vm.deleteList() : null;
  }
}
