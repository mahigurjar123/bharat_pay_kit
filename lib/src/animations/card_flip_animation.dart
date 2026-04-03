/// Card flip animation helper for bharat_pay_kit.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Provides a 3-D horizontal card flip animation.
///
/// Used internally by [BharatPayCardWidget] to flip between the card front
/// and back faces.
class CardFlipAnimation {
  /// The underlying [AnimationController].
  final AnimationController controller;

  /// Animation driving the front face (0 → π/2).
  late final Animation<double> frontAnimation;

  /// Animation driving the back face (π/2 → π).
  late final Animation<double> backAnimation;

  /// Creates a [CardFlipAnimation] bound to [controller].
  CardFlipAnimation(this.controller) {
    frontAnimation = Tween<double>(begin: 0, end: math.pi / 2).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    backAnimation = Tween<double>(begin: math.pi / 2, end: math.pi).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  /// Returns `true` when the front face is visible.
  bool get isShowingFront => controller.value < 0.5;

  /// Flips to the back if front is showing, otherwise flips to the front.
  void flip() {
    if (isShowingFront) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  /// Builds a flippable widget pair from [front] and [back] faces.
  ///
  /// Uses [Transform] with a perspective matrix for a realistic 3-D effect.
  static Widget buildFlippable({
    required Widget front,
    required Widget back,
    required AnimationController controller,
  }) {
    final animation = CardFlipAnimation(controller);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final isFront = animation.isShowingFront;
        final angle = isFront
            ? animation.frontAnimation.value
            : animation.backAnimation.value;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001) // perspective
            ..rotateY(angle),
          child: isFront ? front : back,
        );
      },
    );
  }
}
