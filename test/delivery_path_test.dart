import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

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
        theme: ThemeData(colorScheme: const ColorScheme.light(primary: primary)),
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

  testWidgets('renders nothing for an empty list', (tester) async {
    await tester.pumpWidget(_wrap(const DeliveryPath(locations: [])));

    expect(find.byType(LocationWidget), findsNothing);
  });
}
