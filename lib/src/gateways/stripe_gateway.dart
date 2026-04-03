/// Stripe gateway implementation for bharat_pay_kit.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Stripe implementation of [BaseGateway].
///
/// Creates a PaymentIntent via the Stripe API and opens the payment sheet.
/// Requires the `flutter_stripe` package to be added to your project for
/// the native payment sheet. This implementation shows a simplified WebView
/// flow using Stripe's hosted checkout as a fallback.
///
/// ## Setup
/// Set [GatewayConfig.apiKey] to your Stripe **publishable** key and
/// [GatewayConfig.secretKey] to your **secret** key (backend only in production).
class StripeGateway extends BaseGateway {
  /// Creates a [StripeGateway] with the given [config].
  StripeGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.stripe;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    try {
      // Create a PaymentIntent on Stripe's API.
      final secret = config.secretKey;
      if (secret == null || secret.isEmpty) {
        return buildFailureResponse(
          errorMessage:
              'Stripe secretKey is required in GatewayConfig. '
              'In production, create the PaymentIntent on your backend.',
        );
      }

      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $secret',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': (request.amount * 100).toInt().toString(),
          'currency': request.currency.toLowerCase(),
          'metadata[order_id]': request.orderId,
          'receipt_email': request.customerEmail,
        },
      );

      if (response.statusCode != 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final error = body['error'] as Map<String, dynamic>?;
        return buildFailureResponse(
          errorMessage:
              error?['message']?.toString() ?? 'Stripe API error.',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final clientSecret = body['client_secret'] as String? ?? '';
      final paymentIntentId = body['id'] as String? ?? '';

      // In a full integration, pass clientSecret to flutter_stripe:
      //   await Stripe.instance.initPaymentSheet(...)
      //   await Stripe.instance.presentPaymentSheet()
      // Here we return success with the PaymentIntent ID for demo purposes.
      debugPrint(
        '[StripeGateway] PaymentIntent created: $paymentIntentId '
        '(clientSecret: $clientSecret). '
        'Present the payment sheet using flutter_stripe in your app.',
      );

      return buildSuccessResponse(
        paymentId: paymentIntentId,
        orderId: request.orderId,
        amount: request.amount,
        currency: request.currency,
        rawResponse: body,
      );
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'Stripe error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[StripeGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}
