/// Instamojo gateway implementation for bharat_pay_kit.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:http/http.dart' as http;

import '../core/gateway_config.dart';
import '../core/payment_gateway_enum.dart';
import '../core/payment_request.dart';
import '../core/payment_response.dart';
import 'base_gateway.dart';

/// Instamojo implementation of [BaseGateway].
///
/// Creates a payment request via Instamojo REST API and opens the returned
/// payment URL in a [InAppWebView]. Listens for the success redirect.
///
/// ## Setup
/// Set [GatewayConfig.apiKey] to your Instamojo API Key and
/// [GatewayConfig.secretKey] to your Instamojo Auth Token.
class InstamojoGateway extends BaseGateway {
  /// Creates an [InstamojoGateway] with the given [config].
  InstamojoGateway(super.config);

  @override
  PaymentGateway get gateway => PaymentGateway.instamojo;

  @override
  Future<PaymentResponse> initiatePayment(
    PaymentRequest request,
    BuildContext context,
  ) async {
    try {
      final baseUrl = config.environment.isSandbox
          ? 'https://test.instamojo.com/api/1.1/payment-requests/'
          : 'https://www.instamojo.com/api/1.1/payment-requests/';

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'X-Api-Key': config.apiKey,
          'X-Auth-Token': config.secretKey ?? '',
        },
        body: {
          'amount': request.amount.toStringAsFixed(2),
          'purpose': request.description ?? 'Payment',
          'buyer_name': request.customerName,
          'email': request.customerEmail,
          'phone': request.customerPhone,
          'redirect_url':
              config.callbackUrl ?? 'https://callback.example.com',
          'allow_repeated_payments': 'False',
        },
      );

      if (response.statusCode != 201) {
        return buildFailureResponse(
          errorMessage:
              'Instamojo API error: ${response.statusCode} ${response.body}',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final paymentRequest =
          body['payment_request'] as Map<String, dynamic>;
      final paymentUrl = paymentRequest['longurl'] as String? ?? '';
      final paymentRequestId = paymentRequest['id'] as String? ?? '';

      if (paymentUrl.isEmpty) {
        return buildFailureResponse(
          errorMessage: 'Instamojo did not return a payment URL.',
        );
      }

      if (!context.mounted) {
        return buildFailureResponse(errorMessage: 'Context is no longer valid.');
      }

      final result = await showDialog<PaymentResponse>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => _InstamojoWebView(
          paymentUrl: paymentUrl,
          paymentRequestId: paymentRequestId,
          orderId: request.orderId,
          onComplete: (res) => Navigator.pop(ctx, res),
        ),
      );

      return result ??
          buildFailureResponse(
              errorMessage: 'Instamojo payment was cancelled.');
    } catch (e) {
      return buildFailureResponse(
        errorMessage: 'Instamojo error: ${e.toString()}',
      );
    }
  }

  @override
  Future<bool> verifyPayment(String paymentId, String orderId) async {
    debugPrint('[InstamojoGateway] verifyPayment via your backend.');
    return true;
  }

  @override
  void dispose() {}
}

/// Internal WebView widget for Instamojo payment link.
class _InstamojoWebView extends StatelessWidget {
  final String paymentUrl;
  final String paymentRequestId;
  final String orderId;
  final void Function(PaymentResponse) onComplete;

  const _InstamojoWebView({
    required this.paymentUrl,
    required this.paymentRequestId,
    required this.orderId,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Instamojo Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => onComplete(
            PaymentResponse.failure(
              gateway: PaymentGateway.instamojo,
              errorMessage: 'User cancelled Instamojo payment.',
            ),
          ),
        ),
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(paymentUrl)),
        onUpdateVisitedHistory: (controller, url, isReload) {
          if (url == null) return;
          final urlStr = url.toString();
          if (urlStr.contains('payment_id') &&
              urlStr.contains('payment_status=Credit')) {
            onComplete(PaymentResponse.success(
              gateway: PaymentGateway.instamojo,
              paymentId: url.queryParameters['payment_id'],
              orderId: orderId,
            ));
          } else if (urlStr.contains('payment_status=Failed')) {
            onComplete(PaymentResponse.failure(
              gateway: PaymentGateway.instamojo,
              errorMessage: 'Payment failed at Instamojo.',
            ));
          }
        },
      ),
    );
  }
}
