import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_maker/core/errors/failure.dart';
import 'package:receipt_maker/core/errors/result.dart';
import 'package:receipt_maker/core/services/pdf/models/rendered_pdf.dart';
import 'package:receipt_maker/core/services/pdf/pdf_raster_service.dart';
import 'package:receipt_maker/core/services/pdf/pdf_template.dart';
import 'package:receipt_maker/core/services/pdf/stamp_placement.dart';
import 'package:receipt_maker/core/services/service_providers.dart';
import 'package:receipt_maker/features/business_profile/providers.dart';
import 'package:receipt_maker/features/invoices/domain/repositories/invoice_pdf_repository.dart';
import 'package:receipt_maker/features/invoices/presentation/views/invoice_pdf_view.dart';
import 'package:receipt_maker/features/invoices/providers.dart';

import '../../../helpers/fake_app_preferences.dart';
import '../../../helpers/mock_repositories.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/test_env.dart';

class _MockPdfRepo extends Mock implements InvoicePdfRepository {}

class _MockRaster extends Mock implements PdfRasterService {}

void main() {
  setUpAll(() {
    registerFallbackValue(PdfTemplate.classic);
    registerFallbackValue(StampPlacement.center);
    registerFallbackValue(Uint8List(0));
  });

  late _MockPdfRepo repo;
  late MockInvoiceRepository invoices;
  late _MockRaster raster;
  final pdf = RenderedPdf(
    path: '/x.pdf',
    fileName: 'x.pdf',
    pageCount: 1,
    bytes: Uint8List(1),
  );

  void stubRender(Future<Result<RenderedPdf>> Function() answer) => when(
    () => repo.render(
      any(),
      template: any(named: 'template'),
      languageCode: any(named: 'languageCode'),
      showBranding: any(named: 'showBranding'),
      stampPlacement: any(named: 'stampPlacement'),
    ),
  ).thenAnswer((_) => answer());

  Future<void> pump(
    WidgetTester tester, {
    String language = 'en',
    double textScale = 1,
  }) => tester.pumpApp(
    const InvoicePdfView(invoiceId: 'inv1'),
    language: language,
    textScale: textScale,
    settle: false,
    surface: const Size(360, 740),
    overrides: [
      invoicePdfRepositoryProvider.overrideWithValue(repo),
      invoiceRepositoryProvider.overrideWithValue(invoices),
      pdfRasterServiceProvider.overrideWithValue(raster),
      logoAccentHexProvider.overrideWith((ref) async => null),
      appPreferencesProvider.overrideWithValue(
        FakeAppPreferences(languageCode: language),
      ),
    ],
  );

  setUp(() {
    repo = _MockPdfRepo();
    raster = _MockRaster();
    invoices = MockInvoiceRepository();
    when(() => invoices.watch('inv1'))
        .thenAnswer((_) => Stream.value(testInvoice()));
    when(() => raster.pages(any())).thenAnswer((_) async => [tinyPng]);
  });

  testWidgets('shows progress while the PDF is made', (tester) async {
    final never = Completer<Result<RenderedPdf>>();
    stubRender(() => never.future);
    await pump(tester);
    await tester.pump();
    expect(find.text('Making the PDF…'), findsOneWidget);
    final send = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Send invoice'),
    );
    expect(send.onPressed, isNull, reason: 'nothing to send yet');
  });

  testWidgets('a failure offers Retry and the print dialog', (tester) async {
    stubRender(() async => const Err(PdfFailure()));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Open print dialog'), findsOneWidget);
  });

  testWidgets('shows the pages and enables the actions', (tester) async {
    stubRender(() async => Ok(pdf));
    await pump(tester);
    await tester.pumpAndSettle();
    // Inside InteractiveViewer the finder treats pages as offstage.
    expect(find.byType(Image, skipOffstage: false), findsOneWidget);
    final send = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Send invoice'),
    );
    expect(send.onPressed, isNotNull);
    expect(find.text('INV-0001'), findsOneWidget, reason: 'title');
    expect(find.text('Draft'), findsOneWidget, reason: 'status');
    expect(find.text('No client'), findsOneWidget);
    expect(find.text('Save PDF'), findsOneWidget);
    for (final action in ['Print', 'Edit', 'Customize']) {
      expect(find.text(action), findsOneWidget);
    }
  });

  testWidgets('the status menu offers Mark as paid and Mark as sent', (
    tester,
  ) async {
    stubRender(() async => Ok(pdf));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Change status'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as paid'), findsOneWidget);
    expect(find.text('Mark as sent'), findsOneWidget);
  });

  testWidgets('a paid invoice can be marked unpaid', (tester) async {
    when(() => invoices.watch('inv1')).thenAnswer(
      (_) => Stream.value(testInvoice().copyWith(paidMinor: 500000)),
    );
    stubRender(() async => Ok(pdf));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Paid'), findsOneWidget);
    await tester.tap(find.byTooltip('Change status'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as unpaid'), findsOneWidget);
    expect(find.text('Mark as paid'), findsNothing);
  });

  testWidgets('Customize opens the tools over a live preview', (tester) async {
    stubRender(() async => Ok(pdf));
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customize'));
    await tester.pumpAndSettle();
    expect(find.text('Templates'), findsOneWidget);
    await tester.tap(find.text('Options'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice info'), findsOneWidget);
    expect(find.text('Issue date'), findsOneWidget);
  });

  testWidgets('fits at 2x font in Bangla', (tester) async {
    stubRender(() async => Ok(pdf));
    await pump(tester, language: 'bn', textScale: 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('ইনভয়েস পাঠান'), findsOneWidget);
  });
}
