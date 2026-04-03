/// Payment response model for bharat_pay_kit.
library;

import 'payment_gateway_enum.dart';

/// Encapsulates the result of a payment transaction.
///
/// Returned by [BharatPayKit.pay] regardless of outcome. Always check
/// [isSuccess] before accessing [paymentId] or other success fields.
///
/// ```dart
/// final response = await BharatPayKit.pay(request, context: context);
/// if (response.isSuccess) {
///   print('Payment ID: ${response.paymentId}');
/// } else {
///   print('Error: ${response.errorMessage}');
/// }
/// ```
class PaymentResponse {
  /// `true` if the payment was completed successfully.
  final bool isSuccess;

  /// Gateway-assigned payment / transaction ID on success.
  final String? paymentId;

  /// Order ID echoed back from the gateway.
  final String? orderId;

  /// Payment signature for server-side verification (Razorpay, etc.).
  final String? signature;

  /// Amount actually charged, returned by the gateway.
  final double? amount;

  /// ISO 4217 currency code of the transaction.
  final String? currency;

  /// The gateway that processed this payment.
  final PaymentGateway gateway;

  /// Human-readable error description on failure.
  final String? errorMessage;

  /// Numeric error code returned by the gateway on failure.
  final int? errorCode;

  /// The raw response map from the gateway SDK for advanced use.
  final Map<String, dynamic>? rawResponse;

  /// UTC timestamp when this response was created.
  final DateTime timestamp;

  /// Creates a [PaymentResponse].
  const PaymentResponse._({
    required this.isSuccess,
    required this.gateway,
    required this.timestamp,
    this.paymentId,
    this.orderId,
    this.signature,
    this.amount,
    this.currency,
    this.errorMessage,
    this.errorCode,
    this.rawResponse,
  });

  /// Creates a successful [PaymentResponse].
  ///
  /// At minimum [gateway] and [orderId] should be provided.
  factory PaymentResponse.success({
    required PaymentGateway gateway,
    String? paymentId,
    String? orderId,
    String? signature,
    double? amount,
    String? currency,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentResponse._(
      isSuccess: true,
      gateway: gateway,
      timestamp: DateTime.now().toUtc(),
      paymentId: paymentId,
      orderId: orderId,
      signature: signature,
      amount: amount,
      currency: currency,
      rawResponse: rawResponse,
    );
  }

  /// Creates a failure [PaymentResponse].
  ///
  /// Always provide [errorMessage] so the UI can display a useful message.
  factory PaymentResponse.failure({
    required PaymentGateway gateway,
    String? errorMessage,
    int? errorCode,
    String? orderId,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentResponse._(
      isSuccess: false,
      gateway: gateway,
      timestamp: DateTime.now().toUtc(),
      errorMessage: errorMessage ?? 'Payment failed. Please try again.',
      errorCode: errorCode,
      orderId: orderId,
      rawResponse: rawResponse,
    );
  }

  /// Convenience getter — `true` when [isSuccess] is `false`.
  bool get isFailure => !isSuccess;

  /// Serialises this response to a [Map].
  Map<String, dynamic> toMap() {
    return {
      'isSuccess': isSuccess,
      'paymentId': paymentId,
      'orderId': orderId,
      'signature': signature,
      'amount': amount,
      'currency': currency,
      'gateway': gateway.name,
      'errorMessage': errorMessage,
      'errorCode': errorCode,
      'rawResponse': rawResponse,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  String toString() {
    if (isSuccess) {
      return 'PaymentResponse.success(paymentId: $paymentId, gateway: ${gateway.name})';
    }
    return 'PaymentResponse.failure(error: $errorMessage, gateway: ${gateway.name})';
  }
}
