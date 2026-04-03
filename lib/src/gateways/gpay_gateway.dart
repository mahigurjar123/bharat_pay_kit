/// Google Pay gateway implementation for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Google Pay (Tez) implementation of [BaseGateway].
///
/// Initiates UPI payment via the `tez://` deep-link scheme used by Google Pay.
///
/// ## Requirements
/// [GatewayConfig.apiKey] should be the merchant's VPA, e.g. `merchant@okicici`.
class GpayGateway extends BaseGateway {
  /// Creates a [GpayGateway] with the given [config].
  GpayGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.googlePay;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final vpa = config.apiKey;
    final amountStr = request.amount.toStringAsFixed(2);
    final name = Uri.encodeComponent(request.customerName);
    final desc = Uri.encodeComponent(request.description ?? 'Payment');

    final gpayUri = Uri.parse(
      'tez://upi/pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    final upiUri = Uri.parse(
      'upi://pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    try {
      if (await canLaunchUrl(gpayUri)) {
        await launchUrl(gpayUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else if (await canLaunchUrl(upiUri)) {
        await launchUrl(upiUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else {
        return buildFailureResponse(
          errorMessage: 'Google Pay is not installed on this device.',
        );
      }
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'Google Pay error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[GpayGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}
