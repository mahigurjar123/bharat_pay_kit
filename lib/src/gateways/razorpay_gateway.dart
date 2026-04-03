/// Razorpay gateway implementation for bharat_pay_kit.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';


import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Razorpay implementation of [BaseGateway].
///
/// Uses the `razorpay_flutter` SDK. Supports Cards, UPI, Netbanking & Wallets.
///
/// ## Setup
/// Add `razorpay_flutter` to your app's `pubspec.yaml` and follow the
/// [Razorpay integration guide](https://razorpay.com/docs/payments/payment-gateway/mobile-integration/flutter/).
class RazorpayGateway extends BaseGateway {
  final Razorpay _razorpay = Razorpay();

  Completer<PaymentResponse>? _completer;

  /// Creates a [RazorpayGateway] with the given [config].
  RazorpayGateway(super.config) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  PaymentGateway get gateway => PaymentGateway.razorpay;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    _completer = Completer<PaymentResponse>();

    final options = <String, dynamic>{
      'key': config.apiKey,
      'amount': (request.amount * 100).toInt(), // paise
      'name': request.customerName,
      'description': request.description ?? 'Payment',
      'order_id': request.orderId,
      'prefill': {
        'contact': request.customerPhone,
        'email': request.customerEmail,
        'name': request.customerName,
      },
      'theme': {'color': '#6C63FF'},
      if (request.imageUrl != null) 'image': request.imageUrl,
      if (config.callbackUrl != null)
        'callback_url': config.callbackUrl,
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      _completer!.complete(
        buildFailureResponse(errorMessage: 'Failed to open Razorpay: $e'),
      );
    }

    return _completer!.future;
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _completer?.complete(
      buildSuccessResponse(
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
        rawResponse: {
          'paymentId': response.paymentId,
          'orderId': response.orderId,
          'signature': response.signature,
        },
      ),
    );
    _completer = null;
  }

  void _handleError(PaymentFailureResponse response) {
    _completer?.complete(
      buildFailureResponse(
        errorMessage: response.message ?? 'Razorpay payment failed',
        errorCode: response.code,
        rawResponse: {'code': response.code, 'message': response.message},
      ),
    );
    _completer = null;
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _completer?.complete(
      buildFailureResponse(
        errorMessage:
            'External wallet selected: ${response.walletName}. Complete payment in the wallet app.',
      ),
    );
    _completer = null;
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    // Server-side HMAC-SHA256 verification should be performed here.
    // See: https://razorpay.com/docs/payments/payment-gateway/web-integration/hosted/build-integration/#verify-payment-signature
    debugPrint(
        '[RazorpayGateway] verifyPayment: Perform server-side signature check.');
    return true;
  }

  @override
  void dispose() {
    _razorpay.clear();
  }
}
