import 'package:flutter/widgets.dart';

/// One segment of the line joining two markers.
class Connector extends StatelessWidget {
  /// Creates a segment running along [axis].
  const Connector({
    super.key,
    required this.axis,
    required this.thickness,
    required this.color,
    this.dashed = false,
  });

  /// The direction the line runs in.
  final Axis axis;

  /// The width of the line.
  final double thickness;

  /// The color of the line, or null to leave its space empty.
  final Color? color;

  /// Whether to draw dashes instead of a solid line.
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return SizedBox(
      width: axis == Axis.vertical ? thickness : null,
      height: axis == Axis.horizontal ? thickness : null,
      child: color == null
          ? null
          : CustomPaint(
              painter: _ConnectorPainter(
                axis: axis,
                color: color,
                dashed: dashed,
              ),
            ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.axis,
    required this.color,
    required this.dashed,
  });

  static const double _dash = 4;

  final Axis axis;
  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (!dashed) {
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }

    canvas.clipRect(Offset.zero & size);
    final length = axis == Axis.vertical ? size.height : size.width;
    // Starting half a gap in keeps the rhythm across neighbouring segments.
    for (var at = _dash / 2; at < length; at += _dash * 2) {
      canvas.drawRect(
        axis == Axis.vertical
            ? Rect.fromLTWH(0, at, size.width, _dash)
            : Rect.fromLTWH(at, 0, _dash, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.axis != axis || old.color != color || old.dashed != dashed;
}
