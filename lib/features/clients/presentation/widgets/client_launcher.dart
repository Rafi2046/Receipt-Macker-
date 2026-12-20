import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/purchases/free_plan.dart';
import '../../../../core/services/purchases/purchase_providers.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/feedback/confirm_dialog.dart';
import '../../providers.dart';
import '../view_models/client_list_view_model.dart';

/// Opens the new-client form, or the Pro offer when a free account has
/// reached its client limit. Used by the Clients list and the dock's
/// create sheet, so the limit applies wherever a client is added.
abstract final class ClientLauncher {
  static Future<void> startNew(BuildContext context) async {
    final container = ProviderScope.containerOf(context, listen: false);
    // The list on screen already knows the count unless it is filtered.
    final shown = container.read(clientListViewModelProvider).asData?.value;
    final count = shown != null && !shown.isSearching
        ? shown.clients.length
        : (await container.read(clientRepositoryProvider).watchAll().first)
              .length;
    if (!context.mounted) return;
    final allowed = FreePlan.canAddClient(
      isPro: container.read(proStatusProvider),
      count: count,
    );
    if (!allowed) {
      final l10n = context.l10n;
      final confirmed = await ConfirmDialog.show(
        context,
        title: l10n.clientLimitReachedTitle,
        message: l10n.clientLimitReachedMessage(AppConstants.freeClientLimit),
        confirmLabel: l10n.upgradeToPro,
      );
      if (confirmed && context.mounted) {
        await context.pushNamed(RouteNames.paywall);
      }
      return;
    }
    await context.pushNamed(RouteNames.clientNew);
  }
}
