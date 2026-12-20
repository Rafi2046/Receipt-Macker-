import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_icons.dart';
import '../../constants/app_sizes.dart';
import '../../constants/app_spacing.dart';
import '../../utils/extensions/l10n_extension.dart';
import '../buttons/app_button.dart';
import '../display/amount_text.dart';

/// One round quick action under the buttons (Print, Image, Edit…).
class DocumentPreviewAction {
  const DocumentPreviewAction({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// Null while the PDF is not ready (shown disabled).
  final VoidCallback? onTap;
}

/// The panel under any document's PDF preview (invoice, receipt,
/// estimate): a date line with an optional status, the amount, who it is
/// for, Save PDF and Send, then quick actions. One look for every document.
class DocumentPreviewPanel extends StatelessWidget {
  const DocumentPreviewPanel({
    required this.sendLabel,
    required this.ready,
    required this.onSave,
    required this.onSend,
    required this.actions,
    this.headline,
    this.trailing,
    this.amountMinor,
    this.currencyCode,
    this.party,
    super.key,
  });

  /// e.g. "Due on Dec 6, 2026" or "Paid on Nov 29, 2026".
  final String? headline;

  /// Right of the headline, e.g. the status chip.
  final Widget? trailing;
  final int? amountMinor;
  final String? currencyCode;

  /// The client's name, or "No client".
  final String? party;
  final String sendLabel;

  /// The PDF is made, so it can be sent or saved.
  final bool ready;
  final VoidCallback onSave;
  final VoidCallback onSend;
  final List<DocumentPreviewAction> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.xxl),
        ),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.lg,
            AppSpacing.pagePadding,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              _Summary(panel: this),
              const SizedBox(height: AppSpacing.xs),
              _Buttons(panel: this),
              Row(
                children: [
                  for (final a in actions)
                    _Action(icon: a.icon, label: a.label, onTap: a.onTap),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.panel});

  final DocumentPreviewPanel panel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final headline = panel.headline;
    final amount = panel.amountMinor;
    final currency = panel.currencyCode;
    final party = panel.party;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        if (headline != null || panel.trailing != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  headline ?? '',
                  style: context.textStyles.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              ?panel.trailing,
            ],
          ),
        if (amount != null && currency != null)
          AmountText(
            minor: amount,
            currencyCode: currency,
            size: AmountTextSize.lg,
          ),
        if (party != null)
          Text(
            party,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.panel});

  final DocumentPreviewPanel panel;

  @override
  Widget build(BuildContext context) {
    final ready = panel.ready;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        // Keep a copy on this phone (Downloads or any folder).
        Expanded(
          flex: 2,
          child: AppButton(
            label: context.l10n.previewSavePdf,
            icon: AppIcons.download,
            variant: AppButtonVariant.tonal,
            expand: true,
            onPressed: ready ? panel.onSave : null,
          ),
        ),
        Expanded(
          flex: 3,
          child: AppButton(
            label: panel.sendLabel,
            icon: AppIcons.send,
            expand: true,
            onPressed: ready ? panel.onSend : null,
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = onTap != null ? colors.textPrimary : colors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.md)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              Container(
                width: AppSizes.minTapTarget,
                height: AppSizes.minTapTarget,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surfaceAlt,
                ),
                child: Icon(icon, size: AppSizes.iconRow, color: tint),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelSmall?.copyWith(color: tint),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
