/// Glassmorphism payment method selector bottom sheet for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import '../theme/bharat_pay_colors.dart';
import '../utils/gateway_logo_helper.dart';
import '../animations/processing_animation.dart';
import '../core/bharat_pay_kit_base.dart';

/// A bottom sheet that lists available payment gateways with staggered entrance
/// animations and handles the entire payment flow inline.
///
/// Show it using the static [BharatPaySheet.show] factory:
///
/// ```dart
/// await BharatPaySheet.show(
///   context,
///   gateways: [PaymentGateway.razorpay, PaymentGateway.upiGeneric],
///   request: myRequest,
///   configBuilder: (gw) => GatewayConfig(apiKey: 'KEY'),
/// );
/// ```
class BharatPaySheet extends StatefulWidget {
  /// The list of gateways to display.
  final List<PaymentGateway> gateways;

  /// The payment request to process.
  final PaymentRequest request;

  /// Provides a [GatewayConfig] for a given [PaymentGateway].
  final GatewayConfig Function(PaymentGateway) configBuilder;

  /// Called when payment succeeds.
  final ValueChanged<PaymentResponse>? onSuccess;

  /// Called when payment fails.
  final ValueChanged<PaymentResponse>? onFailure;

  /// Bottom sheet title (defaults to `'Choose Payment Method'`).
  final String title;

  /// Background colour of the sheet (defaults to near-white).
  final Color? backgroundColor;

  /// Creates a [BharatPaySheet].
  const BharatPaySheet({
    super.key,
    required this.gateways,
    required this.request,
    required this.configBuilder,
    this.onSuccess,
    this.onFailure,
    this.title = 'Choose Payment Method',
    this.backgroundColor,
  });

  /// Shows the [BharatPaySheet] as a modal bottom sheet.
  static Future<PaymentResponse?> show(
    BuildContext context, {
    required List<PaymentGateway> gateways,
    required PaymentRequest request,
    required GatewayConfig Function(PaymentGateway) configBuilder,
    ValueChanged<PaymentResponse>? onSuccess,
    ValueChanged<PaymentResponse>? onFailure,
    String title = 'Choose Payment Method',
  }) {
    return showModalBottomSheet<PaymentResponse>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BharatPaySheet(
        gateways: gateways,
        request: request,
        configBuilder: configBuilder,
        onSuccess: onSuccess,
        onFailure: onFailure,
        title: title,
      ),
    );
  }

  @override
  State<BharatPaySheet> createState() => _BharatPaySheetState();
}

class _BharatPaySheetState extends State<BharatPaySheet> {
  bool _isProcessing = false;
  String? _errorMessage;

  Future<void> _onGatewayTapped(
      BuildContext context, PaymentGateway gateway) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    BharatPayKit.init(gateway: gateway, config: widget.configBuilder(gateway));
    final response = await BharatPayKit.pay(widget.request, context: context);

    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (response.isSuccess) {
      widget.onSuccess?.call(response);
      // ignore: use_build_context_synchronously
      Navigator.pop(context, response);
    } else {
      setState(() => _errorMessage = response.errorMessage);
      widget.onFailure?.call(response);
    }
  }


  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.only(top: 12, left: 20, right: 20, bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: BharatPayColors.textSecondary.withAlpha(80),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title
          Text(
            widget.title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: BharatPayColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select a payment method to continue',
            style: GoogleFonts.dmSans(
              fontSize: 13,
              color: BharatPayColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          // Error banner
          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: BharatPayColors.failure.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BharatPayColors.failure.withAlpha(60)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline,
                      color: BharatPayColors.failure, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: BharatPayColors.failure,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Processing overlay
          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: ProcessingAnimationWidget(size: 56)),
            )
          else
            // Gateway list with staggered animation
            ...widget.gateways.asMap().entries.map((entry) {
              final index = entry.key;
              final gateway = entry.value;
              return _GatewayTile(
                gateway: gateway,
                delay: Duration(milliseconds: 50 * index),
                onTap: () => _onGatewayTapped(context, gateway),
              );
            }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _GatewayTile extends StatelessWidget {
  final PaymentGateway gateway;
  final Duration delay;
  final VoidCallback onTap;

  const _GatewayTile({
    required this.gateway,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = GatewayLogoHelper.getColor(gateway);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: BharatPayColors.textSecondary.withAlpha(40),
            ),
          ),
          child: Row(
            children: [
              // Gateway color icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    GatewayLogoHelper.getEmoji(gateway),
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gateway.displayName,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: BharatPayColors.textPrimary,
                      ),
                    ),
                    Text(
                      gateway.description,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: BharatPayColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: BharatPayColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: delay)
        .slideY(begin: 0.3, end: 0, duration: 350.ms, curve: Curves.easeOut)
        .fadeIn(duration: 350.ms);
  }
}
