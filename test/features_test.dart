// The framework's Material is imported on purpose: apps still using it must
// keep working.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework;
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';
import 'package:sh_delivery_path/src/glow.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

List<LocationWidget> _stops(WidgetTester tester) =>
    tester.widgetList<LocationWidget>(find.byType(LocationWidget)).toList();

void main() {
  const a = Location(
    id: 'a',
    name: 'A',
    description: 'about a',
    state: LocationState.completed,
  );
  const b = Location(
    id: 'b',
    name: 'B',
    description: 'about b',
    state: LocationState.pending,
  );

  group('host app', () {
    const primary = Color(0xFF123456);
    const current = DeliveryPath(
      locations: [
        Location(
          name: 'A',
          description: 'about a',
          state: LocationState.current,
        ),
      ],
    );

    testWidgets('works with the framework Material library', (tester) async {
      await tester.pumpWidget(
        framework.MaterialApp(
          theme: framework.ThemeData(
            colorScheme: const framework.ColorScheme.light(primary: primary),
          ),
          home: const framework.Scaffold(body: current),
        ),
      );

      expect(_stops(tester).single.color, primary);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect(find.text('about a'), findsOneWidget);
    });

    testWidgets('works without any Material ancestor', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(data: MediaQueryData(), child: current),
        ),
      );

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect(find.text('about a'), findsOneWidget);
    });

    testWidgets('keeps the inherited text style', (tester) async {
      const style = TextStyle(fontSize: 31, color: Color(0xFF00FF00));
      await tester.pumpWidget(
        _wrap(const DefaultTextStyle(style: style, child: current)),
      );

      expect(DefaultTextStyle.of(tester.element(find.text('A'))).style, style);
    });
  });

  group('taps', () {
    testWidgets('reports taps and expansion', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _wrap(
          DeliveryPath(
            locations: const [
              a,
              Location(name: 'C', state: LocationState.pending),
            ],
            onLocationTap: (l) => log.add('tap ${l.name}'),
            onExpansionChanged: (l, expanded) => log.add('${l.name} $expanded'),
          ),
        ),
      );

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();

      expect(log, ['A true', 'tap A', 'tap C']);
    });

    testWidgets('a trailing button does not trigger the stop', (tester) async {
      var pressed = 0;
      var tapped = 0;
      await tester.pumpWidget(
        _wrap(
          DeliveryPath(
            locations: const [a],
            onLocationTap: (_) => tapped++,
            trailingBuilder: (context, location) => TextButton(
              onPressed: () => pressed++,
              child: const Text('Call'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Call'));
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(tapped, 0);
      expect(find.text('about a'), findsNothing);
    });
  });

  testWidgets('stops do not highlight under the mouse', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: [a])));

    final ink = tester.widget<InkWell>(find.byType(InkWell));
    expect(ink.hoverColor, Colors.transparent);
  });

  group('expansion', () {
    testWidgets('Location.initiallyExpanded opens the stop', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DeliveryPath(locations: [a.copyWith(initiallyExpanded: true), b]),
        ),
      );

      expect(find.text('about a'), findsOneWidget);
      expect(find.text('about b'), findsNothing);
    });

    for (final scrollable in [false, true]) {
      testWidgets('follows the stop when reordered, scrollable: $scrollable', (
        tester,
      ) async {
        Widget path(List<Location> locations) =>
            _wrap(DeliveryPath(locations: locations, scrollable: scrollable));
        await tester.pumpWidget(path(const [a, b]));
        await tester.tap(find.text('A'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(path(const [b, a]));
        await tester.pumpAndSettle();

        expect(find.text('about a'), findsOneWidget);
        expect(find.text('about b'), findsNothing);
      });
    }
  });

  group('scrollable', () {
    final many = [
      for (var i = 0; i < 500; i++)
        Location(
          id: i,
          name: 'Stop $i',
          description: 'about $i',
          state: LocationState.pending,
        ),
    ];

    testWidgets('builds only the visible stops', (tester) async {
      await tester.pumpWidget(
        _wrap(DeliveryPath(locations: many, scrollable: true)),
      );

      expect(_stops(tester).length, lessThan(30));
    });

    testWidgets('keeps an open stop open after scrolling away', (tester) async {
      await tester.pumpWidget(
        _wrap(DeliveryPath(locations: many, scrollable: true)),
      );
      await tester.tap(find.text('Stop 0'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(find.text('about 0'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 6000));
      await tester.pumpAndSettle();
      expect(find.text('about 0'), findsOneWidget);
    });
  });

  group('horizontal', () {
    testWidgets('lays the stops out side by side', (tester) async {
      await tester.pumpWidget(
        _wrap(const DeliveryPath(locations: [a, b], axis: Axis.horizontal)),
      );

      final first = tester.getRect(find.byType(LocationWidget).first);
      final second = tester.getRect(find.byType(LocationWidget).last);
      expect(first.width, 120);
      expect(second.left, first.right);
      expect(second.top, first.top);
    });

    testWidgets('scrolls lazily in a bounded height', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 200,
            child: DeliveryPath(
              locations: [
                for (var i = 0; i < 100; i++)
                  Location(name: 'Stop $i', state: LocationState.pending),
              ],
              axis: Axis.horizontal,
              scrollable: true,
            ),
          ),
        ),
      );

      expect(_stops(tester).length, lessThan(20));
    });

    testWidgets('a description taller than the route scrolls', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 160,
            child: DeliveryPath(
              locations: [a.copyWith(description: 'long text ' * 40)],
              axis: Axis.horizontal,
              scrollable: true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('states', () {
    testWidgets('every state has its own color and icon', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DeliveryPath(
            locations: [
              for (final state in LocationState.values)
                Location(name: state.name, state: state),
            ],
          ),
        ),
      );

      final stops = _stops(tester);
      expect(
        stops.map((s) => s.color).toSet(),
        hasLength(LocationState.values.length),
      );
      expect(
        stops.map((s) => s.icon).toSet(),
        hasLength(LocationState.values.length),
      );
    });

    testWidgets('stateStyles win over the per-state properties', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const DeliveryPath(
            locations: [a, b],
            completedColor: Colors.pink,
            pendingColor: Colors.brown,
            stateStyles: {
              LocationState.completed: LocationStateStyle(
                color: Colors.indigo,
                icon: HugeIcons.strokeRoundedHome01,
                dashed: true,
              ),
            },
          ),
        ),
      );

      final stops = _stops(tester);
      expect(stops[0].color, Colors.indigo);
      expect(stops[0].icon, HugeIcons.strokeRoundedHome01);
      expect(stops[0].dashed, isTrue);
      expect(stops[1].color, Colors.brown);
      expect(stops[1].dashed, isFalse);
    });
  });

  group('glow', () {
    const glowing = DeliveryPath(
      locations: [a, b],
      stateStyles: {LocationState.completed: LocationStateStyle(glow: true)},
    );

    testWidgets('is off by default', (tester) async {
      await tester.pumpWidget(_wrap(const DeliveryPath(locations: [a, b])));

      expect(find.byType(Glow), findsNothing);
    });

    testWidgets('pulses only around stops in that state', (tester) async {
      await tester.pumpWidget(_wrap(glowing));
      final size = tester.getSize(find.byType(LocationWidget).first);
      await tester.pump(const Duration(seconds: 5));

      expect(find.byType(Glow), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(_wrap(const DeliveryPath(locations: [a, b])));
      expect(tester.getSize(find.byType(LocationWidget).first), size);
      expect(tester.takeException(), isNull);
    });

    testWidgets('holds still with reduced motion', (tester) async {
      Widget app({required bool still}) => _wrap(
        MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: glowing,
        ),
      );
      await tester.pumpWidget(app(still: false));
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(app(still: true));
      await tester.pumpAndSettle();
      expect(find.byType(Glow), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('marker radius: stop, then state, then markerShape', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        DeliveryPath(
          locations: [
            a.copyWith(markerRadius: 0),
            a.copyWith(id: 'a2'),
            b,
          ],
          markerShape: const CircleBorder(),
          stateStyles: const {
            LocationState.completed: LocationStateStyle(markerRadius: 6),
          },
        ),
      ),
    );

    ShapeBorder rounded(double radius) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    expect(_stops(tester).map((s) => s.markerShape), [
      rounded(0),
      rounded(6),
      const CircleBorder(),
    ]);
  });

  group('state label', () {
    testWidgets('is announced in English by default', (tester) async {
      await tester.pumpWidget(_wrap(const DeliveryPath(locations: [a])));

      expect(
        tester.getSemantics(find.text('A')),
        isSemantics(label: 'A', value: 'Completed'),
      );
    });

    testWidgets('follows an Arabic locale', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('ar'),
              child: const DeliveryPath(locations: [a]),
            ),
          ),
        ),
      );

      expect(tester.getSemantics(find.text('A')), isSemantics(value: 'مكتمل'));
    });

    testWidgets('can be replaced', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const DeliveryPath(
            locations: [a],
            stateStyles: {
              LocationState.completed: LocationStateStyle(label: 'Livré'),
            },
          ),
        ),
      );

      expect(tester.getSemantics(find.text('A')), isSemantics(value: 'Livré'));
    });
  });

  testWidgets('iconBuilder replaces the icon and inherits its look', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        DeliveryPath(
          locations: const [a, b],
          iconColor: Colors.amber,
          iconSize: 18,
          iconBuilder: (context, location) =>
              location == a ? const Icon(Icons.star) : null,
        ),
      ),
    );

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.star)));
    expect(iconTheme.color, Colors.amber);
    expect(iconTheme.size, 18);
    expect(_stops(tester)[1].iconChild, isNull);
  });

  testWidgets('long names wrap unless nameMaxLines is set', (tester) async {
    final long = Location(name: 'word ' * 80, state: LocationState.pending);

    await tester.pumpWidget(_wrap(DeliveryPath(locations: [long])));
    final wrapped = tester.getSize(find.byType(LocationWidget)).height;

    await tester.pumpWidget(
      _wrap(DeliveryPath(locations: [long], nameMaxLines: 1)),
    );
    final cut = tester.getSize(find.byType(LocationWidget)).height;

    expect(wrapped, greaterThan(cut));
  });

  test('Location has value equality and copyWith', () {
    expect(a.copyWith(), a);
    expect(a.copyWith().hashCode, a.hashCode);
    expect(a.copyWith(state: LocationState.failed), isNot(a));
    expect(a.copyWith(state: LocationState.failed).name, 'A');
    expect(a.copyWith(markerRadius: 4), isNot(a));
  });
}
