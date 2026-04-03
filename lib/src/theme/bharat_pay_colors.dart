/// BharatPayColors — centralized color palette for bharat_pay_kit.
library;

import 'package:flutter/material.dart';

/// Central color palette used across all bharat_pay_kit widgets.
///
/// All widget colors reference these constants — no hardcoded hex values
/// appear anywhere else in the package.
abstract final class BharatPayColors {
  // ─── Brand ───────────────────────────────────────────────────────────────

  /// Primary brand purple: `#6C63FF`.
  static const Color primary = Color(0xFF6C63FF);

  /// Secondary brand blue: `#3B82F6`.
  static const Color secondary = Color(0xFF3B82F6);

  /// Accent cyan: `#06B6D4`.
  static const Color accent = Color(0xFF06B6D4);

  // ─── Semantic ────────────────────────────────────────────────────────────

  /// Success green: `#10B981`.
  static const Color success = Color(0xFF10B981);

  /// Failure red: `#EF4444`.
  static const Color failure = Color(0xFFEF4444);

  /// Warning amber: `#F59E0B`.
  static const Color warning = Color(0xFFF59E0B);

  // ─── Surfaces ────────────────────────────────────────────────────────────

  /// Light surface: `#F8FAFC`.
  static const Color surface = Color(0xFFF8FAFC);

  /// Dark surface: `#1E293B`.
  static const Color surfaceDark = Color(0xFF1E293B);

  // ─── Text ────────────────────────────────────────────────────────────────

  /// Primary text (near-black): `#0F172A`.
  static const Color textPrimary = Color(0xFF0F172A);

  /// Secondary text (slate): `#64748B`.
  static const Color textSecondary = Color(0xFF64748B);

  // ─── Gateway Colors ──────────────────────────────────────────────────────

  /// Razorpay brand blue: `#3278F8`.
  static const Color gatewayRazorpay = Color(0xFF3278F8);

  /// Cashfree brand green: `#10B981`.
  static const Color gatewayCashfree = Color(0xFF10B981);

  /// PhonePe brand purple: `#5F259F`.
  static const Color gatewayPhonePe = Color(0xFF5F259F);

  /// Paytm brand dark-blue: `#002970`.
  static const Color gatewayPaytm = Color(0xFF002970);

  /// Google Pay blue: `#4285F4`.
  static const Color gatewayGpay = Color(0xFF4285F4);

  /// PayU orange: `#FF6B00`.
  static const Color gatewayPayU = Color(0xFFFF6B00);

  /// Stripe indigo: `#635BFF`.
  static const Color gatewayStripe = Color(0xFF635BFF);

  /// CCAvenue red: `#E31837`.
  static const Color gatewayCCAvenue = Color(0xFFE31837);

  /// Instamojo blue: `#2196F3`.
  static const Color gatewayInstamojo = Color(0xFF2196F3);

  /// UPI Generic violet: `#8B5CF6`.
  static const Color gatewayUpi = Color(0xFF8B5CF6);

  // ─── Gradients ───────────────────────────────────────────────────────────

  /// Primary button gradient: purple → blue.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// Card gradient: purple → blue → cyan.
  static const LinearGradient cardGradient = LinearGradient(
    colors: [primary, secondary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Success gradient: dark green → green.
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF065F46), success],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Failure gradient: dark red → red.
  static const LinearGradient failureGradient = LinearGradient(
    colors: [Color(0xFF7F1D1D), failure],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
