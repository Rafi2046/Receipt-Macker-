import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/display/amount_text.dart';
import '../../../../core/widgets/display/icon_badge.dart';
import '../../domain/models/payment.dart';
import '../payment_method_label.dart';

enum _Action { edit, delete }

/// One recorded payment: a green check, amount, date and method, a
/// Receipt button, and Edit / Delete behind a menu.
class PaymentTile extends StatelessWidget {
  const PaymentTile({
    required this.payment,
    required this.currencyCode,
    required this.onEdit,
    required this.onDelete,
    required this.onReceipt,
    super.key,
  });

  final Payment payment;
  final String currencyCode;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final secondary = context.textStyles.bodySmall?.copyWith(
      color: colors.textSecondary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          IconBadge(icon: AppIcons.check, color: colors.success),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AmountText(
                  minor: payment.amountMinor,
                  currencyCode: currencyCode,
                ),
                Text(format.calendarDate(payment.paidOn), style: secondary),
                Text(payment.method.label(l10n), style: secondary),
              ],
            ),
          ),
          _ReceiptPill(label: l10n.openReceipt, onTap: onReceipt),
          PopupMenuButton<_Action>(
            tooltip: l10n.moreActions,
            icon: Icon(AppIcons.moreVert, color: colors.textSecondary),
            onSelected: (a) => a == _Action.edit ? onEdit() : onDelete(),
            itemBuilder: (_) => [
              PopupMenuItem(value: _Action.edit, child: Text(l10n.edit)),
              PopupMenuItem(value: _Action.delete, child: Text(l10n.delete)),
            ],
          ),
        ],
      ),
    );
  }
}

/// A compact tinted "Receipt" pill. The visible pill is small, but the tap
/// area stays at least [AppSizes.minTapTarget] tall.
class _ReceiptPill extends StatelessWidget {
  const _ReceiptPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chip,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primarySoft,
                borderRadius: AppRadius.chip,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(
                      AppIcons.receipt,
                      size: AppSizes.iconSm,
                      color: colors.onPrimarySoft,
                    ),
                    Text(
                      label,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: colors.onPrimarySoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
