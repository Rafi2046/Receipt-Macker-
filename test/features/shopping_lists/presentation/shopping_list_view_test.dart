import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_maker/core/errors/result.dart';
import 'package:receipt_maker/core/services/service_providers.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_detail.dart';
import 'package:receipt_maker/features/shopping_lists/domain/models/shopping_list_item.dart';
import 'package:receipt_maker/features/shopping_lists/domain/repositories/shopping_list_repository.dart';
import 'package:receipt_maker/features/shopping_lists/presentation/views/shopping_list_view.dart';
import 'package:receipt_maker/features/shopping_lists/providers.dart';

import '../../../helpers/fake_app_preferences.dart';
import '../../../helpers/pump_app.dart';

class _MockRepo extends Mock implements ShoppingListRepository {}

void main() {
  late _MockRepo repo;
  final now = DateTime.utc(2026, 11, 28);

  ShoppingListDetail detail(List<ShoppingListItem> items) => ShoppingListDetail(
    list: ShoppingList(
      id: 'l',
      name: 'Bazar',
      currencyCode: 'BDT',
      createdAt: now,
      updatedAt: now,
    ),
    items: items,
  );

  ShoppingListItem item(String name, {int qty = 1000, String unit = ''}) =>
      ShoppingListItem(
        id: name,
        listId: 'l',
        name: name,
        position: 0,
        quantityMilli: qty,
        unit: unit,
      );

  setUp(() {
    repo = _MockRepo();
    when(() => repo.watchFrequentNames(limit: any(named: 'limit')))
        .thenAnswer((_) => Stream.value(['Mustard oil']));
    when(() => repo.addItem(any(), any()))
        .thenAnswer((i) async => Ok(item(i.positionalArguments[1] as String)));
  });

  Future<void> pump(
    WidgetTester tester,
    List<ShoppingListItem> items, {
    String language = 'en',
    double textScale = 1,
  }) {
    when(() => repo.watchDetail('l'))
        .thenAnswer((_) => Stream.value(detail(items)));
    return tester.pumpApp(
      const ShoppingListView(listId: 'l'),
      language: language,
      textScale: textScale,
      surface: const Size(360, 740),
      overrides: [
        shoppingListRepositoryProvider.overrideWithValue(repo),
        appPreferencesProvider.overrideWithValue(FakeAppPreferences()),
      ],
    );
  }

  testWidgets('chips show past items first and skip what is listed', (
    tester,
  ) async {
    await pump(tester, [item('Rice')]);
    expect(find.text('Mustard oil'), findsOneWidget);
    expect(find.text('Dal'), findsOneWidget);
    // Rice is on the list, so only the row shows it, not a chip.
    expect(find.text('Rice'), findsOneWidget);
  });

  testWidgets('tapping a chip adds that item', (tester) async {
    await pump(tester, const []);
    // The first common item; past items come before it.
    await tester.tap(find.text('Rice'));
    await tester.pump();
    verify(() => repo.addItem('l', 'Rice')).called(1);
  });

  testWidgets('rows show quantity with unit between − and +', (tester) async {
    await pump(tester, [item('Rice', qty: 5000, unit: 'kg')]);
    expect(find.text('5 kg'), findsOneWidget);
    expect(find.byTooltip('Less Rice'), findsOneWidget);
    expect(find.byTooltip('More Rice'), findsOneWidget);
  });

  testWidgets('fits at 2x font in Bangla', (tester) async {
    await pump(
      tester,
      [item('বাসমতি চাল (প্রিমিয়াম, পুরোনো)', qty: 25000, unit: 'কেজি')],
      language: 'bn',
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Mustard oil'), findsOneWidget);
  });
}
