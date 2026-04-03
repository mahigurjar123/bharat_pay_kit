/// Gateway logo / display helpers for bharat_pay_kit.
library;

import 'package:flutter/material.dart';

import '../core/payment_gateway_enum.dart';
import '../theme/bharat_pay_colors.dart';

/// Provides display metadata (color, emoji, short name, description) for each
/// [PaymentGateway]. Used by [BharatPaySheet] and [BharatPayGatewaySelector].
abstract final class GatewayLogoHelper {
  /// Returns the brand [Color] for a [PaymentGateway].
  static Color getColor(PaymentGateway gateway) {
    switch (gateway) {
      case PaymentGateway.razorpay:
        return BharatPayColors.gatewayRazorpay;
      case PaymentGateway.cashfree:
        return BharatPayColors.gatewayCashfree;
      case PaymentGateway.phonePe:
        return BharatPayColors.gatewayPhonePe;
      case PaymentGateway.paytm:
        return BharatPayColors.gatewayPaytm;
      case PaymentGateway.googlePay:
        return BharatPayColors.gatewayGpay;
      case PaymentGateway.payU:
        return BharatPayColors.gatewayPayU;
      case PaymentGateway.stripe:
        return BharatPayColors.gatewayStripe;
      case PaymentGateway.ccAvenue:
        return BharatPayColors.gatewayCCAvenue;
      case PaymentGateway.instamojo:
        return BharatPayColors.gatewayInstamojo;
      case PaymentGateway.upiGeneric:
        return BharatPayColors.gatewayUpi;
    }
  }

  /// Returns an emoji icon representing a [PaymentGateway].
  static String getEmoji(PaymentGateway gateway) {
    switch (gateway) {
      case PaymentGateway.razorpay:
        return '⚡';
      case PaymentGateway.cashfree:
        return '💸';
      case PaymentGateway.phonePe:
        return '📱';
      case PaymentGateway.paytm:
        return '🏦';
      case PaymentGateway.googlePay:
        return '🅶';
      case PaymentGateway.payU:
        return '💳';
      case PaymentGateway.stripe:
        return '🔐';
      case PaymentGateway.ccAvenue:
        return '🛒';
      case PaymentGateway.instamojo:
        return '🔗';
      case PaymentGateway.upiGeneric:
        return '🇮🇳';
    }
  }

  /// Returns a short abbreviated name for a [PaymentGateway].
  static String getShortName(PaymentGateway gateway) {
    switch (gateway) {
      case PaymentGateway.razorpay:
        return 'RZP';
      case PaymentGateway.cashfree:
        return 'CFR';
      case PaymentGateway.phonePe:
        return 'PPe';
      case PaymentGateway.paytm:
        return 'PTM';
      case PaymentGateway.googlePay:
        return 'GPy';
      case PaymentGateway.payU:
        return 'PyU';
      case PaymentGateway.stripe:
        return 'STR';
      case PaymentGateway.ccAvenue:
        return 'CCA';
      case PaymentGateway.instamojo:
        return 'IMO';
      case PaymentGateway.upiGeneric:
        return 'UPI';
    }
  }

  /// Returns a one-line description for a [PaymentGateway].
  static String getDescription(PaymentGateway gateway) {
    return gateway.description;
  }
}
