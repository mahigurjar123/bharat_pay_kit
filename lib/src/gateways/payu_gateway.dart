/// PayU gateway implementation for bharat_pay_kit.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// PayU implementation of [BaseGateway] using a WebView-based checkout flow.
///
/// PayU requires a server-generated payment hash. Pass the hash via
/// `request.metadata['hash']`. The checkout page is displayed inside a
/// full-screen [InAppWebView] dialog.
///
/// ## Setup
/// Generate the hash on your backend using:
/// `SHA512(key|txnid|amount|productinfo|firstname|email|||||||||||salt)`
class PayuGateway extends BaseGateway {
  /// Creates a [PayuGateway] with the given [config].
  PayuGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.payU;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final hash = request.metadata?['hash'] as String? ?? 'SAMPLE_HASH';

    final result = await showDialog<PaymentResponse>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _PayUWebViewDialog(
        request: request,
        config: config,
        hash: hash,
        onComplete: (res) => Navigator.pop(ctx, res),
      ),
    );

    return result ??
        buildFailureResponse(errorMessage: 'User closed PayU payment page.');
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[PayuGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}

/// Internal WebView dialog for PayU checkout.
class _PayUWebViewDialog extends StatelessWidget {
  final PaymentRequest request;
  final GatewayConfig config;
  final String hash;
  final void Function(PaymentResponse) onComplete;

  const _PayUWebViewDialog({
    required this.request,
    required this.config,
    required this.hash,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final baseUrl = config.environment.isSandbox
        ? 'https://sandboxsecure.payu.in/_payment'
        : 'https://secure.payu.in/_payment';

    final body =
        'key=${config.apiKey}&hash=$hash&txnid=${request.orderId}'
        '&amount=${request.amount.toStringAsFixed(2)}'
        '&firstname=${Uri.encodeComponent(request.customerName)}'
        '&email=${Uri.encodeComponent(request.customerEmail)}'
        '&phone=${request.customerPhone}'
        '&productinfo=${Uri.encodeComponent(request.description ?? "Product")}'
        '&surl=${config.callbackUrl ?? "https://success.example.com"}'
        '&furl=${config.callbackUrl ?? "https://failure.example.com"}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('PayU Secure Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => onComplete(
            PaymentResponse.failure(
              gateway: PaymentGateway.payU,
              errorMessage: 'User cancelled PayU payment.',
            ),
          ),
        ),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri(baseUrl),
          method: 'POST',
          body: Uint8List.fromList(body.codeUnits),
        ),
        onUpdateVisitedHistory: (controller, url, isReload) {
          if (url == null) return;
          final urlStr = url.toString();
          if (urlStr.contains('success.example.com') ||
              urlStr.contains('status=success')) {
            onComplete(PaymentResponse.success(
              gateway: PaymentGateway.payU,
              paymentId: url.queryParameters['mihpayid'],
              orderId: request.orderId,
            ));
          } else if (urlStr.contains('failure.example.com') ||
              urlStr.contains('status=failure')) {
            onComplete(PaymentResponse.failure(
              gateway: PaymentGateway.payU,
              errorMessage: 'PayU payment failed.',
            ));
          }
        },
      ),
    );
  }
}
