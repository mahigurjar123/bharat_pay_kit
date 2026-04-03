/// Enumerates all supported Indian payment gateways in bharat_pay_kit.
///
/// Each value maps to a concrete [BaseGateway] implementation.
library;

/// Represents all supported payment gateways.
///
/// Use this enum to configure [BharatPayKit.init] and select the gateway
/// that matches your integration requirements.
enum PaymentGateway {
  /// Razorpay — supports UPI, Cards, Netbanking, and Wallets.
  ///
  /// Requires `razorpay_flutter` SDK. Widely used across India.
  razorpay,

  /// Cashfree — supports Payment Sessions, UPI, and Cards.
  ///
  /// Known for developer-friendly APIs and fast settlements.
  cashfree,

  /// PhonePe — UPI intent-based payments via the PhonePe app.
  ///
  /// Launches PhonePe directly on Android via deep link.
  phonePe,

  /// Paytm — supports Paytm Wallet, UPI, Cards, and Netbanking.
  ///
  /// Largest wallet ecosystem in India.
  paytm,

  /// Google Pay — UPI payments via Google's Tez payment platform.
  ///
  /// Launched using the `tez://` deep-link scheme on Android.
  googlePay,

  /// PayU — all payment modes via the PayU CheckoutPro SDK.
  ///
  /// Supports EMI, Saved Cards, UPI, and international payments.
  payU,

  /// Stripe — international card payments via the Stripe SDK.
  ///
  /// Best suited for international-facing products.
  stripe,

  /// CCAvenue — WebView-based payment integration.
  ///
  /// One of India's oldest payment processors; supports 200+ payment methods.
  ccAvenue,

  /// Instamojo — REST API + WebView payment link flow.
  ///
  /// Popular with Indian SMEs and individual sellers.
  instamojo,

  /// UPI Generic — launches any UPI-compatible app on the device.
  ///
  /// Uses the standard `upi://pay` deep-link, works with any UPI app.
  upiGeneric;

  /// Human-readable display name for this gateway.
  String get displayName {
    switch (this) {
      case PaymentGateway.razorpay:
        return 'Razorpay';
      case PaymentGateway.cashfree:
        return 'Cashfree';
      case PaymentGateway.phonePe:
        return 'PhonePe';
      case PaymentGateway.paytm:
        return 'Paytm';
      case PaymentGateway.googlePay:
        return 'Google Pay';
      case PaymentGateway.payU:
        return 'PayU';
      case PaymentGateway.stripe:
        return 'Stripe';
      case PaymentGateway.ccAvenue:
        return 'CCAvenue';
      case PaymentGateway.instamojo:
        return 'Instamojo';
      case PaymentGateway.upiGeneric:
        return 'UPI';
    }
  }

  /// One-line description of this gateway's primary use case.
  String get description {
    switch (this) {
      case PaymentGateway.razorpay:
        return 'Cards, UPI, Netbanking & Wallets';
      case PaymentGateway.cashfree:
        return 'Fast settlement with UPI & Cards';
      case PaymentGateway.phonePe:
        return 'UPI via PhonePe app intent';
      case PaymentGateway.paytm:
        return 'Paytm Wallet, UPI & Cards';
      case PaymentGateway.googlePay:
        return 'UPI via Google Pay (Tez)';
      case PaymentGateway.payU:
        return 'All payment modes via PayU';
      case PaymentGateway.stripe:
        return 'International Cards via Stripe';
      case PaymentGateway.ccAvenue:
        return '200+ modes via CCAvenue WebView';
      case PaymentGateway.instamojo:
        return 'Payment links via Instamojo';
      case PaymentGateway.upiGeneric:
        return 'Any UPI app on the device';
    }
  }

  /// Placeholder path for the gateway logo asset.
  ///
  /// In a real integration, replace with bundled SVG/PNG assets.
  String get logoAsset {
    switch (this) {
      case PaymentGateway.razorpay:
        return 'packages/bharat_pay_kit/images/razorpay.png';
      case PaymentGateway.cashfree:
        return 'packages/bharat_pay_kit/images/cashfree.png';
      case PaymentGateway.phonePe:
        return 'packages/bharat_pay_kit/images/phonepe.png';
      case PaymentGateway.paytm:
        return 'packages/bharat_pay_kit/images/paytm.png';
      case PaymentGateway.googlePay:
        return 'packages/bharat_pay_kit/images/gpay.png';
      case PaymentGateway.payU:
        return 'packages/bharat_pay_kit/images/payu.png';
      case PaymentGateway.stripe:
        return 'packages/bharat_pay_kit/images/stripe.png';
      case PaymentGateway.ccAvenue:
        return 'packages/bharat_pay_kit/images/ccavenue.png';
      case PaymentGateway.instamojo:
        return 'packages/bharat_pay_kit/images/instamojo.png';
      case PaymentGateway.upiGeneric:
        return 'packages/bharat_pay_kit/images/upi.png';
    }
  }
}
