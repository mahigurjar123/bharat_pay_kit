/// Animated payment button widget for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/payment_response.dart';
import '../theme/bharat_pay_colors.dart';
import '../utils/currency_formatter.dart';

/// Animated, stateful payment button with loading, success, and failure states.
///
/// Displays the formatted payment amount alongside the [label]. When the user
/// taps the button, [onPayPressed] is invoked and the button enters a loading
/// state animated with [ProcessingAnimationWidget]. On completion the button
/// shows a success or failure indicator before resetting.
///
/// ```dart
/// BharatPayButton(
///   amount: 499.0,
///   label: 'Pay Now',
///   onPayPressed: () => BharatPayKit.pay(request, context: context),
///   onSuccess: () => Navigator.push(context, ...),
/// )
/// ```
class BharatPayButton extends StatefulWidget {
  /// The payment amount to display on the button.
  final double amount;

  /// ISO 4217 currency code (defaults to `'INR'`).
  final String currency;

  /// Text label shown next to the amount (e.g. `'Pay Now'`).
  final String label;

  /// Called when the button is tapped. Must return a [Future<PaymentResponse>].
  final Future<PaymentResponse> Function() onPayPressed;

  /// Called after a successful [PaymentResponse].
  final VoidCallback? onSuccess;

  /// Called after a failed [PaymentResponse].
  final VoidCallback? onFailure;

  /// Gradient start color (defaults to [BharatPayColors.primary]).
  final Color? startColor;

  /// Gradient end color (defaults to [BharatPayColors.secondary]).
  final Color? endColor;

  /// Text / icon color (defaults to white).
  final Color? textColor;

  /// Border radius of the button. Defaults to `14.0`.
  final double borderRadius;

  /// Height of the button. Defaults to `56.0`.
  final double height;

  /// Width of the button. Defaults to `double.infinity`.
  final double width;

  /// Optional icon shown before the label.
  final Widget? prefixIcon;

  /// Whether to show the formatted amount on the button. Defaults to `true`.
  final bool showAmount;

  /// Creates a [BharatPayButton].
  const BharatPayButton({
    super.key,
    required this.amount,
    required this.label,
    required this.onPayPressed,
    this.currency = 'INR',
    this.onSuccess,
    this.onFailure,
    this.startColor,
    this.endColor,
    this.textColor,
    this.borderRadius = 14,
    this.height = 56,
    this.width = double.infinity,
    this.prefixIcon,
    this.showAmount = true,
  });

  @override
  State<BharatPayButton> createState() => _BharatPayButtonState();
}

enum _ButtonState { idle, loading, success, failure }

class _BharatPayButtonState extends State<BharatPayButton>
    with SingleTickerProviderStateMixin {
  _ButtonState _state = _ButtonState.idle;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnim = _scaleController;
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    if (_state != _ButtonState.idle) return;

    // Bounce animation
    await _scaleController.animateTo(0.97, curve: Curves.easeIn);
    await _scaleController.animateTo(1.0, curve: Curves.easeOut);

    setState(() => _state = _ButtonState.loading);

    try {
      final response = await widget.onPayPressed();
      if (!mounted) return;
      if (response.isSuccess) {
        setState(() => _state = _ButtonState.success);
        await Future.delayed(const Duration(milliseconds: 1500));
        widget.onSuccess?.call();
      } else {
        setState(() => _state = _ButtonState.failure);
        await Future.delayed(const Duration(milliseconds: 1500));
        widget.onFailure?.call();
      }
    } catch (_) {
      setState(() => _state = _ButtonState.failure);
      await Future.delayed(const Duration(milliseconds: 1500));
      widget.onFailure?.call();
    }

    if (mounted) setState(() => _state = _ButtonState.idle);
  }

  @override
  Widget build(BuildContext context) {
    final startColor = widget.startColor ?? BharatPayColors.primary;
    final endColor = widget.endColor ?? BharatPayColors.secondary;
    final textColor = widget.textColor ?? Colors.white;
    final isLoading = _state == _ButtonState.loading;

    return ScaleTransition(
      scale: _scaleAnim,
      child: GestureDetector(
        onTap: _state == _ButtonState.idle ? _handleTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: _state == _ButtonState.success
                ? BharatPayColors.successGradient
                : _state == _ButtonState.failure
                    ? BharatPayColors.failureGradient
                    : LinearGradient(colors: [startColor, endColor]),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              BoxShadow(
                color: startColor.withAlpha(80),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _buildContent(textColor, isLoading),
        ),
      ),
    );
  }

  Widget _buildContent(Color textColor, bool isLoading) {
    if (isLoading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(Colors.white),
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (_state == _ButtonState.success) {
      return Center(
        child: Icon(Icons.check_circle_rounded, color: textColor, size: 28)
            .animate()
            .scale(duration: 300.ms, curve: Curves.elasticOut),
      );
    }

    if (_state == _ButtonState.failure) {
      return Center(
        child: Icon(Icons.error_rounded, color: textColor, size: 28)
            .animate()
            .shake(duration: 400.ms),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.prefixIcon != null) ...[
          widget.prefixIcon!,
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        if (widget.showAmount) ...[
          const SizedBox(width: 8),
          Text(
            CurrencyFormatter.format(widget.amount, currency: widget.currency),
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ],
    );
  }
}
