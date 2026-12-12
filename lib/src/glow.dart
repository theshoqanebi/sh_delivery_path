import 'package:flutter/widgets.dart';

/// A soft halo that pulses around [child].
///
/// The halo takes no space in the layout. It holds still when the system asks
/// for reduced motion.
class Glow extends StatefulWidget {
  /// Creates a halo following the outline of [shape].
  const Glow({
    super.key,
    required this.color,
    required this.shape,
    required this.child,
  });

  /// The color of the halo.
  final Color color;

  /// The outline the halo spreads from.
  final ShapeBorder shape;

  /// The widget drawn over the halo.
  final Widget child;

  @override
  State<Glow> createState() => _GlowState();
}

class _GlowState extends State<Glow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    value: 1,
  );

  late final Animation<double> _strength = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps each frame of the pulse from repainting the rest of the route.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _strength,
        builder: (context, child) {
          final strength = _strength.value;
          return DecoratedBox(
            decoration: ShapeDecoration(
              shape: widget.shape,
              shadows: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.25 + 0.4 * strength),
                  blurRadius: 6 + 8 * strength,
                  spreadRadius: 1 + 2 * strength,
                ),
              ],
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
