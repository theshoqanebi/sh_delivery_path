@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

// Text renders as solid boxes here: tests use a placeholder font, which keeps
// the images stable. Refresh them with `flutter test --update-goldens`.
void main() {
  const stops = [
    Location(
      name: 'Warehouse',
      description: 'Picked up',
      state: LocationState.completed,
    ),
    Location(
      name: 'Hub',
      description: 'A longer description that wraps onto more than one line',
      state: LocationState.current,
      initiallyExpanded: true,
    ),
    Location(name: 'Customer', state: LocationState.pending),
  ];

  Future<void> check(
    WidgetTester tester,
    String name, {
    Widget path = const DeliveryPath(locations: stops),
    Size size = const Size(360, 420),
    Brightness brightness = Brightness.light,
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: brightness),
        home: Scaffold(
          body: MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: Directionality(
              textDirection: direction,
              child: Padding(padding: const EdgeInsets.all(16), child: path),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('light', (tester) => check(tester, 'light'));

  testWidgets(
    'dark',
    (tester) => check(tester, 'dark', brightness: Brightness.dark),
  );

  testWidgets(
    'right to left',
    (tester) => check(tester, 'rtl', direction: TextDirection.rtl),
  );

  testWidgets(
    'large text',
    (tester) =>
        check(tester, 'large_text', textScale: 2, size: const Size(360, 640)),
  );

  testWidgets(
    'every state, with dashed pending lines',
    (tester) => check(
      tester,
      'states',
      size: const Size(360, 500),
      path: DeliveryPath(
        locations: [
          for (final state in LocationState.values)
            Location(name: state.name, state: state),
        ],
        stateStyles: const {
          LocationState.pending: LocationStateStyle(dashed: true),
        },
      ),
    ),
  );

  testWidgets(
    'horizontal',
    (tester) => check(
      tester,
      'horizontal',
      size: const Size(420, 420),
      path: const DeliveryPath(
        locations: stops,
        axis: Axis.horizontal,
        markerShape: CircleBorder(),
      ),
    ),
  );

  testWidgets(
    'marker radius per stop',
    (tester) => check(
      tester,
      'marker_radius',
      path: DeliveryPath(
        locations: [
          for (final radius in [0.0, 6.0, 12.0, 16.0, 99.0])
            Location(
              name: '$radius',
              state: LocationState.completed,
              markerRadius: radius,
            ),
        ],
      ),
    ),
  );

  testWidgets('glow', (tester) async {
    // Tests replace blurred shadows with solid ones unless told otherwise.
    debugDisableShadows = false;
    try {
      await check(
        tester,
        'glow',
        path: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: DeliveryPath(
            locations: stops,
            stateStyles: {
              LocationState.current: LocationStateStyle(glow: true),
            },
          ),
        ),
      );
    } finally {
      debugDisableShadows = true;
    }
  });
}
