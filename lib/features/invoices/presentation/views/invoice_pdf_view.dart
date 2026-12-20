import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_bar_variant.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/extensions/failure_message_extension.dart';
import '../../../../core/utils/extensions/l10n_extension.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/feedback/app_snackbar.dart';
import '../../../../core/widgets/feedback/confirm_dialog.dart';
import '../../../../core/widgets/layout/app_scaffold.dart';
import '../../../business_profile/business_profile.dart';
import '../../domain/models/invoice_stage.dart';
import '../view_models/invoice_detail_view_model.dart';
import '../view_models/invoice_pdf_view_model.dart';
import '../widgets/invoice_pdf_pages.dart';
import '../widgets/invoice_preview_panel.dart';
import 'invoice_customize_view.dart';

/// The invoice preview: the PDF large on top and, under it, the due date,
/// status (tap to change), amount and client, with Send, Download, Print,
/// Edit and Customize. A new invoice lands here after saving.
class InvoicePdfView extends ConsumerWidget {
  const InvoicePdfView({required this.invoiceId, super.key});

  final String invoiceId;

  InvoicePdfViewModelProvider get _provider =>
      invoicePdfViewModelProvider(invoiceId);

  /// Sends the PDF ([asImage] false) or one picture per page. Asks first
  /// when the invoice has no client, then offers "Mark as sent" for drafts.
  Future<void> _share(
    BuildContext context,
    WidgetRef ref, {
    bool asImage = false,
  }) async {
    final l10n = context.l10n;
    final invoice = ref
        .read(invoiceDetailViewModelProvider(invoiceId))
        .value
        ?.invoice;
    final hasClient = invoice?.billTo?.name.trim().isNotEmpty ?? false;
    if (invoice != null && !hasClient) {
      final send = await ConfirmDialog.show(
        context,
        title: l10n.noClientSendTitle,
        message: l10n.noClientSendMessage,
        confirmLabel: l10n.sendAnyway,
      );
      if (!send || !context.mounted) return;
    }
    final business = ref.read(currentBusinessProfileProvider).value?.name;
    final subject = l10n.shareSubject(invoice?.number ?? '', business ?? '');
    final vm = ref.read(_provider.notifier);
    final offerMarkSent = asImage
        ? await vm.shareImages(subject: subject)
        : await vm.share(subject: subject);
    if (!offerMarkSent || !context.mounted) return;
    AppSnackbar.show(
      context,
      l10n.markSentPrompt,
      actionLabel: l10n.invoiceMarkSent,
      onAction: () async {
        final result = await vm.markSent();
        if (context.mounted) _report(context, result, l10n.invoiceMarkedSent);
      },
    );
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

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    await context.pushNamed(
      RouteNames.invoiceEdit,
      pathParameters: {RouteNames.idParam: invoiceId},
    );
    if (context.mounted) await ref.read(_provider.notifier).render();
  }

  Future<void> _markPaid(BuildContext context, WidgetRef ref) async {
    final ok = context.l10n.previewMarkedPaid;
    final result = await ref.read(_provider.notifier).markPaid();
    if (context.mounted) _report(context, result, ok);
  }

  /// Removes the recorded payments after asking, so a paid invoice can be
  /// set back to unpaid.
  Future<void> _markUnpaid(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final vm = ref.read(_provider.notifier);
    final payments = await vm.payments();
    if (payments.isEmpty || !context.mounted) return;
    final currency =
        ref
            .read(invoiceDetailViewModelProvider(invoiceId))
            .value
            ?.invoice
            .currencyCode ??
        '';
    final format = AppFormatters(Localizations.localeOf(context).languageCode);
    final total = payments.fold(0, (sum, p) => sum + p.amountMinor);
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.markUnpaidTitle,
      message: l10n.markUnpaidMessage(
        format.localizeDigits('${payments.length}'),
        format.currency(total, currency),
      ),
      confirmLabel: l10n.markUnpaidConfirm,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final done = l10n.previewMarkedUnpaid;
    final result = await vm.markUnpaid();
    if (context.mounted) _report(context, result, done);
  }

  Future<void> _setStage(
    BuildContext context,
    WidgetRef ref,
    InvoiceStage stage,
  ) async {
    final l10n = context.l10n;
    final ok = stage == InvoiceStage.sent
        ? l10n.invoiceMarkedSent
        : l10n.invoiceMarkedDraft;
    final result = await ref
        .read(invoiceDetailViewModelProvider(invoiceId).notifier)
        .setStage(stage);
    if (result.isOk) await ref.read(_provider.notifier).render();
    if (context.mounted) _report(context, result, ok);
  }

  static void _report(BuildContext context, Result<void> result, String ok) {
    switch (result) {
      case Ok():
        AppSnackbar.show(context, ok, tone: AppSnackbarTone.success);
      case Err(:final failure):
        AppSnackbar.show(
          context,
          context.l10n.messageFor(failure),
          tone: AppSnackbarTone.error,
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
    final detail = ref.watch(invoiceDetailViewModelProvider(invoiceId)).value;
    final ready = state.isReady && !state.isBusy;
    return AppScaffold(
      title: detail?.invoice.number ?? context.l10n.pdfPreviewTitle,
      variant: AppBarVariant.pushed,
      body: InvoicePdfPages(invoiceId: invoiceId),
      bottomBar: InvoicePreviewPanel(
        detail: detail,
        ready: ready,
        onSend: () => _share(context, ref),
        onShareImage: () => _share(context, ref, asImage: true),
        onDownload: () => _save(context, ref),
        onPrint: ref.read(_provider.notifier).print,
        onEdit: () => _edit(context, ref),
        onCustomize: () => InvoiceCustomizeView.open(context, invoiceId),
        onMarkPaid: () => _markPaid(context, ref),
        onMarkUnpaid: () => _markUnpaid(context, ref),
        onStage: (stage) => _setStage(context, ref, stage),
      ),
    );
  }
}
