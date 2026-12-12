import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart' show Colors;

import 'host_theme.dart';
import 'location.dart';
import 'location_state.dart';
import 'location_state_style.dart';
import 'location_widget.dart';

/// Builds a widget for one stop of a [DeliveryPath], or null for none.
typedef LocationWidgetBuilder = Widget? Function(
  BuildContext context,
  Location location,
);

/// A list of delivery stops, each drawn as a colored marker joined to its
/// neighbours by a connecting line.
///
/// Tapping a stop that has a [Location.description] toggles it under the name.
///
/// Colors, text styles, and icons can be customised per [LocationState], and
/// a single stop can override its icon via [Location.icon].
/// When a color is omitted, [currentColor] falls back to the theme's primary
/// color, [completedColor] to green, and [pendingColor] to grey.
///
/// By default every stop is built at once and the route takes the space it
/// needs. For long routes set [scrollable], which builds stops as they scroll
/// into view.
class DeliveryPath extends StatelessWidget {
  /// The stops to render, in route order.
  final List<Location> locations;

  /// Text style for the name of a [LocationState.pending] stop.
  final TextStyle? pendingStyle;

  /// Text style for the name of a [LocationState.current] stop.
  final TextStyle? currentStyle;

  /// Text style for the name of a [LocationState.completed] stop.
  final TextStyle? completedStyle;

  /// Text style for every stop's [Location.description], applied on top of the
  /// theme's muted text color.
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

  /// Styles for any [LocationState], including its screen reader label.
  ///
  /// These win over the `pending*`, `current*` and `completed*` properties.
  final Map<LocationState, LocationStateStyle> stateStyles;

  /// The color of the icon drawn inside every marker.
  ///
  /// When null, black or white is chosen per marker to contrast with its color.
  final Color? iconColor;

  /// The size of the icon drawn inside every marker.
  final double iconSize;

  /// Builds the content of a stop's marker in place of its HugeIcons icon.
  ///
  /// It inherits the icon color and size, so a plain [Icon] works as is.
  /// Return null to keep the stop's normal icon.
  final LocationWidgetBuilder? iconBuilder;

  /// Builds a widget shown after a stop's name, such as a time or a button.
  final LocationWidgetBuilder? trailingBuilder;

  /// Called when a stop is tapped, after any description has toggled.
  final ValueChanged<Location>? onLocationTap;

  /// Called when a stop's description opens or closes.
  final void Function(Location location, bool expanded)? onExpansionChanged;

  /// The most lines a stop's name may take before it is cut off with an
  /// ellipsis, or null to show all of it.
  final int? nameMaxLines;

  /// The direction the route runs in.
  ///
  /// A horizontal route is as wide as its stops, so either set [scrollable] or
  /// place it in a horizontal scroll view if it may not fit.
  final Axis axis;

  /// The width of each stop when [axis] is [Axis.horizontal].
  final double horizontalExtent;

  /// The width of the connector lines.
  final double connectorWidth;

  /// The space between a marker and its text.
  final double markerGap;

  /// The space before and after each stop in a vertical route.
  final double stopPadding;

  /// The outline of every marker.
  ///
  /// To round the corners of some markers differently, set
  /// [LocationStateStyle.markerRadius] or [Location.markerRadius].
  final ShapeBorder markerShape;

  /// Whether the route scrolls by itself and builds its stops lazily.
  ///
  /// It then needs a bounded size, for example from an [Expanded] or a
  /// [SizedBox], like any [ListView].
  final bool scrollable;

  /// Controls the scroll position when [scrollable] is true.
  final ScrollController? controller;

