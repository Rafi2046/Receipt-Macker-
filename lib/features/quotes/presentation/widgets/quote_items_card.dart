import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../../../core/widgets/layout/editor_row.dart';
import '../../../../core/widgets/layout/ticket_divider.dart';
import '../../../invoices/presentation/widgets/editor_add_dot.dart';
import '../../../invoices/presentation/widgets/editor_amount_row.dart';
import '../../../invoices/presentation/widgets/line_item_row.dart';
import '../view_models/quote_editor_state.dart';

/// The estimate's lines under an "Items" row that adds one, then the
/// subtotal on a ticket stub; the same card as the invoice editor's.
class QuoteItemsCard extends StatelessWidget {
  const QuoteItemsCard({
    required this.form,
    required this.onAdd,
    required this.onEditLine,
    super.key,
  });

  final QuoteEditorState form;
  final VoidCallback onAdd;
  final ValueChanged<String> onEditLine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final draft = form.draft;
    final totals = form.totals;
    final digits = AppFormatters(Localizations.localeOf(context).languageCode);
    return AppCard(
      outlined: false,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorRow(
            icon: AppIcons.invoice,
            tone: colors.success,
            title: l10n.itemsTitle,
            subtitle: draft.lines.isEmpty
                ? l10n.editorAddItems
                : l10n.editorItemsCount(
                    draft.lines.length,
                    digits.integer(draft.lines.length),
                  ),
            trailing: const EditorAddDot(),
            onTap: onAdd,
          ),
          for (final (i, line) in draft.lines.indexed) ...[
            const Divider(
              height: AppSizes.borderWidth,
              indent: AppSpacing.lg,
              endIndent: AppSpacing.lg,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: LineItemRow(
                line: line,
                totals: totals.lines[i],
                currencyCode: draft.currencyCode,
                onTap: () => onEditLine(line.id),
              ),
            ),
          ],
          const TicketDivider(),
          EditorAmountRow(
            label: l10n.totalSubtotal,
            minor: totals.subtotal,
            currencyCode: totals.currencyCode,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
