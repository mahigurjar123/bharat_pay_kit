/// Core singleton controller for bharat_pay_kit.
library;

import 'package:flutter/material.dart';

import 'bharat_pay_exception.dart';
import 'gateway_config.dart';
import 'payment_gateway_enum.dart';
import 'payment_request.dart';
import 'payment_response.dart';
import '../gateways/base_gateway.dart';
import '../gateways/cashfree_gateway.dart';
import '../gateways/ccavenue_gateway.dart';
import '../gateways/gpay_gateway.dart';
import '../gateways/instamojo_gateway.dart';
import '../gateways/paytm_gateway.dart';
import '../gateways/payu_gateway.dart';
import '../gateways/phonepe_gateway.dart';
import '../gateways/razorpay_gateway.dart';
import '../gateways/stripe_gateway.dart';
import '../gateways/upi_generic_gateway.dart';

/// Singleton controller that manages payment gateway lifecycle.
///
/// Call [BharatPayKit.init] once (typically at app start or before a payment
/// screen), then call [BharatPayKit.pay] to process a payment.
///
/// ## Example
///
/// ```dart
/// // Initialise once
/// BharatPayKit.init(
///   gateway: PaymentGateway.razorpay,
///   config: GatewayConfig(apiKey: 'rzp_test_xxxx'),
/// );
///
/// // Make a payment
/// final response = await BharatPayKit.pay(
///   PaymentRequest(
///     amount: 299.0,
///     orderId: 'order_001',
///     customerName: 'Priya',
///     customerEmail: 'priya@example.com',
///     customerPhone: '9999999999',
///   ),
///   context: context,
/// );
///
/// if (response.isSuccess) {
///   print('Paid! ID: ${response.paymentId}');
/// }
/// ```
class BharatPayKit {
  BharatPayKit._();

  static BharatPayKit? _instance;

  /// The singleton instance.
  static BharatPayKit get instance => _instance ??= BharatPayKit._();

  BaseGateway? _gateway;

  // ─── Public API ──────────────────────────────────────────────────────────

  /// Initialises bharat_pay_kit with a specific [gateway] and [config].
  ///
  /// Must be called before [pay] or [verify]. Disposes any previously
  /// configured gateway automatically.
  ///
  /// Throws [BharatPayException] if [config.apiKey] is empty.
  static void init({
    required PaymentGateway gateway,
    required GatewayConfig config,
  }) {
    if (config.apiKey.trim().isEmpty) {
      throw BharatPayException.gatewayNotConfigured(gateway.displayName);
    }
    instance._gateway?.dispose();
    instance._gateway = _buildGateway(gateway, config);
  }

  /// Processes a payment using the configured gateway.
  ///
  /// [request] is validated before the gateway is called.
  /// [context] is required for gateways that show UI.
  ///
  /// Always returns a [PaymentResponse] — never throws. Check [PaymentResponse.isSuccess].
  static Future<PaymentResponse> pay(
    PaymentRequest request, {
    required BuildContext context,
  }) async {
    final gw = instance._gateway;
    if (gw == null) {
      return PaymentResponse.failure(
        gateway: PaymentGateway.upiGeneric,
        errorMessage:
            'BharatPayKit is not initialised. Call BharatPayKit.init() first.',
      );
    }

    try {
      request.validate();
      return await gw.initiatePayment(request, context);
    } on BharatPayException catch (e) {
      return PaymentResponse.failure(
        gateway: gw.gateway,
        errorMessage: e.message,
        errorCode: e.code,
      );
    } catch (e) {
      return PaymentResponse.failure(
        gateway: gw.gateway,
        errorMessage: 'Unexpected error: ${e.toString()}',
      );
    }
  }

  /// Verifies a completed payment server-side via the active gateway.
  ///
  /// Returns `true` if verification passes. In production, always verify
  /// on your own backend to avoid tampering.
  static Future<bool> verify(String paymentId, String orderId) async {
    return instance._gateway?.verifyPayment(paymentId, orderId) ??
        Future.value(false);
  }

  /// Disposes the current gateway and frees all resources.
  static void dispose() {
    instance._gateway?.dispose();
    instance._gateway = null;
  }

  /// Switches to a different gateway, disposing the current one first.
  ///
  /// Equivalent to calling [dispose] followed by [init].
  static void switchGateway({
    required PaymentGateway gateway,
    required GatewayConfig config,
  }) {
    dispose();
    init(gateway: gateway, config: config);
  }

  /// Returns `true` if a gateway has been initialised.
  static bool get isInitialised => instance._gateway != null;

  /// Returns the currently active [PaymentGateway], or `null` if not initialised.
  static PaymentGateway? get activeGateway => instance._gateway?.gateway;

  // ─── Private ─────────────────────────────────────────────────────────────

  static BaseGateway _buildGateway(
    PaymentGateway gateway,
    GatewayConfig config,
  ) {
    switch (gateway) {
      case PaymentGateway.razorpay:
        return RazorpayGateway(config);
      case PaymentGateway.cashfree:
        return CashfreeGateway(config);
      case PaymentGateway.phonePe:
        return PhonePeGateway(config);
      case PaymentGateway.paytm:
        return PaytmGateway(config);
      case PaymentGateway.googlePay:
        return GpayGateway(config);
      case PaymentGateway.payU:
        return PayuGateway(config);
      case PaymentGateway.stripe:
        return StripeGateway(config);
      case PaymentGateway.ccAvenue:
        return CcavenueGateway(config);
      case PaymentGateway.instamojo:
        return InstamojoGateway(config);
      case PaymentGateway.upiGeneric:
        return UpiGenericGateway(config);
    }
  }
}
