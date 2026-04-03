/// Horizontal gateway selector chip row for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/payment_gateway_enum.dart';
import '../theme/bharat_pay_colors.dart';
import '../utils/gateway_logo_helper.dart';

/// A horizontally scrollable row of chip selectors for choosing a payment gateway.
///
/// Selected chip is highlighted with a glow shadow and scale-up effect.
/// Unselected chips show a subtle border. Transitions animate over 200 ms.
///
/// ```dart
/// BharatPayGatewaySelector(
///   gateways: PaymentGateway.values,
///   onGatewaySelected: (gw) => setState(() => _selectedGateway = gw),
///   initialSelected: PaymentGateway.razorpay,
/// )
/// ```
class BharatPayGatewaySelector extends StatefulWidget {
  /// The list of gateways to display as chips.
  final List<PaymentGateway> gateways;

  /// Called when the user selects a gateway.
  final ValueChanged<PaymentGateway> onGatewaySelected;

  /// The initially selected gateway.
  final PaymentGateway? initialSelected;

  /// The accent color for the selected chip. Defaults to [BharatPayColors.primary].
  final Color? selectedColor;

  /// Creates a [BharatPayGatewaySelector].
  const BharatPayGatewaySelector({
    super.key,
    required this.gateways,
    required this.onGatewaySelected,
    this.initialSelected,
    this.selectedColor,
  });

  @override
  State<BharatPayGatewaySelector> createState() =>
      _BharatPayGatewaySelectorState();
}

class _BharatPayGatewaySelectorState extends State<BharatPayGatewaySelector> {
  late PaymentGateway? _selected;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelected;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onTap(PaymentGateway gateway) {
    setState(() => _selected = gateway);
    widget.onGatewaySelected(gateway);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: widget.gateways.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final gateway = widget.gateways[index];
          final isSelected = _selected == gateway;
          final color = widget.selectedColor ??
              GatewayLogoHelper.getColor(gateway);

          return AnimatedScale(
            scale: isSelected ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: GestureDetector(
              onTap: () => _onTap(gateway),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isSelected ? color : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: isSelected
                        ? color
                        : BharatPayColors.textSecondary.withAlpha(60),
                    width: isSelected ? 0 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withAlpha(100),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    Text(
                      GatewayLogoHelper.getEmoji(gateway),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      gateway.displayName,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : BharatPayColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
