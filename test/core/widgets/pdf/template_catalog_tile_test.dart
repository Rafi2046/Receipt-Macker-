import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receipt_maker/core/services/pdf/pdf_template.dart';
import 'package:receipt_maker/core/widgets/display/premium_crown_badge.dart';
import 'package:receipt_maker/core/widgets/pdf/template_catalog_tile.dart';

import '../../../helpers/pump_app.dart';

Widget _tile({required bool premium}) => Center(
  child: SizedBox(
    width: 160,
    height: 250,
    child: TemplateCatalogTile(
      title: 'Silk · Charcoal',
      selected: false,
      locked: false,
      premium: premium,
      accent: const Color(0xFF111827),
      layout: PdfTemplate.silk,
      onTap: () {},
    ),
  ),
);

void main() {
  testWidgets('a Pro design shows the crown, read as "Pro"', (tester) async {
    await tester.pumpApp(_tile(premium: true));
    expect(find.byType(PremiumCrownBadge), findsOneWidget);
    expect(find.bySemanticsLabel('Pro'), findsOneWidget);
    expect(find.text('Pro'), findsNothing);
  });

  testWidgets('a free design has no crown', (tester) async {
    await tester.pumpApp(_tile(premium: false));
    expect(find.byType(PremiumCrownBadge), findsNothing);
  });

  testWidgets('Bangla reads the crown as প্রো', (tester) async {
    await tester.pumpApp(_tile(premium: true), language: 'bn');
    expect(find.bySemanticsLabel('প্রো'), findsOneWidget);
  });
}
