import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:receipt_maker/app/theme/theme_reveal.dart';

/// A tiny app whose button flips light and dark through [ThemeReveal].
class _Harness extends StatefulWidget {
  const _Harness({this.disableAnimations = false});

  final bool disableAnimations;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  ThemeMode mode = ThemeMode.light;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQueryData(disableAnimations: widget.disableAnimations),
    child: MaterialApp(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: mode,
      builder: (context, child) => ThemeReveal(child: child!),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => ThemeReveal.run(context, () async {
                setState(() => mode = ThemeMode.dark);
              }),
              child: const Text('Flip'),
            ),
          ),
        ),
      ),
    ),
  );
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.text('Flip'))).brightness;

void main() {
  testWidgets('runs the change directly without a ThemeReveal above', (
    tester,
  ) async {
    var ran = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => ThemeReveal.run(context, () async => ran = true),
            child: const Text('Go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    expect(ran, isTrue);
  });

  testWidgets('with reduced motion the theme changes at once, no picture', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness(disableAnimations: true));
    await tester.tap(find.text('Flip'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.dark);
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('plays the reveal over the old look, then removes it', (
    tester,
  ) async {
    await tester.pumpWidget(const _Harness());
    await tester.tap(find.text('Flip'));
    // The short wait for a closing sheet runs on the fake clock; the
    // snapshot itself needs real time.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();

    expect(find.byType(RawImage), findsOneWidget);
    // Halfway the picture still covers part of the screen.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RawImage), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);
    expect(_brightness(tester), Brightness.dark);
  });
}
