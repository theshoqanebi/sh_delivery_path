import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';
import 'package:sh_delivery_path/src/connector.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  const locations = [
    Location(name: 'A', description: 'first', state: LocationState.completed),
    Location(name: 'B', state: LocationState.current),
    Location(name: 'C', state: LocationState.pending),
  ];

  testWidgets('renders one row per location', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: locations)));

    expect(find.byType(LocationWidget), findsNWidgets(3));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('hides the description until the row is tapped', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: locations)));

    expect(find.text('first'), findsNothing);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsOneWidget);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
  });

  testWidgets('tapping a row without a description does nothing', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: locations)));

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();

    expect(find.byType(Text), findsNWidgets(3));
  });

  testWidgets('initiallyExpanded shows the description right away', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const LocationWidget(
          locationTitle: 'A',
          locationDescription: 'first',
          color: Colors.green,
          icon: HugeIcons.strokeRoundedCheck,
          initiallyExpanded: true,
        ),
      ),
    );

    expect(find.text('first'), findsOneWidget);
  });

  testWidgets('marks only the first and last rows as ends', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: locations)));

    final rows = tester
        .widgetList<LocationWidget>(find.byType(LocationWidget))
        .toList();

    expect(rows[0].first, isTrue);
    expect(rows[0].last, isFalse);
    expect(rows[1].first, isFalse);
    expect(rows[1].last, isFalse);
    expect(rows[2].first, isFalse);
    expect(rows[2].last, isTrue);
  });

  testWidgets('uses the color configured for each state', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DeliveryPath(
          locations: locations,
          completedColor: Colors.green,
          currentColor: Colors.blue,
          pendingColor: Colors.grey,
        ),
      ),
    );

    final rows = tester
        .widgetList<LocationWidget>(find.byType(LocationWidget))
        .toList();

    expect(rows[0].color, Colors.green);
    expect(rows[1].color, Colors.blue);
    expect(rows[2].color, Colors.grey);
  });

  testWidgets('falls back to the theme primary color for the current stop', (
    tester,
  ) async {
    const primary = Color(0xFF123456);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.light(primary: primary),
        ),
        home: const Scaffold(body: DeliveryPath(locations: locations)),
      ),
    );

    final current = tester.widget<LocationWidget>(
      find.byType(LocationWidget).at(1),
    );
    expect(current.color, primary);
  });

  testWidgets('applies per-state text styles', (tester) async {
    const style = TextStyle(fontWeight: FontWeight.bold);
    await tester.pumpWidget(
      _wrap(const DeliveryPath(locations: locations, currentStyle: style)),
    );

    expect(tester.widget<Text>(find.text('B')).style, style);
    expect(tester.widget<Text>(find.text('A')).style, isNull);
  });

  testWidgets('uses the per-state icons by default', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DeliveryPath(
          locations: locations,
          completedIcon: HugeIcons.strokeRoundedCheckmarkCircle02,
          currentIcon: HugeIcons.strokeRoundedTruck,
          pendingIcon: HugeIcons.strokeRoundedClock01,
        ),
      ),
    );

    final rows = tester
        .widgetList<LocationWidget>(find.byType(LocationWidget))
        .toList();

    expect(rows[0].icon, HugeIcons.strokeRoundedCheckmarkCircle02);
    expect(rows[1].icon, HugeIcons.strokeRoundedTruck);
    expect(rows[2].icon, HugeIcons.strokeRoundedClock01);
  });

  testWidgets('a Location.icon overrides the per-state icon', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DeliveryPath(
          locations: [
            Location(
              name: 'A',
              state: LocationState.completed,
              icon: HugeIcons.strokeRoundedHome01,
            ),
            Location(name: 'B', state: LocationState.completed),
          ],
        ),
      ),
    );

    final rows = tester
        .widgetList<LocationWidget>(find.byType(LocationWidget))
        .toList();

    expect(rows[0].icon, HugeIcons.strokeRoundedHome01);
    expect(rows[1].icon, HugeIcons.strokeRoundedCheck);
  });

  testWidgets('passes iconColor and iconSize through to the marker', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const DeliveryPath(
          locations: locations,
          iconColor: Colors.black,
          iconSize: 16,
        ),
      ),
    );

    final icon = tester.widget<HugeIcon>(find.byType(HugeIcon).first);
    expect(icon.color, Colors.black);
    expect(icon.size, 16);
  });

  testWidgets('connector stays unbroken when a long description is open', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        DeliveryPath(
          locations: [
            Location(
              name: 'A',
              description: 'long text ' * 60,
              state: LocationState.completed,
            ),
            const Location(name: 'B', state: LocationState.pending),
          ],
        ),
      ),
    );
    final marker = find.byType(HugeIcon).first;
    final markerTop = tester.getTopLeft(marker);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(marker), markerTop);

    // Each row has one segment above its marker and one below it.
    final connectors = find.byType(Connector);
    expect(connectors, findsNWidgets(4));
    expect(
      tester.getRect(connectors.at(1)).bottom,
      tester.getRect(connectors.at(2)).top,
    );
    expect(tester.getSize(connectors.at(1)).height, greaterThan(16));
  });

  testWidgets('default icon color contrasts with the marker', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const DeliveryPath(
          locations: [
            Location(name: 'A', state: LocationState.completed),
            Location(name: 'B', state: LocationState.pending),
          ],
          completedColor: Colors.yellow,
          pendingColor: Colors.indigo,
        ),
      ),
    );

    final icons = tester.widgetList<HugeIcon>(find.byType(HugeIcon)).toList();
    expect(icons[0].color, Colors.black);
    expect(icons[1].color, Colors.white);
  });

  testWidgets('exposes the expanded state to screen readers', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: locations)));

    expect(
      tester.getSemantics(find.text('A')),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('A')),
      isSemantics(hasExpandedState: true, isExpanded: true),
    );
    expect(
      tester.getSemantics(find.text('B')),
      isSemantics(isButton: false, hasExpandedState: false),
    );
  });

  testWidgets('renders nothing for an empty list', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: [])));

    expect(find.byType(LocationWidget), findsNothing);
  });
}
