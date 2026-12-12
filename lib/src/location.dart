import 'package:flutter/foundation.dart';

import 'location_state.dart';

/// A single stop along a delivery route.
@immutable
class Location {
  /// Identifies this stop when the list changes.
  ///
  /// Set a unique id on each stop if the route can be reordered, or have stops
  /// added or removed, so an open description stays with its stop.
  final Object? id;

  /// The name shown next to the stop's marker.
  final String name;

  /// An optional secondary line revealed under [name] when the stop is tapped.
  final String? description;

  /// The stop's progress along the route.
  final LocationState state;

  /// An optional HugeIcons icon for this stop's marker.
  ///
  /// When set, it overrides the per-state icon configured on `DeliveryPath`.
  final List<List<dynamic>>? icon;

  /// The corner radius of this stop's marker.
  ///
  /// Zero gives a square, and half the marker's size or more gives a circle.
  /// When set, it overrides the per-state radius and the shape configured on
  /// `DeliveryPath`.
  final double? markerRadius;

  /// Whether the [description] is open when the stop first appears.
  final bool initiallyExpanded;

  /// Creates a stop with the given [name] and [state].
  const Location({
    required this.name,
    required this.state,
    this.id,
    this.description,
    this.icon,
    this.markerRadius,
    this.initiallyExpanded = false,
  }) : assert(markerRadius == null || markerRadius >= 0);

  /// Returns a copy with the given fields replaced.
  ///
  /// Passing null keeps the current value, so this cannot clear a field.
  Location copyWith({
    Object? id,
    String? name,
    String? description,
    LocationState? state,
    List<List<dynamic>>? icon,
    double? markerRadius,
    bool? initiallyExpanded,
  }) {
    return Location(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      state: state ?? this.state,
      icon: icon ?? this.icon,
      markerRadius: markerRadius ?? this.markerRadius,
      initiallyExpanded: initiallyExpanded ?? this.initiallyExpanded,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Location &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.state == state &&
      other.icon == icon &&
      other.markerRadius == markerRadius &&
      other.initiallyExpanded == initiallyExpanded;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    state,
    icon,
    markerRadius,
    initiallyExpanded,
  );

  @override
  String toString() => 'Location($name, ${state.name})';
}
