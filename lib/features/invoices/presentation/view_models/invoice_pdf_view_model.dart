import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/ads/ad_providers.dart';
import '../../../../core/services/clock.dart';
import '../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../core/services/pdf/models/rendered_pdf.dart';
import '../../../../core/services/pdf/pdf_page_size.dart';
import '../../../../core/services/pdf/pdf_template.dart';
import '../../../../core/services/pdf/stamp_placement.dart';
import '../../../../core/services/purchases/free_plan.dart';
import '../../../../core/services/purchases/purchase_providers.dart';
import '../../../../core/services/purchases/template_choice.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/services/telemetry/analytics_service.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../payments/payments.dart';
import '../../domain/logic/invoice_calculator.dart';
import '../../domain/models/invoice_stage.dart';
import '../../providers.dart';
import 'invoice_pdf_state.dart';

part 'invoice_pdf_view_model.g.dart';

/// Makes, previews and hands out the PDF of one invoice. The template is
/// remembered; the language starts as the app's.
@riverpod
class InvoicePdfViewModel extends _$InvoicePdfViewModel {
  static const String _fallbackLanguage = 'en';

  @override
  InvoicePdfState build(String invoiceId) {
    final prefs = ref.read(appPreferencesProvider);
    final language = prefs.languageCode ?? _fallbackLanguage;
    final accent = prefs.brandAccentColor;
    var template = PdfTemplate.fromId(prefs.pdfTemplate);
    if (!FreePlan.canUse(
      template,
      isPro: prefs.isPro,
      adUnlockedId: prefs.adUnlockedTemplate,
    )) {
      template = PdfTemplate.classic;
    }
    scheduleMicrotask(render);
    return InvoicePdfState(
      template: template,
      languageCode: language,
      brandAccentColor: accent,
      pageSize: PdfPageSize.fromId(prefs.pdfPageSize),
      style: PdfStyle.fromJson(prefs.pdfStyle),
    );
  }

  /// Bumped by every render; an older render that finishes late is dropped,
  /// so the preview always matches the latest choice.
  int _generation = 0;

  /// (Re)makes the PDF with the current template and language.
  Future<void> render() async {
    final generation = ++_generation;
    bool stale() => !ref.mounted || generation != _generation;
    state = state.copyWith(isRendering: true, renderFailure: null);
    final s = state;
    final result = await ref
        .read(invoicePdfRepositoryProvider)
        .render(
          invoiceId,
          template: s.template,
          languageCode: s.languageCode,
          showBranding: _showBranding,
          accentColor: s.brandAccentColor,
          stampPlacement: s.stampEditing
              ? StampPlacement.none
              : StampPlacement.custom,
        );
    if (stale()) return;
    switch (result) {
      case Ok(:final value):
        try {
          final pages = await ref
              .read(pdfRasterServiceProvider)
              .pages(value.bytes);
          if (stale()) return;
          state = state.copyWith(
            pdf: value,
            pages: pages,
            isRendering: false,
            pagesHaveStamp: !s.stampEditing,
          );
        } on Object catch (e, st) {
          if (stale()) return;
          state = state.copyWith(
            isRendering: false,
            renderFailure: PdfFailure(cause: e, stackTrace: st),
          );
        }
      case Err(:final failure):
        state = state.copyWith(isRendering: false, renderFailure: failure);
    }
  }

  /// False when [template] is Pro and this account is free.
  Future<bool> setTemplate(PdfTemplate template) async {
    if (template == state.template) return true;
    final prefs = ref.read(appPreferencesProvider);
    if (!FreePlan.canUse(
      template,
      isPro: ref.read(proStatusProvider),
      adUnlockedId: prefs.adUnlockedTemplate,
    )) {
      return false;
    }
    state = state.copyWith(template: template);
    await TemplateChoice.remember(prefs, template);
    await render();
    return true;
  }

  Future<void> setBrandAccentColor(String hex) async {
    if (hex == state.brandAccentColor) return;
    state = state.copyWith(brandAccentColor: hex);
    await ref.read(appPreferencesProvider).setBrandAccentColor(hex);
    await render();
  }

