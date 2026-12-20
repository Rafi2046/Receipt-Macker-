import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/extensions/l10n_extension.dart';
import '../../core/widgets/display/icon_badge.dart';
import '../../core/widgets/layout/app_card.dart';
import '../../features/clients/clients.dart';
import '../../features/shopping_lists/presentation/view_models/shopping_list_creator.dart';
import '../../features/shopping_lists/presentation/widgets/shopping_list_launcher.dart';
import '../router/route_names.dart';
import '../theme/app_colors.dart';

/// What the dock's create button makes: an invoice, an estimate, a client
/// or a shopping list.
abstract final class CreateChoiceSheet {
  static Future<void> show(BuildContext context) async {
    final route = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.xxl),
        ),
      ),
      builder: (_) => const _Body(),
    );
    if (route == null || !context.mounted) return;
    if (route == RouteNames.clientNew) {
      // A new client may hit the free limit first.
      return ClientLauncher.startNew(context);
    }
    if (route == RouteNames.shoppingLists) {
      // A new list asks for a name and may hit the free limit first.
      final creator = ProviderScope.containerOf(
        context,
        listen: false,
      ).read(shoppingListCreatorProvider.notifier);
      return ShoppingListLauncher.startNew(context, creator);
    }
    await context.pushNamed(route);
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.createChooseTitle,
            style: context.textStyles.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          _Choice(
            icon: AppIcons.invoice,
            tone: colors.primary,
            title: l10n.invoiceNewTitle,
            hint: l10n.createInvoiceHint,
            route: RouteNames.invoiceNew,
          ),
          _Choice(
            icon: AppIcons.quote,
            tone: colors.info,
            title: l10n.quoteNewTitle,
            hint: l10n.createEstimateHint,
            route: RouteNames.quoteNew,
          ),
          _Choice(
            icon: AppIcons.client,
            tone: colors.warning,
            title: l10n.clientNewTitle,
            hint: l10n.createClientHint,
            route: RouteNames.clientNew,
          ),
          _Choice(
            icon: AppIcons.shoppingList,
            tone: colors.success,
            title: l10n.shoppingListNew,
            hint: l10n.shoppingListCreateHint,
            route: RouteNames.shoppingLists,
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.tone,
    required this.title,
    required this.hint,
    required this.route,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String hint;
  final String route;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      onTap: () => Navigator.of(context).pop(route),
      child: Row(
        children: [
          IconBadge(icon: icon, color: tone),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  hint,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(AppIcons.chevronRight, color: colors.textSecondary),
        ],
      ),
    );
  }
}
