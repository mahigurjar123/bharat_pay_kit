/// Paytm gateway implementation for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Paytm implementation of [BaseGateway].
///
/// Uses the `paytmmp://` deep-link for UPI intent payments via the Paytm app.
///
/// For full SDK integration (Wallet, Cards, Netbanking), add the
/// `paytm_allinonesdk` package to your project and wrap it in this gateway.
///
/// ## Requirements
/// [GatewayConfig.apiKey] should be the merchant's Paytm VPA or merchant ID.
class PaytmGateway extends BaseGateway {
  /// Creates a [PaytmGateway] with the given [config].
  PaytmGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.paytm;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final vpa = config.apiKey;
    final amountStr = request.amount.toStringAsFixed(2);
    final name = Uri.encodeComponent(request.customerName);
    final desc = Uri.encodeComponent(request.description ?? 'Payment');

    final paytmUri = Uri.parse(
      'paytmmp://pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    final upiUri = Uri.parse(
      'upi://pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    try {
      if (await canLaunchUrl(paytmUri)) {
        await launchUrl(paytmUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else if (await canLaunchUrl(upiUri)) {
        await launchUrl(upiUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else {
        return buildFailureResponse(
          errorMessage: 'Paytm is not installed. Please install Paytm and retry.',
        );
      }
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'Paytm error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[PaytmGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}
