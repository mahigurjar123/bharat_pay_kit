/// Abstract base class for all bharat_pay_kit gateway implementations.
library;

import 'package:flutter/material.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';

/// Abstract base class that every payment gateway must extend.
///
/// All gateways share a common [config] and expose three lifecycle methods:
/// [initiatePayment], [verifyPayment], and [dispose].
///
/// Subclasses may use [buildSuccessResponse] and [buildFailureResponse] to
/// construct [PaymentResponse] instances consistently.
abstract class BaseGateway {
  /// The configuration used to initialise this gateway.
  final GatewayConfig config;

  /// Creates a [BaseGateway] bound to the given [config].
  const BaseGateway(this.config);

  /// The [PaymentGateway] enum value that identifies this implementation.
  PaymentGateway get gateway;

  /// Initiates a payment using the provided [request].
  ///
  /// [context] is required for gateways that display UI (dialogs, WebViews).
  ///
  /// Returns a [PaymentResponse] indicating success or failure.
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  );

  /// Verifies a completed payment server-side.
  ///
  /// [paymentId] is the gateway-assigned ID; [orderId] is the merchant order ID.
  ///
  /// Returns `true` if the signature / status check passes.
  Future<bool> verifyPayment(String paymentId, String orderId);

  /// Releases any resources held by this gateway (e.g. SDK listeners).
  void dispose();

  // ─── Protected Helpers ───────────────────────────────────────────────────

  /// Builds a [PaymentResponse.success] for this gateway.
  PaymentResponse buildSuccessResponse({
    String? paymentId,
    String? orderId,
    String? signature,
    double? amount,
    String? currency,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentResponse.success(
      gateway: gateway,
      paymentId: paymentId,
      orderId: orderId,
      signature: signature,
      amount: amount,
      currency: currency,
      rawResponse: rawResponse,
    );
  }

  /// Builds a [PaymentResponse.failure] for this gateway.
  PaymentResponse buildFailureResponse({
    String? errorMessage,
    int? errorCode,
    String? orderId,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentResponse.failure(
      gateway: gateway,
      errorMessage: errorMessage,
      errorCode: errorCode,
      orderId: orderId,
      rawResponse: rawResponse,
    );
  }
}
