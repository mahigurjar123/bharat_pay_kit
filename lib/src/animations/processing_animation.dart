/// Spinning gradient arc animation for payment processing state.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/bharat_pay_colors.dart';

/// A continuously rotating gradient arc that indicates payment processing.
///
/// Renders a 270° gradient arc that completes one full rotation per second.
/// Sized at 48×48 logical pixels by default.
class ProcessingAnimationWidget extends StatefulWidget {
  /// The diameter of the spinner.
  final double size;

  /// The stroke width of the arc.
  final double strokeWidth;

  /// Creates a [ProcessingAnimationWidget].
  const ProcessingAnimationWidget({
    super.key,
    this.size = 48,
    this.strokeWidth = 4,
  });

  @override
  State<ProcessingAnimationWidget> createState() =>
      _ProcessingAnimationWidgetState();
}

class _ProcessingAnimationWidgetState extends State<ProcessingAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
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
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ArcPainter(
            progress: _controller.value,
            strokeWidth: widget.strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  const _ArcPainter({required this.progress, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    final startAngle = 2 * math.pi * progress - math.pi / 2;
    const sweepAngle = 3 * math.pi / 2; // 270 degrees

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [BharatPayColors.primary, BharatPayColors.accent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.progress != progress;
}
