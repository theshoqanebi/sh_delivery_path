import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sh_delivery_path_example/main.dart';

// The current stop glows without end, so these tests pump fixed times instead
// of waiting for the app to settle.
Future<void> _wait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  for (final (name, size, textScale) in [
    ('small phone', const Size(320, 640), 1.0),
    ('phone with large text', const Size(390, 844), 2.0),
    ('desktop', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('every status fits in both languages: $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ExampleApp());
      await _wait(tester);

      for (final switchTo in ['العربية', 'English']) {
        for (var i = 0; i < 4; i++) {
          final chip = find.byType(ChoiceChip).at(i);
          await tester.ensureVisible(chip);
          await tester.tap(chip);
          await _wait(tester);
          expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
        }
        await tester.tap(find.text(switchTo));
        await _wait(tester);
      }
    });
  }

  testWidgets('the header follows the chosen status', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await _wait(tester);
    expect(find.text('With you by 18:40'), findsOneWidget);

    await tester.tap(find.text('Delayed'));
    await _wait(tester);
    expect(find.text('Now due at 21:15'), findsOneWidget);
  });

  testWidgets('switches to Arabic, right to left', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await _wait(tester);

    await tester.tap(find.text('العربية'));
    await _wait(tester);

    final headline = find.text('يصلك قبل الساعة 18:40');
    expect(Directionality.of(tester.element(headline)), TextDirection.rtl);
  });
}
