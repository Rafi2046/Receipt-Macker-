import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receipt_maker/core/services/ads/ad_providers.dart';
import 'package:receipt_maker/core/services/ads/rewarded_ad_presenter.dart';
import 'package:receipt_maker/core/services/pdf/brand_swatch.dart';
import 'package:receipt_maker/core/services/pdf/pdf_template.dart';
import 'package:receipt_maker/core/services/purchases/purchase_providers.dart';
import 'package:receipt_maker/core/widgets/display/premium_crown_badge.dart';
import 'package:receipt_maker/core/widgets/pdf/template_design_view.dart';

import '../../../helpers/fake_pro_status.dart';
import '../../../helpers/pump_app.dart';

void main() {
  /// A button that opens the design screen and keeps what it returns.
  Future<List<String?>> pump(
    WidgetTester tester, {
    bool allowed = true,
    bool premium = false,
  }) async {
    final results = <String?>[];
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await TemplateDesignView.open(
              context,
              layout: PdfTemplate.classic,
              initialAccentHex: BrandSwatch.coral.hex,
              premium: premium,
              canUse: () async => allowed,
            ),
          ),
          child: const Text('open'),
        ),
      ),
      surface: const Size(400, 900),
      overrides: [
        proStatusProvider.overrideWith(() => FakeProStatus(true)),
        rewardedAdPresenterProvider.overrideWithValue(
          const NoopRewardedAdPresenter(),
        ),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('returns the color picked on the design screen', (tester) async {
    final results = await pump(tester);
    expect(find.text('Classic'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Navy'));
    await tester.pump();
    await tester.tap(find.text('Use this design'));
    await tester.pumpAndSettle();
    expect(results, [BrandSwatch.navy.hex]);
  });

  testWidgets('stays open when the design may not be used', (tester) async {
    final results = await pump(tester, allowed: false);
    await tester.tap(find.text('Use this design'));
    await tester.pumpAndSettle();
    expect(results, isEmpty);
    expect(find.text('Use this design'), findsOneWidget);
  });

  testWidgets('back returns nothing', (tester) async {
    final results = await pump(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(results, [null]);
  });

  testWidgets('a Pro design shows the crown for free users', (tester) async {
    await pump(tester, premium: true);
    expect(find.byType(PremiumCrownBadge), findsOneWidget);
  });
}
