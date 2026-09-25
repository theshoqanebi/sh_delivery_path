import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import 'location.dart';
import 'location_state.dart';
import 'location_widget.dart';

/// A vertical list of delivery stops, each drawn as a colored marker joined
/// to its neighbours by a connecting line.
///
/// Tapping a stop that has a [Location.description] toggles it under the name.
///
/// Colors, text styles, and icons can be customised per [LocationState], and
/// a single stop can override its icon via [Location.icon].
/// When a color is omitted, [currentColor] falls back to the theme's primary
/// color, [completedColor] to green, and [pendingColor] to grey.
class DeliveryPath extends StatelessWidget {
  /// The stops to render, in route order.
  final List<Location> locations;

  /// Text style for the name of a [LocationState.pending] stop.
  final TextStyle? pendingStyle;

  /// Text style for the name of a [LocationState.current] stop.
  final TextStyle? currentStyle;

  /// Text style for the name of a [LocationState.completed] stop.
  final TextStyle? completedStyle;

  /// Text style for every stop's [Location.description].
  final TextStyle? descriptionStyle;

  /// Marker color for [LocationState.pending] stops.
  final Color? pendingColor;

  /// Marker color for [LocationState.current] stops.
  final Color? currentColor;

  /// Marker color for [LocationState.completed] stops.
  final Color? completedColor;

  /// HugeIcons icon for [LocationState.pending] stops.
  ///
  /// Overridden per stop by [Location.icon].
  final List<List<dynamic>> pendingIcon;

  /// HugeIcons icon for [LocationState.current] stops.
  ///
  /// Overridden per stop by [Location.icon].
  final List<List<dynamic>> currentIcon;

  /// HugeIcons icon for [LocationState.completed] stops.
  ///
  /// Overridden per stop by [Location.icon].
  final List<List<dynamic>> completedIcon;

  /// The color of the icon drawn inside every marker.
  final Color iconColor;

  /// The size of the icon drawn inside every marker.
  final double iconSize;

  /// Creates a delivery path for the given [locations].
  const DeliveryPath({
    super.key,
    required this.locations,
    this.pendingColor,
    this.currentColor,
    this.completedColor,
    this.pendingStyle,
    this.currentStyle,
    this.completedStyle,
    this.descriptionStyle,
    this.pendingIcon = HugeIcons.strokeRoundedComingSoon02,
    this.currentIcon = HugeIcons.strokeRoundedDeliveredSent,
    this.completedIcon = HugeIcons.strokeRoundedCheck,
    this.iconColor = Colors.white,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: List.generate(locations.length, (index) {
        final location = locations[index];

        return LocationWidget(
          locationTitle: location.name,
          locationDescription: location.description,
          textStyle: _getStyle(location.state),
          descriptionStyle: descriptionStyle,
          color: _getColor(location.state, theme),
          icon: location.icon ?? _getIcon(location.state),
          iconColor: iconColor,
          iconSize: iconSize,
          first: index == 0,
          last: index == locations.length - 1,
        );
      }),
    );
  }

  Color _getColor(LocationState state, ThemeData theme) {
    switch (state) {
      case LocationState.pending:
        return pendingColor ?? Colors.grey;

      case LocationState.current:
        return currentColor ?? theme.colorScheme.primary;

      case LocationState.completed:
        return completedColor ?? Colors.green;
    }
  }

  TextStyle? _getStyle(LocationState state) {
    switch (state) {
      case LocationState.pending:
        return pendingStyle;

      case LocationState.current:
        return currentStyle;

      case LocationState.completed:
        return completedStyle;
    }
  }

  List<List<dynamic>> _getIcon(LocationState state) {
    switch (state) {
      case LocationState.pending:
        return pendingIcon;

      case LocationState.current:
        return currentIcon;

      case LocationState.completed:
        return completedIcon;
    }
  }
}
