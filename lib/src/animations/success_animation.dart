/// Animated checkmark widget for payment success state.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';



/// Draws an animated checkmark on a circular background.
///
/// The stroke is drawn progressively (0 → full) over 800 ms using a
/// [CustomPainter]. The animation starts automatically in [initState].
class SuccessAnimationWidget extends StatefulWidget {
  /// The size of the animated checkmark widget.
  final double size;

  /// The stroke color of the checkmark (defaults to white).
  final Color color;

  /// Creates a [SuccessAnimationWidget].
  const SuccessAnimationWidget({
    super.key,
    this.size = 80,
    this.color = Colors.white,
  });

  @override
  State<SuccessAnimationWidget> createState() => _SuccessAnimationWidgetState();
}

class _SuccessAnimationWidgetState extends State<SuccessAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) => CustomPaint(
          painter: _CheckmarkPainter(
            progress: _animation.value,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Circle background
    final bgPaint = Paint()
      ..color = color.withAlpha(50)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    if (progress <= 0) return;

    // Checkmark path
    final checkPaint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final p1 = Offset(size.width * 0.25, size.height * 0.52);
    final p2 = Offset(size.width * 0.45, size.height * 0.70);
    final p3 = Offset(size.width * 0.75, size.height * 0.35);

    final totalLength = _segmentLength(p1, p2) + _segmentLength(p2, p3);
    final drawn = totalLength * progress;

    final path = Path();
    final seg1 = _segmentLength(p1, p2);
    if (drawn <= seg1) {
      final t = drawn / seg1;
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    } else {
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      final rem = drawn - seg1;
      final seg2 = _segmentLength(p2, p3);
      final t = (rem / seg2).clamp(0.0, 1.0);
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * t,
        p2.dy + (p3.dy - p2.dy) * t,
      );
    }

    canvas.drawPath(path, checkPaint);
  }

  double _segmentLength(Offset a, Offset b) {
    return math.sqrt(math.pow(b.dx - a.dx, 2) + math.pow(b.dy - a.dy, 2));
  }

  @override
  bool shouldRepaint(_CheckmarkPainter old) => old.progress != progress;
}
