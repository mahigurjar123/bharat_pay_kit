/// Shimmer loading placeholder widget for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Wraps a child widget with a looping shimmer effect to indicate loading.
///
/// Use [ShimmerLoader.box] for a quick rectangular placeholder:
///
/// ```dart
/// ShimmerLoader.box(width: 200, height: 48, borderRadius: 12)
/// ```
///
/// Or wrap any custom widget:
///
/// ```dart
/// ShimmerLoader(child: MySkeletonWidget())
/// ```
class ShimmerLoader extends StatelessWidget {
  /// The widget to apply the shimmer effect to.
  final Widget child;

  /// Base (dark) color of the shimmer wave.
  final Color baseColor;

  /// Highlight (light) color of the shimmer wave.
  final Color highlightColor;

  /// Period of one shimmer cycle (defaults to 1500 ms).
  final Duration period;

  /// Creates a [ShimmerLoader] wrapping [child].
  const ShimmerLoader({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFE0E0E0),
    this.highlightColor = const Color(0xFFF5F5F5),
    this.period = const Duration(milliseconds: 1500),
  });

  /// Creates a simple rectangular shimmer placeholder.
  ///
  /// [width] and [height] define the size; [borderRadius] rounds the corners.
  factory ShimmerLoader.box({
    Key? key,
    required double width,
    required double height,
    double borderRadius = 8,
    Color baseColor = const Color(0xFFE0E0E0),
    Color highlightColor = const Color(0xFFF5F5F5),
  }) {
    return ShimmerLoader(
      key: key,
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: period,
      child: child,
    );
  }
}
