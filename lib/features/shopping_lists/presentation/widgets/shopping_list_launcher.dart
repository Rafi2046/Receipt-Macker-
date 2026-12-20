import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/extensions/failure_message_extension.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/feedback/confirm_dialog.dart';
import '../view_models/shopping_list_creator.dart';
import 'shopping_list_name_sheet.dart';

/// The one way to start a list, from the lists screen or the create
/// sheet: free-plan check, name, save, then open the new list. Pass
/// `ref.read(shoppingListCreatorProvider.notifier)`.
abstract final class ShoppingListLauncher {
  static Future<void> startNew(
    BuildContext context,
    ShoppingListCreator creator,
  ) async {
    final l10n = context.l10n;
    if (!await creator.canCreate()) {
      if (context.mounted) await _offerPro(context);
      return;
    }
    if (!context.mounted) return;
    final name = await ShoppingListNameSheet.show(
      context,
      title: l10n.shoppingListNew,
      initialName: l10n.shoppingListDefaultName,
    );
    if (name == null || !context.mounted) return;
    final result = await creator.create(name);
    if (!context.mounted) return;
    switch (result) {
      case Ok(:final value):
        await context.pushNamed(
          RouteNames.shoppingList,
          pathParameters: {RouteNames.idParam: value.id},
        );
      case Err(:final failure):
        AppSnackbar.show(
          context,
          l10n.messageFor(failure),
          tone: AppSnackbarTone.error,
        );
    }
  }

  static Future<void> _offerPro(BuildContext context) async {
    final l10n = context.l10n;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final upgrade = await ConfirmDialog.show(
      context,
      title: l10n.shoppingListLimitTitle,
      message: l10n.shoppingListLimitMessage(
        format.integer(AppConstants.freeShoppingListLimit),
      ),
      confirmLabel: l10n.upgradeToPro,
    );
    if (upgrade && context.mounted) {
      await context.pushNamed(RouteNames.paywall);
    }
  }
}
