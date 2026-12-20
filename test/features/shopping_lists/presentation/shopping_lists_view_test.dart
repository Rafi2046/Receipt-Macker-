import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_maker/core/services/service_providers.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_summary.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_totals.dart';
import 'package:receipt_maker/features/shopping_lists/domain/repositories/shopping_list_repository.dart';
import 'package:receipt_maker/features/shopping_lists/presentation/views/shopping_lists_view.dart';
import 'package:receipt_maker/features/shopping_lists/providers.dart';

import '../../../helpers/fake_app_preferences.dart';
import '../../../helpers/pump_app.dart';

class _MockRepo extends Mock implements ShoppingListRepository {}

void main() {
  late _MockRepo repo;

  setUp(() => repo = _MockRepo());

  Future<void> pump(
    WidgetTester tester, {
    String language = 'en',
    double textScale = 1,
  }) => tester.pumpApp(
    const ShoppingListsView(),
    language: language,
    textScale: textScale,
    surface: const Size(360, 740),
    overrides: [
      shoppingListRepositoryProvider.overrideWithValue(repo),
      appPreferencesProvider.overrideWithValue(FakeAppPreferences()),
    ],
  );

  ShoppingListSummary summary({String name = 'Monthly bazar'}) =>
      ShoppingListSummary(
        id: 'l',
        name: name,
        currencyCode: 'BDT',
        itemCount: 8,
        checkedCount: 3,
        totals: const ShoppingListTotals(
          estimatedMinor: 2650000,
          boughtMinor: 900000,
        ),
        updatedAt: DateTime.utc(2026, 11, 28),
      );

  testWidgets('empty offers to create the first list', (tester) async {
    when(() => repo.watchSummaries()).thenAnswer((_) => Stream.value([]));
    await pump(tester);
    expect(find.text('No shopping lists yet'), findsOneWidget);
    expect(find.text('Create your first list'), findsOneWidget);
  });

  testWidgets('shows progress and estimated total in Bangla', (tester) async {
    when(() => repo.watchSummaries())
        .thenAnswer((_) => Stream.value([summary()]));
    await pump(tester, language: 'bn');
    expect(find.text('Monthly bazar'), findsOneWidget);
    expect(find.text('৮টির মধ্যে ৩টি কেনা'), findsOneWidget);
    expect(find.text('৳২৬,৫০০'), findsOneWidget);
  });

  testWidgets('fits at 2x font', (tester) async {
    when(() => repo.watchSummaries()).thenAnswer(
      (_) => Stream.value([
        summary(name: 'মাসের বাজার ও দোকানের মাল কেনার বড় তালিকা (নভেম্বর)'),
      ]),
    );
    await pump(tester, language: 'bn', textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
