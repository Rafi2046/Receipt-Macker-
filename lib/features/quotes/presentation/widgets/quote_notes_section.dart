import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/inputs/app_text_field.dart';
import '../../domain/models/quote.dart';
import '../view_models/quote_editor_view_model.dart';

class QuoteNotesSection extends StatelessWidget {
  const QuoteNotesSection({
    required this.draft,
    required this.vm,
    this.showNotes = true,
    this.showPayment = true,
    super.key,
  });

  final Quote draft;
  final QuoteEditorViewModel vm;

  /// Notes and terms (the "Terms & notes" sheet).
  final bool showNotes;

  /// Payment instructions (the "Payment method" sheet).
  final bool showPayment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (showNotes) ...[
          AppTextField(
            label: l10n.fieldNotes,
            initialValue: draft.notes,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: vm.setNotes,
          ),
          AppTextField(
            label: l10n.fieldTerms,
            initialValue: draft.terms,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: vm.setTerms,
          ),
        ],
        if (showPayment)
          AppTextField(
            label: l10n.fieldPaymentInstructions,
            initialValue: draft.paymentInstructions,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: vm.setPaymentInstructions,
          ),
      ],
    );
  }
}
