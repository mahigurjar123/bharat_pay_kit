/// Cashfree gateway implementation for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Cashfree implementation of [BaseGateway].
///
/// This implementation uses the `paymentSessionId` from [PaymentRequest.metadata]
/// and launches the Cashfree hosted checkout via URL intent. For the native SDK
/// experience, add `flutter_cashfree_pg_sdk` to your project separately.
///
/// ## Setup
/// 1. Create an order on your backend using the Cashfree Orders API.
/// 2. Pass the returned `paymentSessionId` in `request.metadata`.
///
/// ```dart
/// final request = PaymentRequest(
///   ...
///   metadata: {'paymentSessionId': 'SESSION_ID_FROM_BACKEND'},
/// );
/// ```
class CashfreeGateway extends BaseGateway {
  /// Creates a [CashfreeGateway] with the given [config].
  CashfreeGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.cashfree;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final sessionId = request.metadata?['paymentSessionId'] as String?;
    if (sessionId == null || sessionId.isEmpty) {
      return buildFailureResponse(
        errorMessage:
            'Cashfree requires a paymentSessionId in request.metadata.',
      );
    }

    final baseUrl = config.environment.isSandbox
        ? 'https://sandbox.cashfree.com/pg/orders/pay'
        : 'https://api.cashfree.com/pg/orders/pay';

    final uri = Uri.parse('$baseUrl?payment_session_id=$sessionId');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        // After returning from external browser, we optimistically report success.
        // Real verification should be done server-side.
        return buildSuccessResponse(orderId: request.orderId);
      } else {
        return buildFailureResponse(
          errorMessage: 'Could not launch Cashfree checkout.',
        );
      }
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'Cashfree error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    // Verify order status via Cashfree Orders API on your backend.
    debugPrint('[CashfreeGateway] verifyPayment: Verify on your backend.');
    return true;
  }

  @override
  void dispose() {}
}
