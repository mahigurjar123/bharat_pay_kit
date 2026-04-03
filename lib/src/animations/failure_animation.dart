/// Animated failure/X widget for bharat_pay_kit.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';



/// Shows an animated X icon: first scales in (elastic), then shakes.
///
/// Used by [BharatPayStatusWidget] and [FailureAnimationWidget] to give
/// clear visual feedback when a payment fails.
class FailureAnimationWidget extends StatefulWidget {
  /// The size of the widget.
  final double size;

  /// The X icon color (defaults to white).
  final Color color;

  /// Creates a [FailureAnimationWidget].
  const FailureAnimationWidget({
    super.key,
    this.size = 80,
    this.color = Colors.white,
  });

  @override
  State<FailureAnimationWidget> createState() => _FailureAnimationWidgetState();
}

class _FailureAnimationWidgetState extends State<FailureAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Scale from 0 → 1 in first 400 ms
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.44, curve: Curves.elasticOut),
      ),
    );

    // Shake (oscillate) in remaining 500 ms
    _shakeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.44, 1.0, curve: Curves.linear),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _shakeOffset(double t) {
    // 3 oscillations over the shake phase
    return math.sin(t * math.pi * 3) * 8.0;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shake = _shakeOffset(_shakeAnim.value);
        return Transform.translate(
          offset: Offset(shake, 0),
          child: Transform.scale(
            scale: _scaleAnim.value,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color.withAlpha(50),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                color: widget.color,
                size: widget.size * 0.5,
              ),
            ),
          ),
        );
      },
    );
  }
}
