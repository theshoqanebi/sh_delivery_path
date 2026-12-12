import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// The Tigris from Baghdad to Basra, filled in as far as the parcel has come.
///
/// It is a map, so it keeps its orientation in right-to-left languages.
class RiverMap extends StatelessWidget {
  const RiverMap({
    super.key,
    required this.cities,
    required this.progress,
    required this.color,
    required this.parcelColor,
  });

  /// The names of the four cities, from north to south.
  final List<String> cities;

  /// How far the parcel is, counted in cities.
  final double progress;

  /// The color of the river and its labels.
  final Color color;

  /// The color inside the parcel's dot.
  final Color parcelColor;

  @override
  Widget build(BuildContext context) {
    // The route below the map says the same in words.
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 1400),
        curve: Curves.easeInOutCubic,
        builder: (context, progress, _) => CustomPaint(
          size: Size.infinite,
          painter: _RiverPainter(
            cities: cities,
            progress: progress,
            color: color,
            parcelColor: parcelColor,
            labelStyle: DefaultTextStyle.of(context).style
                .copyWith(color: color, fontSize: 13, height: 1.2),
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            labelDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _RiverPainter extends CustomPainter {
  _RiverPainter({
    required this.cities,
    required this.progress,
    required this.color,
    required this.parcelColor,
    required this.labelStyle,
    required this.textScaler,
    required this.labelDirection,
  });

  final List<String> cities;
  final double progress;
  final Color color;
  final Color parcelColor;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final TextDirection labelDirection;

  // One list per reach between two cities, each starting where the last ended.
  // Placed roughly by longitude and latitude, with the bends exaggerated.
  static const _reaches = [
    [
      Offset(0.05, 0.10),
      Offset(0.11, 0.30),
      Offset(0.20, 0.22),
      Offset(0.25, 0.44),
      Offset(0.33, 0.36),
      Offset(0.40, 0.48),
    ],
    [
      Offset(0.40, 0.48),
      Offset(0.48, 0.64),
      Offset(0.56, 0.50),
      Offset(0.62, 0.66),
      Offset(0.70, 0.62),
    ],
    [
      Offset(0.70, 0.62),
      Offset(0.77, 0.66),
      Offset(0.76, 0.84),
      Offset(0.85, 0.80),
      Offset(0.93, 0.92),
    ],
  ];

  /// The river through [points], as a smooth curve.
  Path _curve(List<Offset> points, Size size) {
    final p = [
      for (final o in points) Offset(o.dx * size.width, o.dy * size.height),
    ];
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length - 1; i++) {
      final before = p[i == 0 ? 0 : i - 1];
      final after = p[i + 2 < p.length ? i + 2 : p.length - 1];
      final c1 = p[i] + (p[i + 1] - before) / 6;
      final c2 = p[i + 1] - (after - p[i]) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p[i + 1].dx, p[i + 1].dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final reaches = <PathMetric>[
      for (final points in _reaches)
        _curve(points, size).computeMetrics().single,
    ];

    final river = Path();
    final travelled = Path();
    for (final (i, reach) in reaches.indexed) {
      river.addPath(reach.extractPath(0, reach.length), Offset.zero);
      final share = (progress - i).clamp(0.0, 1.0);
      if (share > 0) {
        travelled.addPath(
          reach.extractPath(0, reach.length * share),
          Offset.zero,
        );
      }
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      river,
      stroke
        ..strokeWidth = 16
        ..color = color.withValues(alpha: 0.2),
    );
    canvas.drawPath(
      travelled,
      stroke
        ..strokeWidth = 5
        ..color = color,
    );

    final points = [
      _reaches.first.first,
      for (final reach in _reaches) reach.last,
    ].map((o) => Offset(o.dx * size.width, o.dy * size.height)).toList();
    for (final (i, point) in points.indexed) {
      canvas.drawCircle(point, 5, Paint()..color = color);
      _paintLabel(canvas, cities[i], point, last: i == points.length - 1);
    }

    final reach = reaches[progress.floor().clamp(0, reaches.length - 1)];
    final share = progress >= reaches.length ? 1.0 : progress % 1;
    final parcel = reach.getTangentForOffset(reach.length * share)!.position;
    canvas
      ..drawCircle(parcel, 11, Paint()..color = color)
      ..drawCircle(parcel, 5, Paint()..color = parcelColor);
  }

  // The river runs down to the right, which leaves room above each city, and
  // below the last one's left.
  void _paintLabel(
    Canvas canvas,
    String name,
    Offset point, {
    required bool last,
  }) {
    final text = TextPainter(
      text: TextSpan(text: name, style: labelStyle),
      textDirection: labelDirection,
      textScaler: textScaler,
    )..layout();
    text.paint(
      canvas,
      last
          ? point + Offset(-text.width - 18, -text.height / 2 + 8)
          : point + Offset(14, -text.height - 8),
    );
    text.dispose();
  }

  @override
  bool shouldRepaint(_RiverPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.parcelColor != parcelColor ||
      old.cities != cities ||
      old.labelStyle != labelStyle ||
      old.textScaler != textScaler;
}
