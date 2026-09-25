import 'location_state.dart';

/// A single stop along a delivery route.
class Location {
  /// The name shown next to the stop's marker.
  final String name;

  /// An optional secondary line revealed under [name] when the stop is tapped.
  final String? description;

  /// Whether this stop is pending, current, or completed.
  final LocationState state;

  /// An optional HugeIcons icon for this stop's marker.
  ///
  /// When set, it overrides the per-state icon configured on `DeliveryPath`.
  final List<List<dynamic>>? icon;

  /// Creates a stop with the given [name] and [state].
  const Location({
    required this.name,
    required this.state,
    this.description,
    this.icon,
  });
}
