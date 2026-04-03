/// Custom exception type for bharat_pay_kit errors.
library;

/// Thrown when bharat_pay_kit encounters an error during payment processing.
///
/// Use [BharatPayException.message] to display a user-friendly error and
/// [BharatPayException.code] for programmatic error handling.
class BharatPayException implements Exception {
  /// Human-readable description of the error.
  final String message;

  /// Optional numeric error code for programmatic handling.
  final int? code;

  /// Name of the gateway that produced this error, if applicable.
  final String? gatewayName;

  /// The original error or exception, for debugging purposes.
  final dynamic originalError;

  /// Creates a [BharatPayException] with the given [message].
  const BharatPayException(
    this.message, {
    this.code,
    this.gatewayName,
    this.originalError,
  });

  // ─── Factories ────────────────────────────────────────────────────────────

  /// Thrown when the payment amount is zero or negative.
  factory BharatPayException.invalidAmount() => const BharatPayException(
        'Payment amount must be greater than zero.',
        code: 1001,
      );

  /// Thrown when the customer e-mail address is malformed.
  factory BharatPayException.invalidEmail() => const BharatPayException(
        'The provided customer email address is invalid.',
        code: 1002,
      );

  /// Thrown when [BharatPayKit.pay] is called before [BharatPayKit.init].
  factory BharatPayException.gatewayNotConfigured(String gatewayName) =>
      BharatPayException(
        '$gatewayName is not configured. Call BharatPayKit.init() first.',
        code: 1003,
        gatewayName: gatewayName,
      );

  /// Thrown on network connectivity failures.
  factory BharatPayException.networkError() => const BharatPayException(
        'A network error occurred. Please check your connection and try again.',
        code: 1004,
      );

  /// Thrown when the user cancels the payment flow.
  factory BharatPayException.userCancelled() => const BharatPayException(
        'Payment was cancelled by the user.',
        code: 1005,
      );

  /// Thrown when the order ID is empty or invalid.
  factory BharatPayException.invalidOrderId() => const BharatPayException(
        'Order ID must not be empty.',
        code: 1006,
      );

  @override
  String toString() {
    final codePart = code != null ? ' [Code: $code]' : '';
    final gatewayPart =
        gatewayName != null ? ' (Gateway: $gatewayName)' : '';
    return 'BharatPayException: $message$codePart$gatewayPart';
  }
}
