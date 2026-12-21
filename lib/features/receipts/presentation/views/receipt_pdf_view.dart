import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_bar_variant.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/purchases/purchase_providers.dart';
import '../../../../core/utils/extensions/failure_message_extension.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/feedback/loading_view.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../../../../core/widgets/pdf/choose_pdf_template.dart';
import '../../../../core/widgets/pdf/document_preview_panel.dart';
import '../../../../core/widgets/pdf/pdf_options_bar.dart';
import '../../../../core/widgets/pdf/pdf_options_sheet.dart';
import '../../../../core/widgets/pdf/pdf_page_list.dart';
import '../../../../core/widgets/pdf/template_studio_sheet.dart';
import '../../../business_profile/business_profile.dart';
import '../view_models/receipt_pdf_state.dart';
import '../view_models/receipt_pdf_view_model.dart';
import '../view_models/receipt_preview_summary.dart';

/// The receipt's PDF on top and, under it, the same panel as an invoice:
/// date paid, amount, client, Save and Send, Print, Image and Customize.
class ReceiptPdfView extends ConsumerWidget {
  const ReceiptPdfView({required this.paymentId, super.key});

  final String paymentId;

  ReceiptPdfViewModelProvider get _provider =>
      receiptPdfViewModelProvider(paymentId);

  /// Sends the PDF, or one picture per page when [asImage].
  Future<void> _share(
    BuildContext context,
    WidgetRef ref, {
    bool asImage = false,
  }) async {
    final l10n = context.l10n;
    final number =
        ref.read(receiptPreviewSummaryProvider(paymentId)).value?.number ?? '';
    final business = ref.read(currentBusinessProfileProvider).value?.name;
    final subject = l10n.shareReceiptSubject(number, business ?? '');
    final vm = ref.read(_provider.notifier);
    await (asImage
        ? vm.shareImages(subject: subject)
        : vm.share(subject: subject));
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final saved = await ref.read(_provider.notifier).save();
    if (saved && context.mounted) {
      AppSnackbar.show(
        context,
        context.l10n.pdfSaved,
        tone: AppSnackbarTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(_provider.select((s) => s.actionFailure), (_, failure) {
      if (failure == null) return;
      AppSnackbar.show(
        context,
        context.l10n.messageFor(failure),
        tone: AppSnackbarTone.error,
      );
      ref.read(_provider.notifier).clearActionFailure();
    });
    final state = ref.watch(_provider);
    final vm = ref.read(_provider.notifier);
    final ready = state.isReady && !state.isBusy;
    final summary = ref.watch(receiptPreviewSummaryProvider(paymentId)).value;
    final l10n = context.l10n;
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    return AppScaffold(
      title: summary?.number ?? l10n.pdfPreviewTitle,
      variant: AppBarVariant.pushed,
      body: _Pages(state: state, provider: _provider),
      bottomBar: DocumentPreviewPanel(
        headline: summary == null
            ? null
            : l10n.previewPaidOn(format.calendarDate(summary.date)),
        amountMinor: summary?.amountMinor,
        currencyCode: summary?.currencyCode,
        party: summary == null ? null : (summary.party ?? l10n.noClient),
        sendLabel: l10n.previewSendReceipt,
        ready: ready,
        onSave: () => _save(context, ref),
        onSend: () => _share(context, ref),
        actions: [
          DocumentPreviewAction(
            icon: AppIcons.print,
            label: l10n.previewPrint,
            onTap: ready ? vm.print : null,
          ),
          DocumentPreviewAction(
            icon: AppIcons.shareImage,
            label: l10n.previewShareImage,
            onTap: ready ? () => _share(context, ref, asImage: true) : null,
          ),
          DocumentPreviewAction(
            icon: AppIcons.adjust,
            label: l10n.previewCustomize,
            onTap: () => _customize(context),
          ),
        ],
      ),
    );
  }

  /// Template, color, language and paper, in a sheet over the preview.
  Future<void> _customize(BuildContext context) => PdfOptionsSheet.show(
    context,
    builder: (context, ref) {
      final state = ref.watch(_provider);
      final vm = ref.read(_provider.notifier);
      return PdfOptionsBar(
        template: state.template,
        languageCode: state.languageCode,
        brandAccentColor: state.brandAccentColor,
        logoAccentHex: ref.watch(logoAccentHexProvider).value,
        pageSize: state.pageSize,
        onPageSize: vm.setPageSize,
        enabled: !state.isRendering,
        onAccentColor: vm.setBrandAccentColor,
        onOpenStudio: () => TemplateStudioSheet.show(
          context,
          selectedTemplate: state.template,
          selectedAccentHex: state.brandAccentColor,
          isPro: ref.read(proStatusProvider),
          logoAccentHex: ref.read(logoAccentHexProvider).value,
          onSelectTemplate: (template) => choosePdfTemplate(
            context,
            ref,
            template: template,
            setTemplate: vm.setTemplate,
          ),
          onSelectAccentHex: vm.setBrandAccentColor,
        ),
        onTemplate: (template) => choosePdfTemplate(
          context,
          ref,
          template: template,
          setTemplate: vm.setTemplate,
        ),
        onLanguage: vm.setLanguage,
      );
    },
  );
}

class _Pages extends ConsumerWidget {
  const _Pages({required this.state, required this.provider});

  final ReceiptPdfState state;
  final ReceiptPdfViewModelProvider provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = state.renderFailure;
    if (state.isRendering) return LoadingView(message: context.l10n.pdfMaking);
    if (failure != null) return _Failed(failure: failure, provider: provider);
    return PdfPageList(pages: state.pages);
  }
}

class _Failed extends ConsumerWidget {
  const _Failed({required this.failure, required this.provider});

  final Failure failure;
  final ReceiptPdfViewModelProvider provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(provider.notifier);
    return Column(
      children: [
        Expanded(child: ErrorView.fromError(failure, onRetry: vm.render)),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: AppButton(
            label: context.l10n.openPrintDialog,
            icon: AppIcons.print,
            variant: AppButtonVariant.secondary,
            onPressed: vm.printWithSystemDialog,
          ),
        ),
      ],
    );
  }
}
