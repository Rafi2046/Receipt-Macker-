import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_currencies.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/widgets/inputs/currency_picker_sheet.dart';
import '../../../../core/widgets/pdf/template_picker_card.dart';
import '../../../business_profile/business_profile.dart';
import '../../../invoices/presentation/widgets/client_picker_sheet.dart';
import '../../../invoices/presentation/widgets/invoice_adjustment_card.dart';
import '../../../invoices/presentation/widgets/invoice_options_card.dart';
import '../../../invoices/presentation/widgets/invoice_parties_card.dart';
import '../../../invoices/presentation/widgets/item_pick.dart';
import '../../../invoices/presentation/widgets/item_picker_sheet.dart';
import '../../domain/logic/quote_to_invoice.dart';
import '../view_models/quote_editor_state.dart';
import '../view_models/quote_editor_view_model.dart';
import 'quote_adjustments_section.dart';
import 'quote_editor_sheet.dart';
import 'quote_header_card.dart';
import 'quote_items_card.dart';
import 'quote_line_sheet.dart';
import 'quote_notes_section.dart';
import 'quote_status_card.dart';

/// The estimate editor, card for card like the invoice editor: number and
/// validity, the template, who it is from and for, items, adjustments with
/// the total, options, then the estimate's status. Cards open sheets.
class QuoteEditorForm extends ConsumerWidget {
  const QuoteEditorForm({
    required this.quoteId,
    required this.form,
    this.footer,
    super.key,
  });

  final String? quoteId;
  final QuoteEditorState form;

  /// Shown after the last card, e.g. "Convert to invoice".
  final Widget? footer;

  QuoteEditorViewModelProvider get _provider =>
      quoteEditorViewModelProvider(quoteId);

  Future<void> _pickClient(BuildContext context, WidgetRef ref) async {
    final client = await ClientPickerSheet.show(context);
    if (client != null) ref.read(_provider.notifier).setClient(client);
  }

  Future<void> _addItem(BuildContext context, WidgetRef ref) async {
    final pick = await ItemPickerSheet.show(context);
    if (pick == null || !context.mounted) return;
    final vm = ref.read(_provider.notifier);
    switch (pick) {
      case SavedItemPick(:final item):
        vm.addItem(item);
      case OneOffItemPick():
        final id = vm.addBlankLine();
        final edited = await _editLine(context, ref, id);
        final line = ref.read(_provider).value?.draft.lines;
        final blank = line?.where((l) => l.id == id).firstOrNull;
        if (!edited && blank != null && blank.name.trim().isEmpty) {
          vm.removeLine(id);
        }
    }
  }

  /// Returns true when the line was saved.
  Future<bool> _editLine(BuildContext context, WidgetRef ref, String id) async {
    final draft = ref.read(_provider).value?.draft;
    final line = draft?.lines.where((l) => l.id == id).firstOrNull;
    if (draft == null || line == null) return false;
    final edited = await QuoteLineSheet.show(
      context,
      line: line,
      currencyCode: draft.currencyCode,
    );
    if (edited == null) return false;
    ref.read(_provider.notifier).updateLine(edited);
    return true;
  }

  Future<void> _sheet(
    BuildContext context,
    String title,
    QuoteSheetBuilder builder,
  ) => QuoteEditorSheet.show(
    context,
    provider: _provider,
    title: title,
    builder: builder,
  );

  Future<void> _chooseCurrency(BuildContext context, WidgetRef ref) async {
    final current = form.draft.currencyCode;
    final code = await showCurrencyPicker(
      context: context,
      selectedCode: current,
      codes: {...AppCurrencies.common, current}.toList(),
    );
    if (code != null) ref.read(_provider.notifier).setCurrency(code);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vm = ref.read(_provider.notifier);
    final draft = form.draft;
    final profile = ref.watch(currentBusinessProfileProvider).value;
    void openProfile() => context.pushNamed(RouteNames.businessProfile);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.sm,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      children: [
        QuoteHeaderCard(draft: draft, vm: vm),
        const _Gap(),
        TemplatePickerCard(
          logoAccentHex: ref.watch(logoAccentHexProvider).value,
        ),
        const _Gap(),
        InvoicePartiesCard(
          businessName: profile?.name ?? '',
          billTo: draft.billTo,
          onBusiness: openProfile,
          onChooseClient: () => _pickClient(context, ref),
          onRemoveClient: vm.clearClient,
        ),
        const _Gap(),
        QuoteItemsCard(
          form: form,
          onAdd: () => _addItem(context, ref),
          onEditLine: (id) => _editLine(context, ref, id),
        ),
        const _Gap(),
        InvoiceAdjustmentCard(
          totals: form.totals,
          taxRateBasisPoints: draft.taxRateBasisPoints,
          taxInclusive: draft.taxInclusive,
          onTap: () => _sheet(
            context,
            l10n.editorAdjustment,
            (form, vm) => QuoteAdjustmentsSection(form: form, vm: vm),
          ),
        ),
        const _Gap(),
        InvoiceOptionsCard(
          draft: QuoteToInvoice.asInvoice(draft),
          hasSignature: profile?.signaturePath != null,
          onCurrency: () => _chooseCurrency(context, ref),
          onPayment: () => _sheet(
            context,
            l10n.editorPaymentMethod,
            (form, vm) =>
                QuoteNotesSection(draft: form.draft, vm: vm, showNotes: false),
          ),
          onSignature: openProfile,
          onNotes: () => _sheet(
            context,
            l10n.editorTermsNotes,
            (form, vm) => QuoteNotesSection(
              draft: form.draft,
              vm: vm,
              showPayment: false,
            ),
          ),
        ),
        const _Gap(),
        QuoteStatusCard(status: draft.status, onChanged: vm.setStatus),
        if (footer case final footer?) ...[const _Gap(), footer],
      ],
    );
  }
}

/// Space between two cards.
class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpacing.md);
}
