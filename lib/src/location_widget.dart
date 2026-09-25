import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// A single row of a [DeliveryPath]: a colored marker with an icon, the
/// connector lines above and below it, and the location's text.
///
/// When [locationDescription] is set, the row is tappable and toggles the
/// description under the title.
///
/// This is exposed so callers can build custom layouts; most users should use
/// [DeliveryPath] instead.
class LocationWidget extends StatefulWidget {
  /// The primary text shown next to the marker.
  final String locationTitle;

  /// An optional secondary line revealed under [locationTitle] when the row
  /// is tapped.
  final String? locationDescription;

  /// The color of the marker and its connector lines.
  final Color color;

  /// Style applied to [locationTitle].
  final TextStyle? textStyle;

  /// Style applied to [locationDescription].
  final TextStyle? descriptionStyle;

  /// The HugeIcons icon data drawn inside the marker.
  final List<List<dynamic>> icon;

  /// The color of the icon inside the marker.
  final Color iconColor;

  /// The size of the icon inside the marker.
  final double iconSize;

  /// Whether this is the first row; hides the connector above the marker.
  final bool first;

  /// Whether this is the last row; hides the connector below the marker.
  final bool last;

  /// Whether the description starts expanded.
  final bool initiallyExpanded;

  /// Creates a single row of a delivery path.
  const LocationWidget({
    super.key,
    required this.locationTitle,
    required this.color,
    required this.icon,
    this.locationDescription,
    this.textStyle,
    this.descriptionStyle,
    this.iconColor = Colors.white,
    this.iconSize = 24,
    this.first = false,
    this.last = false,
    this.initiallyExpanded = false,
  });

  @override
  State<LocationWidget> createState() => _LocationWidgetState();
}

class _LocationWidgetState extends State<LocationWidget> {
  late bool _expanded = widget.initiallyExpanded;

  bool get _hasDescription => widget.locationDescription != null;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final color = widget.color;

    return InkWell(
      onTap: _hasDescription ? _toggle : null,
      child: SizedBox(
        width: double.maxFinite,
        child: Row(
          spacing: 12,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                widget.first
                    ? const SizedBox(height: 16)
                    : Container(width: 2, height: 16, color: color),
                Container(
                  padding: const EdgeInsets.all(4),
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: color,
                  ),
                  child: HugeIcon(
                    icon: widget.icon,
                    color: widget.iconColor,
                    size: widget.iconSize,
                  ),
                ),
                widget.last
                    ? const SizedBox(height: 16)
                    : Container(width: 2, height: 16, color: color),
              ],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.locationTitle,
                    style: widget.textStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_hasDescription)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.topCenter,
                      child: _expanded
                          ? Text(
                              widget.locationDescription!,
                              style: widget.descriptionStyle,
                            )
                          : const SizedBox(width: double.maxFinite),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
