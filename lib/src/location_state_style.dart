/// @docImport 'delivery_path.dart';
/// @docImport 'location.dart';
library;

import 'package:flutter/widgets.dart';

import 'location_state.dart';

/// How [DeliveryPath] presents the stops in one [LocationState].
///
/// Anything left null keeps its default.
@immutable
class LocationStateStyle {
  /// Creates a style for one state.
  const LocationStateStyle({
    this.color,
    this.textStyle,
    this.icon,
    this.markerRadius,
    this.label,
    this.dashed = false,
    this.glow = false,
  }) : assert(markerRadius == null || markerRadius >= 0);

  /// The color of the marker and its connector lines.
  final Color? color;

  /// The text style of the stop's name.
  final TextStyle? textStyle;

  /// The HugeIcons icon inside the marker.
  final List<List<dynamic>>? icon;

  /// The corner radius of the marker, in place of [DeliveryPath.markerShape].
  ///
  /// Zero gives a square, and half the marker's size or more gives a circle.
  /// Overridden per stop by [Location.markerRadius].
  final double? markerRadius;

  /// What screen readers announce for the state, such as "Completed".
  ///
  /// The defaults cover English and Arabic, following the app's locale, and
  /// fall back to English. Set this to support other languages.
  final String? label;

  /// Whether the connector lines are dashed.
  final bool dashed;

  /// Whether a soft halo in the marker's color pulses around the marker.
  ///
  /// It holds still when the system asks for reduced motion. The halo reaches
  /// past the marker, so leave some padding around a route that is clipped,
  /// such as one inside a scroll view.
  ///
  /// The pulse never ends, so in widget tests use `pump` instead of
  /// `pumpAndSettle` while a glowing stop is visible.
  final bool glow;
}

/// The built-in screen reader label for [state] in [locale].
String defaultStateLabel(LocationState state, Locale? locale) {
  if (locale?.languageCode == 'ar') {
    return switch (state) {
      LocationState.pending => 'قيد الانتظار',
      LocationState.current => 'الموقع الحالي',
      LocationState.completed => 'مكتمل',
      LocationState.failed => 'فشل',
      LocationState.delayed => 'متأخر',
      LocationState.cancelled => 'ملغى',
      LocationState.returned => 'مرتجع',
    };
  }
  return switch (state) {
    LocationState.pending => 'Pending',
    LocationState.current => 'Current',
    LocationState.completed => 'Completed',
    LocationState.failed => 'Failed',
    LocationState.delayed => 'Delayed',
    LocationState.cancelled => 'Cancelled',
    LocationState.returned => 'Returned',
  };
}
