/// @docImport 'delivery_path.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart'
    show Colors, InkWell, Material, MaterialType, ThemeData;

import 'connector.dart';
import 'glow.dart';
import 'host_theme.dart';

/// A single stop of a [DeliveryPath]: a colored marker with an icon, the
/// connector lines on either side of it, and the location's text.
///
/// When [locationDescription] is set, the stop is tappable and toggles the
/// description under the title; a chevron marks it as expandable.
///
/// This is exposed so callers can build custom layouts; most users should use
/// [DeliveryPath] instead.
class LocationWidget extends StatefulWidget {
  /// The primary text shown next to the marker.
  final String locationTitle;

  /// An optional secondary line revealed under [locationTitle] when the stop
  /// is tapped.
  final String? locationDescription;

  /// The color of the marker and its connector lines.
  final Color color;

  /// Style applied to [locationTitle].
  final TextStyle? textStyle;

  /// Style applied to [locationDescription], on top of the theme's muted text
  /// color.
  final TextStyle? descriptionStyle;

  /// The most lines [locationTitle] may take before it is cut off with an
  /// ellipsis, or null to show all of it.
  final int? titleMaxLines;

  /// The HugeIcons icon data drawn inside the marker.
  final List<List<dynamic>> icon;

  /// A widget drawn inside the marker instead of [icon].
  ///
  /// It inherits the icon color and size, so a plain [Icon] works as is.
  final Widget? iconChild;

  /// The color of the icon inside the marker.
  ///
  /// When null, black or white is chosen to contrast with [color].
  final Color? iconColor;

  /// The size of the icon inside the marker.
  final double iconSize;

  /// The outline of the marker.
  final ShapeBorder markerShape;

  /// A widget shown after the title, such as a time or a button.
  final Widget? trailing;

  /// Whether this is the first stop; hides the connector before the marker.
  final bool first;

  /// Whether this is the last stop; hides the connector after the marker.
  final bool last;

  /// Whether the description starts expanded.
  final bool initiallyExpanded;

  /// What screen readers announce for the stop's state, such as "Completed".
  final String? stateLabel;

  /// Called when the stop is tapped, after any description has toggled.
  final VoidCallback? onTap;

  /// Called with the new state when the description opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// The direction the route runs in.
  final Axis axis;

  /// The width of the stop when [axis] is [Axis.horizontal].
  final double horizontalExtent;

  /// The width of the connector lines.
  final double connectorWidth;

  /// Whether the connector lines are dashed.
  final bool dashed;

  /// Whether a soft halo in [color] pulses around the marker.
  final bool glow;

  /// The space between the marker and the text.
  final double markerGap;

  /// The space before and after the stop in a vertical route.
  final double stopPadding;

  /// Creates a single stop of a delivery path.
  const LocationWidget({
    super.key,
    required this.locationTitle,
    required this.color,
    required this.icon,
    this.locationDescription,
    this.textStyle,
    this.descriptionStyle,
    this.titleMaxLines,
    this.iconChild,
    this.iconColor,
    this.iconSize = 24,
    this.markerShape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    this.trailing,
    this.first = false,
    this.last = false,
    this.initiallyExpanded = false,
    this.stateLabel,
    this.onTap,
    this.onExpansionChanged,
    this.axis = Axis.vertical,
    this.horizontalExtent = 120,
    this.connectorWidth = 2,
    this.dashed = false,
    this.glow = false,
    this.markerGap = 12,
    this.stopPadding = 16,
  });

  @override
  State<LocationWidget> createState() => _LocationWidgetState();
}

