/// The progress state of a single [Location] along a delivery path.
enum LocationState {
  /// The delivery has not reached this location yet.
  pending,

  /// The delivery is currently at this location.
  current,

  /// The delivery has already passed through this location.
  completed,
}
