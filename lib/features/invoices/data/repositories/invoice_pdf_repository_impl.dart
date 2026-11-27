import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/pdf/html_pdf_converter.dart';
import '../../../../core/services/pdf/models/pdf_document.dart';
import '../../../../core/services/pdf/models/pdf_style.dart';
import '../../../../core/services/pdf/models/rendered_pdf.dart';
import '../../../../core/services/pdf/pdf_fonts.dart';
import '../../../../core/services/pdf/pdf_page_size.dart';
import '../../../../core/services/pdf/pdf_template.dart';
import '../../../../core/services/pdf/pdf_template_renderer.dart';
import '../../../../core/services/pdf/stamp_placement.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../business_profile/business_profile.dart';
import '../../domain/logic/invoice_calculator.dart';
import '../../domain/logic/invoice_status_resolver.dart';
import '../../domain/models/invoice.dart';
import '../../domain/repositories/invoice_pdf_repository.dart';
import '../../domain/repositories/invoice_repository.dart';
import '../mappers/invoice_pdf_mapper.dart';

class InvoicePdfRepositoryImpl implements InvoicePdfRepository {
  InvoicePdfRepositoryImpl(
    this._invoices,
    this._profiles,
    this._converter,
    this._fonts,
    this._cacheDirectory, {
    PdfPageSize Function()? pageSize,
    PdfStyle Function()? style,
  }) : _pageSize = pageSize ?? _a4,
       _style = style ?? _plain;

  final InvoiceRepository _invoices;
  final BusinessProfileRepository _profiles;
  final HtmlPdfConverter _converter;
  final PdfFonts _fonts;
  final Future<Directory> Function() _cacheDirectory;

  /// The paper size chosen in the app, read for every PDF.
  final PdfPageSize Function() _pageSize;

  static PdfPageSize _a4() => PdfPageSize.a4;

  /// Text size, logo size and hidden parts, read for every PDF.
  final PdfStyle Function() _style;

  static PdfStyle _plain() => const PdfStyle();

  static const String _folder = 'pdf';

  static Failure _pdf(Object e, StackTrace s) =>
      e is Failure ? e : PdfFailure(cause: e, stackTrace: s);

  @override
  Future<Result<RenderedPdf>> render(
    String invoiceId, {
    required PdfTemplate template,
    required String languageCode,
    bool showBranding = false,
    String? accentColor,
    StampPlacement stampPlacement = StampPlacement.center,
  }) => Result.guard(() async {
    final (invoice, html) = await _html(
      invoiceId,
      template,
      languageCode,
      showBranding: showBranding,
      accentColor: accentColor,
      stampPlacement: stampPlacement,
    );
    final fileName = fileNameFor(invoice.number);
    final dir = await _cacheDirectory();
    final path = '${dir.path}/$_folder/$fileName';
    final pages = await _converter.toPdf(
      html: html,
      path: path,
      size: _pageSize(),
    );
    final bytes = await File(path).readAsBytes();
    return RenderedPdf(
      path: path,
      fileName: fileName,
      pageCount: pages,
      bytes: bytes,
    );
  }, onError: _pdf);

  @override
  Future<Result<void>> printWithSystemDialog(
    String invoiceId, {
    required PdfTemplate template,
    required String languageCode,
    bool showBranding = false,
    String? accentColor,
    StampPlacement stampPlacement = StampPlacement.center,
  }) => Result.guard(() async {
    final (invoice, html) = await _html(
      invoiceId,
      template,
      languageCode,
      showBranding: showBranding,
      accentColor: accentColor,
      stampPlacement: stampPlacement,
    );
    await _converter.printWithSystemDialog(html: html, jobName: invoice.number);
  }, onError: _pdf);

  /// `INV-0001.pdf`; characters not allowed in file names become `_`.
  static String fileNameFor(String number) {
    final safe = number.trim().replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_');
    return '${safe.isEmpty ? 'invoice' : safe}.pdf';
  }

  Future<(Invoice, String)> _html(
    String invoiceId,
    PdfTemplate template,
    String languageCode, {
    required bool showBranding,
    String? accentColor,
    required StampPlacement stampPlacement,
  }) async {
    final invoice = _value(await _invoices.find(invoiceId));
    final profile = _value(await _profiles.load());
    if (profile == null) throw const NotFoundFailure();
    final doc = await _document(
      invoice,
      profile,
      languageCode,
      stampPlacement: stampPlacement,
    );
    final l10n = lookupAppLocalizations(Locale(languageCode));
    final html = PdfTemplateRenderer.render(
      template,
      doc,
      fontsCss: await _fonts.css(),
      size: _pageSize(),
      style: _style(),
      footer: showBranding ? l10n.pdfMadeWith : null,
      accentColor: accentColor,
    );
    return (invoice, html);
  }

  Future<PdfDocument> _document(
    Invoice invoice,
    BusinessProfile profile,
    String languageCode, {
    required StampPlacement stampPlacement,
  }) async {
    // Payments count, so a paid invoice prints Paid and its balance.
    final totals = InvoiceCalculator.calculate(
      invoice,
      paidMinor: invoice.paidMinor,
    );
    final status = InvoiceStatusResolver.resolve(
      stage: invoice.stage,
      totalMinor: totals.total,
      paidMinor: totals.paid,
      dueDate: invoice.dueDate,
      today: CalendarDate.fromLocal(DateTime.now()),
    );
    return InvoicePdfMapper(
      lookupAppLocalizations(Locale(languageCode)),
      AppFormatters(languageCode),
    ).map(
      invoice: invoice,
      totals: totals,
      seller: profile,
      logoDataUri: await _dataUri(profile.logoPath),
      signatureDataUri: await _dataUri(profile.signaturePath),
      status: status,
      stampPlacement: stampPlacement,
      style: _style(),
    );
  }

  /// The stored image as a `data:` URI; null when missing or unreadable.
  Future<String?> _dataUri(String? relativePath) async {
    if (relativePath == null) return null;
    final file = File(await _profiles.resolveImagePath(relativePath));
    if (!await file.exists()) return null;
    final ext = relativePath.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : 'image/jpeg';
    return 'data:$mime;base64,${base64Encode(await file.readAsBytes())}';
  }

  static T _value<T>(Result<T> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}