class _LocationWidgetState extends State<LocationWidget>
    with AutomaticKeepAliveClientMixin {
  static const double _markerPadding = 4;

  late bool _expanded = widget.initiallyExpanded;

  // In a lazy list, a stop the user opened or closed must survive scrolling
  // out of view.
  @override
  bool get wantKeepAlive => _expanded != widget.initiallyExpanded;

  bool get _hasDescription => widget.locationDescription != null;

  bool get _isVertical => widget.axis == Axis.vertical;

  double get _markerSize => widget.iconSize + _markerPadding * 2;

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 200);

  void _handleTap() {
    if (_hasDescription) {
      setState(() => _expanded = !_expanded);
      updateKeepAlive();
      widget.onExpansionChanged?.call(_expanded);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = HostTheme.of(context);
    final tappable = _hasDescription || widget.onTap != null;

    // Brings its own Material, so that the ink works whichever Material library
    // the app uses, or none. Material replaces the inherited text style; the
    // wrap below puts the app's own one back.
    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle.of(context).wrap(
        context,
        Semantics(
          container: true,
          button: tappable ? true : null,
          expanded: _hasDescription ? _expanded : null,
          value: widget.stateLabel,
          child: InkWell(
            onTap: tappable ? _handleTap : null,
            splashColor: theme.onSurface.withValues(alpha: 0.1),
            highlightColor: theme.onSurface.withValues(alpha: 0.05),
            hoverColor: theme.onSurface.withValues(alpha: 0.05),
            focusColor: theme.onSurface.withValues(alpha: 0.1),
            child: _isVertical
                ? _buildVertical(theme)
                : _buildHorizontal(theme),
          ),
        ),
      ),
    );
  }

  Widget _buildVertical(HostTheme theme) {
    // The text sizes the row and the rail stretches to match it, so the
    // connector stays unbroken however tall the text grows.
    return Stack(
      children: [
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _markerSize,
          child: Column(
            children: [
              SizedBox(
                height: widget.stopPadding,
                child: _buildConnector(visible: !widget.first),
              ),
              _buildMarker(),
              Expanded(child: _buildConnector(visible: !widget.last)),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: _markerSize + widget.markerGap,
            top: widget.stopPadding,
            bottom: widget.stopPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // At least as tall as the marker, so the title lines up with it.
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: _markerSize),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(child: _buildTitle()),
                    ?widget.trailing,
                    if (_hasDescription) _buildChevron(theme),
                  ],
                ),
              ),
              if (_hasDescription) _buildDescription(theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontal(HostTheme theme) {
    return SizedBox(
      width: widget.horizontalExtent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: _buildConnector(visible: !widget.first)),
              _buildMarker(),
              Expanded(child: _buildConnector(visible: !widget.last)),
            ],
          ),
          SizedBox(height: widget.markerGap),
          // Scrolls when the route's height is too small for an open
          // description.
          Flexible(
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 4,
                    children: [
                      Flexible(child: _buildTitle()),
                      if (_hasDescription) _buildChevron(theme),
                    ],
                  ),
                  ?widget.trailing,
                  if (_hasDescription) _buildDescription(theme),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnector({required bool visible}) {
    return Connector(
      axis: widget.axis,
      thickness: widget.connectorWidth,
      color: visible ? widget.color : null,
      dashed: widget.dashed,
    );
  }

  Widget _buildMarker() {
    final iconColor =
        widget.iconColor ??
        (ThemeData.estimateBrightnessForColor(widget.color) == Brightness.dark
            ? Colors.white
            : Colors.black);

    final marker = ExcludeSemantics(
      child: Container(
        width: _markerSize,
        height: _markerSize,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: widget.markerShape,
          color: widget.color,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: iconColor, size: widget.iconSize),
          child:
              widget.iconChild ??
              HugeIcon(
                icon: widget.icon,
                color: iconColor,
                size: widget.iconSize,
              ),
        ),
      ),
    );

    return widget.glow
        ? Glow(color: widget.color, shape: widget.markerShape, child: marker)
        : marker;
  }

  Widget _buildTitle() {
    return Text(
      widget.locationTitle,
      style: widget.textStyle,
      textAlign: _isVertical ? null : TextAlign.center,
      maxLines: widget.titleMaxLines,
      overflow: widget.titleMaxLines == null ? null : TextOverflow.ellipsis,
    );
  }

  Widget _buildChevron(HostTheme theme) {
    return ExcludeSemantics(
      child: AnimatedRotation(
        turns: _expanded ? 0.5 : 0,
        duration: _duration,
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedArrowDown01,
          color: theme.onSurfaceVariant,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildDescription(HostTheme theme) {
    return AnimatedSize(
      duration: _duration,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: double.infinity,
        child: _expanded
            ? Text(
                widget.locationDescription!,
                textAlign: _isVertical ? null : TextAlign.center,
                style: TextStyle(color: theme.onSurfaceVariant)
                    .merge(widget.descriptionStyle),
              )
            : null,
      ),
    );
  }
}
