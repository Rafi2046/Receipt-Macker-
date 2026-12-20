import 'package:material_ui/material_ui.dart';

import '../../../../../app/theme/app_colors.dart';
import '../../../../../core/constants/app_spacing.dart';
import '../../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../../core/widgets/inputs/app_switch.dart';
import '../../../../../core/widgets/inputs/filter_pill.dart';
import '../../../../../l10n/gen/app_localizations.dart';

/// Show or hide each part of the PDF, grouped like the invoice itself:
/// invoice, business, client, items and notes.
class CustomizeOptionsTab extends StatefulWidget {
  const CustomizeOptionsTab({
    required this.style,
    required this.onChanged,
    super.key,
  });

  final PdfStyle style;
  final ValueChanged<PdfStyle> onChanged;

  @override
  State<CustomizeOptionsTab> createState() => _CustomizeOptionsTabState();
}

class _CustomizeOptionsTabState extends State<CustomizeOptionsTab> {
  int _group = 0;

  static List<(String, List<(PdfPart, String)>)> _groups(AppLocalizations l) =>
      [
        (
          l.optionsInvoiceInfo,
          [
            (PdfPart.issueDate, l.fieldIssueDate),
            (PdfPart.dueDate, l.fieldDueDate),
          ],
        ),
        (
          l.optionsBusinessInfo,
          [
            (PdfPart.logo, l.partLogo),
            (PdfPart.businessAddress, l.fieldAddress),
            (PdfPart.businessContact, l.partBusinessContact),
            (PdfPart.businessWebsite, l.fieldWebsite),
            (PdfPart.businessTaxId, l.fieldTaxId),
          ],
        ),
        (
          l.optionsClientInfo,
          [
            (PdfPart.billTo, l.partBillTo),
            (PdfPart.clientAddress, l.partClientAddress),
            (PdfPart.clientContact, l.partClientContact),
          ],
        ),
        (
          l.optionsItemInfo,
          [
            (PdfPart.itemDescription, l.partItemDescription),
            (PdfPart.itemUnit, l.partItemUnit),
          ],
        ),
        (
          l.optionsNotesInfo,
          [
            (PdfPart.notes, l.fieldNotes),
            (PdfPart.terms, l.fieldTerms),
            (PdfPart.paymentInstructions, l.fieldPaymentInstructions),
            (PdfPart.signature, l.signatureTitle),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final groups = _groups(context.l10n);
    final (_, parts) = groups[_group];
    final style = widget.style;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
          ),
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              for (final (i, (title, _)) in groups.indexed)
                FilterPill(
                  label: title,
                  selected: i == _group,
                  onTap: () => setState(() => _group = i),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            children: [
              for (final (part, label) in parts)
                InkWell(
                  onTap: () => widget.onChanged(
                    style.toggled(part, show: !style.shows(part)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: context.textStyles.bodyLarge?.copyWith(
                            color: context.appColors.textPrimary,
                          ),
                        ),
                      ),
                      AppSwitch(
                        value: style.shows(part),
                        onChanged: (v) =>
                            widget.onChanged(style.toggled(part, show: v)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
