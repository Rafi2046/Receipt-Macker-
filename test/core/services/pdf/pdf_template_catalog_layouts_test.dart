import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/services/pdf/pdf_template_catalog.dart';
import 'package:receipt_maker/core/services/pdf/pdf_template_category.dart';

void main() {
  test('the picker shows each layout once per category, in gallery order', () {
    for (final category in PdfTemplateCategory.values) {
      final cards = PdfTemplateCatalog.layoutsByCategory(category);
      final layouts = cards.map((card) => card.layout).toList();
      expect(layouts.toSet().length, layouts.length, reason: '$category');
      final order = PdfTemplateCatalog.byCategory(category)
          .map((entry) => entry.layout)
          .toSet()
          .toList();
      expect(layouts, order, reason: '$category');
    }
  });

  test('every layout in the gallery is reachable from some category', () {
    final shown = {
      for (final category in PdfTemplateCategory.values)
        ...PdfTemplateCatalog.layoutsByCategory(category).map((c) => c.layout),
    };
    expect(shown, PdfTemplateCatalog.layouts);
  });
}
