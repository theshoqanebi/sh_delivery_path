/// @docImport 'location.dart';
library;

/// The progress state of a single [Location] along a delivery path.
enum LocationState {
  /// The delivery has not reached this location yet.
  pending,

  /// The delivery is currently at this location.
  current,

  /// The delivery has already passed through this location.
  completed,

  /// The delivery was attempted at this location and did not succeed.
  failed,

  /// The delivery is running late for this location.
  delayed,

  /// This location was dropped from the route.
  cancelled,

  /// The delivery was sent back from this location.
  returned,
}
