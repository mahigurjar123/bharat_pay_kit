/// PhonePe gateway implementation for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// PhonePe implementation of [BaseGateway].
///
/// Initiates payment via the PhonePe UPI deep-link (`phonepe://pay`).
/// Falls back to the generic UPI intent if PhonePe is not installed.
///
/// ## Requirements
/// The [GatewayConfig.apiKey] should hold the merchant's VPA
/// (Virtual Payment Address), e.g. `merchant@ibl`.
class PhonePeGateway extends BaseGateway {
  /// Creates a [PhonePeGateway] with the given [config].
  PhonePeGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.phonePe;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final vpa = config.apiKey;
    final amountStr = request.amount.toStringAsFixed(2);
    final desc = Uri.encodeComponent(request.description ?? 'Payment');
    final name = Uri.encodeComponent(request.customerName);

    // PhonePe deep-link
    final phonePeUri = Uri.parse(
      'phonepe://pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    // Generic UPI fallback
    final upiUri = Uri.parse(
      'upi://pay?pa=$vpa&pn=$name&am=$amountStr&cu=${request.currency}&tn=$desc',
    );

    try {
      if (await canLaunchUrl(phonePeUri)) {
        await launchUrl(phonePeUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else if (await canLaunchUrl(upiUri)) {
        await launchUrl(upiUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else {
        return buildFailureResponse(
          errorMessage: 'PhonePe is not installed and no UPI app was found.',
        );
      }
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'PhonePe error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[PhonePeGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}
