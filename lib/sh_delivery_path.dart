/// A Flutter widget that renders a vertical delivery route: a list of
/// locations, each in a pending, current, or completed state, joined by a
/// connecting line.
///
/// ```dart
/// import 'package:sh_delivery_path/sh_delivery_path.dart';
///
/// DeliveryPath(
///   locations: const [
///     Location(name: 'Warehouse', state: LocationState.completed),
///     Location(name: 'Sorting hub', state: LocationState.current),
///     Location(name: 'Customer', state: LocationState.pending),
///   ],
/// )
/// ```
library;

export 'src/delivery_path.dart';
export 'src/location.dart';
export 'src/location_state.dart';
export 'src/location_state_style.dart' show LocationStateStyle;
export 'src/location_widget.dart';
