import 'package:material_ui/material_ui.dart';

import 'journey.dart';

/// The Tigris: the color of a journey that is going well.
const water = Color(0xFF0F5C63);
const _saffron = Color(0xFFF0AE2E);
const _brick = Color(0xFFA93A2C);
const _palm = Color(0xFF2F6B3C);

const _ink = Color(0xFF14211F);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    fontFamily: 'Alexandria',
    colorScheme: ColorScheme.fromSeed(
      seedColor: water,
      brightness: brightness,
      surface: dark ? const Color(0xFF182B2D) : Colors.white,
    ),
  );
}

/// The color that fills the header for [status].
Color fieldColor(JourneyStatus status) => switch (status) {
  JourneyStatus.onTheWay => water,
  JourneyStatus.delayed => _saffron,
  JourneyStatus.failed => _brick,
  JourneyStatus.delivered => _palm,
};

/// The color of text on top of [fieldColor].
Color onFieldColor(JourneyStatus status) =>
    status == JourneyStatus.delayed ? _ink : Colors.white;

/// The color of [status] on the page background, lightened for dark themes.
Color routeColor(JourneyStatus status, Brightness brightness) {
  if (brightness == Brightness.light) return fieldColor(status);
  return switch (status) {
    JourneyStatus.onTheWay => const Color(0xFF5DBDBB),
    JourneyStatus.delayed => _saffron,
    JourneyStatus.failed => const Color(0xFFEB8A7B),
    JourneyStatus.delivered => const Color(0xFF7CC08A),
  };
}
