/// @docImport 'delivery_path.dart';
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
    this.label,
    this.dashed = false,
  });

  /// The color of the marker and its connector lines.
  final Color? color;

  /// The text style of the stop's name.
  final TextStyle? textStyle;

  /// The HugeIcons icon inside the marker.
  final List<List<dynamic>>? icon;

  /// What screen readers announce for the state, such as "Completed".
  ///
  /// The defaults cover English and Arabic, following the app's locale, and
  /// fall back to English. Set this to support other languages.
  final String? label;

  /// Whether the connector lines are dashed.
  final bool dashed;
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
