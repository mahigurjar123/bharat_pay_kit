/// Configuration model for a payment gateway.
library;

import 'payment_environment.dart';

/// Holds all configuration required to initialise a payment gateway.
///
/// Pass an instance of [GatewayConfig] to [BharatPayKit.init] when setting
/// up your chosen gateway.
///
/// ```dart
/// final config = GatewayConfig(
///   apiKey: 'rzp_test_xxxxxxxxxxxx',
///   secretKey: 'YOUR_SECRET',
///   environment: PayEnvironment.sandbox,
/// );
/// ```
class GatewayConfig {
  /// The public API key issued by the payment gateway.
  final String apiKey;

  /// The secret key (kept server-side when possible).
  final String? secretKey;

  /// The execution environment — defaults to [PayEnvironment.sandbox].
  final PayEnvironment environment;

  /// Merchant identifier used by some gateways (e.g. Paytm, CCAvenue).
  final String? merchantId;

  /// The URL the gateway redirects to after payment completes.
  final String? callbackUrl;

  /// Additional gateway-specific parameters (e.g. currency, theme).
  final Map<String, dynamic>? extraParams;

  /// Creates a [GatewayConfig].
  ///
  /// [apiKey] is required; all other fields are optional with sensible defaults.
  const GatewayConfig({
    required this.apiKey,
    this.secretKey,
    this.environment = PayEnvironment.sandbox,
    this.merchantId,
    this.callbackUrl,
    this.extraParams,
  });

  /// Creates a copy of this [GatewayConfig] with the given fields replaced.
  GatewayConfig copyWith({
    String? apiKey,
    String? secretKey,
    PayEnvironment? environment,
    String? merchantId,
    String? callbackUrl,
    Map<String, dynamic>? extraParams,
  }) {
    return GatewayConfig(
      apiKey: apiKey ?? this.apiKey,
      secretKey: secretKey ?? this.secretKey,
      environment: environment ?? this.environment,
      merchantId: merchantId ?? this.merchantId,
      callbackUrl: callbackUrl ?? this.callbackUrl,
      extraParams: extraParams ?? this.extraParams,
    );
  }

  /// Serialises this config to a [Map].
  Map<String, dynamic> toMap() {
    return {
      'apiKey': apiKey,
      'secretKey': secretKey,
      'environment': environment.name,
      'merchantId': merchantId,
      'callbackUrl': callbackUrl,
      'extraParams': extraParams,
    };
  }

  /// Deserialises a [GatewayConfig] from a [Map].
  factory GatewayConfig.fromMap(Map<String, dynamic> map) {
    return GatewayConfig(
      apiKey: map['apiKey'] as String,
      secretKey: map['secretKey'] as String?,
      environment: PayEnvironment.values.firstWhere(
        (e) => e.name == map['environment'],
        orElse: () => PayEnvironment.sandbox,
      ),
      merchantId: map['merchantId'] as String?,
      callbackUrl: map['callbackUrl'] as String?,
      extraParams: map['extraParams'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() =>
      'GatewayConfig(apiKey: $apiKey, environment: ${environment.name})';
}
