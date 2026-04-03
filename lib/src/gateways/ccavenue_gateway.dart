/// CCAvenue gateway implementation for bharat_pay_kit.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// CCAvenue implementation of [BaseGateway] via a WebView-based checkout.
///
/// Opens CCAvenue's hosted payment page inside a full-screen [InAppWebView].
/// Listens for redirect to `orderStatus=Success` in the URL.
///
/// ## Setup
/// Set [GatewayConfig.merchantId] to your CCAvenue Merchant ID and
/// [GatewayConfig.apiKey] to your CCAvenue Access Code.
class CcavenueGateway extends BaseGateway {
  /// Creates a [CcavenueGateway] with the given [config].
  CcavenueGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.ccAvenue;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    final result = await showDialog<PaymentResponse>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _CcAvenueWebView(
        request: request,
        config: config,
        onComplete: (res) => Navigator.pop(ctx, res),
      ),
    );

    return result ??
        buildFailureResponse(errorMessage: 'CCAvenue payment was cancelled.');
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[CcavenueGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}

/// Internal WebView widget for CCAvenue checkout.
class _CcAvenueWebView extends StatelessWidget {
  final PaymentRequest request;
  final GatewayConfig config;
  final void Function(PaymentResponse) onComplete;

  const _CcAvenueWebView({
    required this.request,
    required this.config,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final baseUrl = config.environment.isSandbox
        ? 'https://test.ccavenue.com/transaction/transaction.do?command=initiateTransaction'
        : 'https://secure.ccavenue.com/transaction/transaction.do?command=initiateTransaction';

    final body =
        'merchant_id=${config.merchantId ?? ""}'
        '&access_code=${config.apiKey}'
        '&order_id=${request.orderId}'
        '&amount=${request.amount.toStringAsFixed(2)}'
        '&currency=${request.currency}'
        '&redirect_url=${config.callbackUrl ?? "https://callback.example.com"}'
        '&cancel_url=${config.callbackUrl ?? "https://callback.example.com"}'
        '&language=EN'
        '&billing_name=${Uri.encodeComponent(request.customerName)}'
        '&billing_email=${Uri.encodeComponent(request.customerEmail)}'
        '&billing_tel=${request.customerPhone}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('CCAvenue Payment'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => onComplete(
            PaymentResponse.failure(
              gateway: PaymentGateway.ccAvenue,
              errorMessage: 'User cancelled CCAvenue payment.',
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
          if (urlStr.contains('orderStatus=Success')) {
            onComplete(PaymentResponse.success(
              gateway: PaymentGateway.ccAvenue,
              orderId: request.orderId,
              paymentId: url.queryParameters['reference_no'],
            ));
          } else if (urlStr.contains('orderStatus=Failure') ||
              urlStr.contains('orderStatus=Aborted')) {
            onComplete(PaymentResponse.failure(
              gateway: PaymentGateway.ccAvenue,
              errorMessage: 'CCAvenue payment failed or was aborted.',
            ));
          }
        },
      ),
    );
  }
}