  Future<void> setPageSize(PdfPageSize size) async {
    if (size == state.pageSize) return;
    state = state.copyWith(pageSize: size);
    await ref.read(appPreferencesProvider).setPdfPageSize(size.id);
    await render();
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode == state.languageCode) return;
    state = state.copyWith(languageCode: languageCode);
    await render();
  }

  /// Saves the new style for every document and redraws the preview.
  /// While the stamp is being placed, moving or resizing it needs no new
  /// PDF: the app draws the seal itself.
  Future<void> setStyle(PdfStyle style) async {
    final old = state.style;
    if (style == old) return;
    state = state.copyWith(style: style);
    await ref.read(appPreferencesProvider).setPdfStyle(style.toJson());
    if (state.stampEditing && style.sameExceptStamp(old)) return;
    await render();
  }

  /// Entering Customize › Paid stamp makes the pages without the seal;
  /// leaving it puts the seal back into the PDF.
  Future<void> setStampEditing({required bool editing}) async {
    if (editing == state.stampEditing) return;
    state = state.copyWith(stampEditing: editing);
    await render();
  }

  /// Records a cash payment for the whole balance, then redraws (the PDF
  /// shows Paid). Does nothing when nothing is owed.
  Future<Result<void>> markPaid() async {
    final found = await ref.read(invoiceRepositoryProvider).find(invoiceId);
    final invoice = found.valueOrNull;
    if (invoice == null) return const Err(NotFoundFailure());
    final due = InvoiceCalculator.calculate(
      invoice,
      paidMinor: invoice.paidMinor,
    ).balance;
    if (due <= 0) return const Ok(null);
    final now = ref.read(clockProvider)();
    final paid = await ref
        .read(paymentRepositoryProvider)
        .save(
          Payment(
            id: IdGenerator.next(),
            invoiceId: invoice.id,
            amountMinor: due,
            paidOn: CalendarDate.fromLocal(now),
            method: PaymentMethod.cash,
            createdAt: now,
            updatedAt: now,
          ),
        );
    if (paid case Err(:final failure)) return Err(failure);
    if (ref.mounted) await render();
    return const Ok(null);
  }

  /// The payments recorded on this invoice (for "Mark as unpaid").
  Future<List<Payment>> payments() =>
      ref.read(paymentRepositoryProvider).watchForInvoice(invoiceId).first;

  /// Undoes "paid": removes every recorded payment, then redraws (the PDF
  /// shows Unpaid again).
  Future<Result<void>> markUnpaid() async {
    final repo = ref.read(paymentRepositoryProvider);
    for (final payment in await payments()) {
      final removed = await repo.delete(payment.id);
      if (removed case Err(:final failure)) return Err(failure);
    }
    if (ref.mounted) await render();
    return const Ok(null);
  }

  /// Opens the share sheet. Returns true when the invoice is still a draft
  /// after sharing, so the view can offer "Mark as sent".
  Future<bool> share({required String subject}) => _act((pdf) async {
    final shared = await ref
        .read(shareServiceProvider)
        .shareFile(pdf.path, mimeType: RenderedPdf.mimeType, subject: subject);
    if (!shared) return false;
    await _countExport();
    final invoice = await ref.read(invoiceRepositoryProvider).find(invoiceId);
    return invoice.valueOrNull?.stage == InvoiceStage.draft;
  });

  Future<bool> print() => _act(
    (pdf) =>
        ref.read(pdfPrintServiceProvider).print(pdf.bytes, name: pdf.fileName),
  );

  /// Returns true when saved (false when cancelled).
  Future<bool> save() => _act((pdf) async {
    final saved = await ref
        .read(fileSaveServiceProvider)
        .save(
          fileName: pdf.fileName,
          bytes: pdf.bytes,
          mimeType: RenderedPdf.mimeType,
        );
    if (saved) await _countExport();
    return saved;
  });

  /// Fallback when making the PDF failed: the system print dialog.
  Future<void> printWithSystemDialog() async {
    final s = state;
    final result = await ref
        .read(invoicePdfRepositoryProvider)
        .printWithSystemDialog(
          invoiceId,
          template: s.template,
          languageCode: s.languageCode,
          showBranding: _showBranding,
          accentColor: s.brandAccentColor,
          stampPlacement: StampPlacement.custom,
        );
    if (result case Err(:final failure) when ref.mounted) {
      state = state.copyWith(actionFailure: failure);
    }
  }

  Future<Result<void>> markSent() async {
    final repo = ref.read(invoiceRepositoryProvider);
    final found = await repo.find(invoiceId);
    final invoice = found.valueOrNull;
    if (invoice == null) return const Err(NotFoundFailure());
    final now = ref.read(clockProvider)();
    final saved = await repo.save(
      invoice.copyWith(stage: InvoiceStage.sent, updatedAt: now),
    );
    if (!saved.isOk) return const Err(DatabaseFailure());
    if (ref.mounted) await render();
    return const Ok(null);
  }

  bool get _showBranding =>
      FreePlan.showPdfFooter(isPro: ref.read(proStatusProvider));

  Future<void> _countExport() async {
    await ref
        .read(analyticsServiceProvider)
        .logInvoiceExported(templateName: state.template.id, format: 'pdf');
    await ref.read(exportAdGateProvider).afterSuccessfulExport();
  }

  void clearActionFailure() => state = state.copyWith(actionFailure: null);

  Future<bool> _act(Future<bool> Function(RenderedPdf pdf) action) async {
    final pdf = state.pdf;
    if (pdf == null || state.isBusy) return false;
    state = state.copyWith(isBusy: true);
    try {
      return await action(pdf);
    } on Object catch (e, st) {
      if (ref.mounted) {
        state = state.copyWith(
          actionFailure: PdfFailure(cause: e, stackTrace: st),
        );
      }
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }
}
