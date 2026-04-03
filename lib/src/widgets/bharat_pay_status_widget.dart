/// Full-screen payment status widget for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/payment_gateway_enum.dart';
import '../core/payment_response.dart';
import '../theme/bharat_pay_colors.dart';
import '../utils/currency_formatter.dart';
import '../animations/success_animation.dart';
import '../animations/failure_animation.dart';

/// Full-screen widget showing a payment success or failure state.
///
/// For **success**: animated checkmark, confetti, transaction details.
/// For **failure**: shake animation on X icon, error message, retry button.
///
/// ```dart
/// BharatPayStatusWidget(
///   response: paymentResponse,
///   onRetry: () => Navigator.pop(context),
///   onContinue: () => Navigator.pushReplacementNamed(context, '/home'),
/// )
/// ```
class BharatPayStatusWidget extends StatelessWidget {
  /// The payment response to display.
  final PaymentResponse response;

  /// Called when the user taps "Try Again" (failure state only).
  final VoidCallback? onRetry;

  /// Called when the user taps "Continue" (success state only).
  final VoidCallback? onContinue;

  /// Custom success message overriding the default.
  final String? successMessage;

  /// Custom failure message overriding [PaymentResponse.errorMessage].
  final String? failureMessage;

  /// Creates a [BharatPayStatusWidget].
  const BharatPayStatusWidget({
    super.key,
    required this.response,
    this.onRetry,
    this.onContinue,
    this.successMessage,
    this.failureMessage,
  });

  @override
  Widget build(BuildContext context) {
    return response.isSuccess ? _SuccessView(this) : _FailureView(this);
  }
}

// ─── Success View ─────────────────────────────────────────────────────────────

class _SuccessView extends StatelessWidget {
  final BharatPayStatusWidget w;
  const _SuccessView(this.w);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: BharatPayColors.successGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SuccessAnimationWidget(size: 100),
              const SizedBox(height: 24),
              Text(
                w.successMessage ?? 'Payment Successful!',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              if (w.response.amount != null) ...[
                const SizedBox(height: 8),
                Text(
                  CurrencyFormatter.format(
                    w.response.amount!,
                    currency: w.response.currency ?? 'INR',
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // Transaction ID
              if (w.response.paymentId != null)
                _InfoTile(
                  label: 'Transaction ID',
                  value: w.response.paymentId!,
                  copyable: true,
                ),
              if (w.response.orderId != null)
                _InfoTile(
                  label: 'Order ID',
                  value: w.response.orderId!,
                ),
              // Gateway badge
              const SizedBox(height: 12),
              _GatewayBadge(gateway: w.response.gateway),
              const Spacer(),
              // Continue button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: BharatPayColors.success,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: w.onContinue ?? () => Navigator.pop(context),
                  child: Text(
                    'Continue',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Failure View ─────────────────────────────────────────────────────────────

class _FailureView extends StatelessWidget {
  final BharatPayStatusWidget w;
  const _FailureView(this.w);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: BharatPayColors.failureGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FailureAnimationWidget(size: 100),
              const SizedBox(height: 24),
              Text(
                'Payment Failed',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                w.failureMessage ??
                    w.response.errorMessage ??
                    'An error occurred. Please try again.',
                style: GoogleFonts.dmSans(
                  fontSize: 15,
                  color: Colors.white.withAlpha(200),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              _GatewayBadge(gateway: w.response.gateway),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: BharatPayColors.failure,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: w.onRetry ?? () => Navigator.pop(context),
                  child: Text(
                    'Try Again',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Shared widgets ───────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final bool copyable;

  const _InfoTile({
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.rajdhani(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          if (copyable)
            IconButton(
              icon: const Icon(Icons.copy, color: Colors.white70, size: 18),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _GatewayBadge extends StatelessWidget {
  final PaymentGateway gateway;
  const _GatewayBadge({required this.gateway});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'via ${gateway.displayName}',
        style: GoogleFonts.dmSans(
          fontSize: 13,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
