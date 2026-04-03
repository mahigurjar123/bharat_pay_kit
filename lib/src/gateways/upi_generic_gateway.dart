/// UPI Generic gateway implementation for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Generic UPI implementation of [BaseGateway].
///
/// Constructs a standard `upi://pay` deep-link and launches any UPI-compatible
/// app installed on the device. No gateway-specific SDK is required.
///
/// ## Requirements
/// Set [GatewayConfig.apiKey] to the merchant's VPA, e.g. `merchant@upi`.
class UpiGenericGateway extends BaseGateway {
  /// Creates a [UpiGenericGateway] with the given [config].
  UpiGenericGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.upiGeneric;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final vpa = config.apiKey;
    final amount = request.amount.toStringAsFixed(2);
    final name = Uri.encodeComponent(request.customerName);
    final desc = Uri.encodeComponent(request.description ?? 'Payment');

    final upiUri = Uri.parse(
      'upi://pay?pa=$vpa&pn=$name&am=$amount&cu=${request.currency}&tn=$desc',
    );

    try {
      if (await canLaunchUrl(upiUri)) {
        await launchUrl(upiUri, mode: LaunchMode.externalApplication);
        return buildSuccessResponse(orderId: request.orderId);
      } else {
        return buildFailureResponse(
          errorMessage:
              'No UPI app found on this device. Please install a UPI-compatible app.',
        );
      }
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'UPI launch error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[UpiGenericGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}
