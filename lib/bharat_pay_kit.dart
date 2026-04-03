/// BharatPayKit — Unified Flutter payment gateway package for India.
///
/// Exposes a single consistent API for 10 major Indian payment gateways.
/// Import this library to access all public classes, enums, and widgets.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:bharat_pay_kit/bharat_pay_kit.dart';
///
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
/// ```
library bharat_pay_kit;

// ─── Core ─────────────────────────────────────────────────────────────────────
export 'src/core/bharat_pay_kit_base.dart' show BharatPayKit;
export 'src/core/payment_gateway_enum.dart' show PaymentGateway;
export 'src/core/payment_environment.dart' show PayEnvironment;
export 'src/core/gateway_config.dart' show GatewayConfig;
export 'src/core/payment_request.dart' show PaymentRequest;
export 'src/core/payment_response.dart' show PaymentResponse;
export 'src/core/bharat_pay_exception.dart' show BharatPayException;

// ─── Theme ────────────────────────────────────────────────────────────────────
export 'src/theme/bharat_pay_colors.dart' show BharatPayColors;
export 'src/theme/bharat_pay_theme.dart' show BharatPayTheme;

// ─── Widgets ──────────────────────────────────────────────────────────────────
export 'src/widgets/bharat_pay_button.dart' show BharatPayButton;
export 'src/widgets/bharat_pay_sheet.dart' show BharatPaySheet;
export 'src/widgets/bharat_pay_card_widget.dart' show BharatPayCardWidget;
export 'src/widgets/bharat_pay_status_widget.dart' show BharatPayStatusWidget;
export 'src/widgets/bharat_pay_gateway_selector.dart'
    show BharatPayGatewaySelector;

// ─── Animations ───────────────────────────────────────────────────────────────
export 'src/animations/card_flip_animation.dart' show CardFlipAnimation;
export 'src/animations/success_animation.dart' show SuccessAnimationWidget;
export 'src/animations/failure_animation.dart' show FailureAnimationWidget;
export 'src/animations/processing_animation.dart'
    show ProcessingAnimationWidget;
export 'src/animations/shimmer_loader.dart' show ShimmerLoader;

// ─── Utils ────────────────────────────────────────────────────────────────────
export 'src/utils/currency_formatter.dart' show CurrencyFormatter;
export 'src/utils/card_type_detector.dart' show CardTypeDetector, CardType;
export 'src/utils/amount_validator.dart' show AmountValidator;
export 'src/utils/gateway_logo_helper.dart' show GatewayLogoHelper;
