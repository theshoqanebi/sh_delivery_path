// Flutter's Material library is moving from the framework to `material_ui`.
// The two do not share a `Theme`, so a widget has to look for whichever one the
// host app uses. Drop the framework import once Flutter removes it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as framework;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material_ui;

/// The few theme colors this package needs, read from the host app's theme.
class HostTheme {
  const HostTheme._({
    required this.primary,
    required this.onSurface,
    required this.onSurfaceVariant,
  });

  /// Reads the nearest Material theme above [context], from either library.
  factory HostTheme.of(BuildContext context) {
    var usesMaterialUi = false;
    context.visitAncestorElements((element) {
      usesMaterialUi = element.widget is material_ui.Theme;
      return !usesMaterialUi && element.widget is! framework.Theme;
    });

    if (usesMaterialUi) {
      final scheme = material_ui.Theme.of(context).colorScheme;
      return HostTheme._(
        primary: scheme.primary,
        onSurface: scheme.onSurface,
        onSurfaceVariant: scheme.onSurfaceVariant,
      );
    }

    final scheme = framework.Theme.of(context).colorScheme;
    return HostTheme._(
      primary: scheme.primary,
      onSurface: scheme.onSurface,
      onSurfaceVariant: scheme.onSurfaceVariant,
    );
  }

  /// The theme's primary color.
  final Color primary;

  /// The theme's main content color.
  final Color onSurface;

  /// The theme's muted content color.
  final Color onSurfaceVariant;
}