  /// The space around the route, inside the scroll view if there is one.
  final EdgeInsetsGeometry padding;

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
    this.stateStyles = const {},
    this.iconColor,
    this.iconSize = 24,
    this.iconBuilder,
    this.trailingBuilder,
    this.onLocationTap,
    this.onExpansionChanged,
    this.nameMaxLines,
    this.axis = Axis.vertical,
    this.horizontalExtent = 120,
    this.connectorWidth = 2,
    this.markerGap = 12,
    this.stopPadding = 16,
    this.markerShape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    this.scrollable = false,
    this.controller,
    this.padding = EdgeInsets.zero,
  }) : assert(
         controller == null || scrollable,
         'A controller only has an effect when scrollable is true.',
       );

  @override
  Widget build(BuildContext context) {
    final primary = HostTheme.of(context).primary;
    final locale = Localizations.maybeLocaleOf(context);

    if (scrollable) {
      return ListView.builder(
        scrollDirection: axis,
        controller: controller,
        padding: padding,
        itemCount: locations.length,
        findChildIndexCallback: (key) {
          final index = locations.indexWhere((l) => _keyOf(l) == key);
          return index < 0 ? null : index;
        },
        itemBuilder: (context, index) =>
            _buildStop(context, index, primary, locale),
      );
    }

    final vertical = axis == Axis.vertical;
    return Padding(
      padding: padding,
      child: Flex(
        direction: axis,
        mainAxisSize: vertical ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: vertical
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < locations.length; i++)
            _buildStop(context, i, primary, locale),
        ],
      ),
    );
  }

  static Key? _keyOf(Location location) {
    final id = location.id;
    return id == null ? null : ValueKey<Object>(id);
  }

  Widget _buildStop(
    BuildContext context,
    int index,
    Color primary,
    Locale? locale,
  ) {
    final location = locations[index];
    final state = location.state;
    final style = stateStyles[state];
    final (color, textStyle, icon) = _defaultsFor(state, primary);
    final radius = location.markerRadius ?? style?.markerRadius;
    final onLocationTap = this.onLocationTap;
    final onExpansionChanged = this.onExpansionChanged;

    return LocationWidget(
      key: _keyOf(location),
      locationTitle: location.name,
      locationDescription: location.description,
      textStyle: style?.textStyle ?? textStyle,
      descriptionStyle: descriptionStyle,
      titleMaxLines: nameMaxLines,
      color: style?.color ?? color,
      icon: location.icon ?? style?.icon ?? icon,
      iconChild: iconBuilder?.call(context, location),
      iconColor: iconColor,
      iconSize: iconSize,
      markerShape: radius == null
          ? markerShape
          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      trailing: trailingBuilder?.call(context, location),
      first: index == 0,
      last: index == locations.length - 1,
      initiallyExpanded: location.initiallyExpanded,
      stateLabel: style?.label ?? defaultStateLabel(state, locale),
      onTap: onLocationTap == null ? null : () => onLocationTap(location),
      onExpansionChanged: onExpansionChanged == null
          ? null
          : (expanded) => onExpansionChanged(location, expanded),
      axis: axis,
      horizontalExtent: horizontalExtent,
      connectorWidth: connectorWidth,
      dashed: style?.dashed ?? false,
      glow: style?.glow ?? false,
      markerGap: markerGap,
      stopPadding: stopPadding,
    );
  }

  (Color, TextStyle?, List<List<dynamic>>) _defaultsFor(
    LocationState state,
    Color primary,
  ) {
    return switch (state) {
      LocationState.pending => (
        pendingColor ?? Colors.grey.shade600,
        pendingStyle,
        pendingIcon,
      ),
      LocationState.current => (
        currentColor ?? primary,
        currentStyle,
        currentIcon,
      ),
      LocationState.completed => (
        completedColor ?? Colors.green.shade700,
        completedStyle,
        completedIcon,
      ),
      LocationState.failed => (
        Colors.red.shade700,
        null,
        HugeIcons.strokeRoundedAlert02,
      ),
      LocationState.delayed => (
        Colors.orange.shade800,
        null,
        HugeIcons.strokeRoundedClock04,
      ),
      LocationState.cancelled => (
        Colors.blueGrey,
        null,
        HugeIcons.strokeRoundedCancel01,
      ),
      LocationState.returned => (
        Colors.teal.shade700,
        null,
        HugeIcons.strokeRoundedDeliveryReturn01,
      ),
    };
  }
}
