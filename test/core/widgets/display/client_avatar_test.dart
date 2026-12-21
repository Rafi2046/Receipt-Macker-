import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/constants/app_icons.dart';
import 'package:receipt_maker/core/widgets/display/client_avatar.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('a client shows their initials', (tester) async {
    await tester.pumpApp(const ClientAvatar(name: 'Bright Marketing'));

    expect(find.text('BM'), findsOneWidget);
    expect(find.byIcon(AppIcons.client), findsNothing);
  });

  testWidgets('no client shows a person icon, not "NC"', (tester) async {
    await tester.pumpApp(const ClientAvatar(name: null));

    expect(find.byIcon(AppIcons.client), findsOneWidget);
    expect(find.text('NC'), findsNothing);
  });

  testWidgets('a Bangla client shows letters without vowel signs', (
    tester,
  ) async {
    await tester.pumpApp(
      const ClientAvatar(name: 'সুমি আক্তার'),
      language: 'bn',
    );

    expect(find.text('সআ'), findsOneWidget);
  });
}
