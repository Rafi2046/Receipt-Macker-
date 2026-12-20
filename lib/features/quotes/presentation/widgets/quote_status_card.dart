import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/layout/app_card.dart';
import '../../domain/models/quote_status.dart';

/// Where the estimate stands: pending, approved or cancelled.
class QuoteStatusCard extends StatelessWidget {
  const QuoteStatusCard({
    required this.status,
    required this.onChanged,
    super.key,
  });

  final QuoteStatus status;
  final ValueChanged<QuoteStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      outlined: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(
            l10n.quoteSectionStatus,
            style: context.textStyles.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in QuoteStatus.values)
                ChoiceChip(
                  label: Text(switch (s) {
                    QuoteStatus.pending => l10n.quoteStatusPending,
                    QuoteStatus.approved => l10n.quoteStatusApproved,
                    QuoteStatus.rejected => l10n.quoteStatusCancelled,
                  }),
                  selected: status == s,
                  onSelected: (_) => onChanged(s),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
