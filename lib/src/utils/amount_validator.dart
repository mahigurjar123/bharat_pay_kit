/// Amount validation utilities for bharat_pay_kit.
library;

/// Validates and sanitises payment amounts.
///
/// Used internally by [PaymentRequest.validate] and [BharatPayButton].
abstract final class AmountValidator {
  /// Returns `true` if [amount] is a valid positive finite number.
  static bool isValid(double amount) {
    return amount > 0 && !amount.isNaN && !amount.isInfinite;
  }

  /// Returns `true` if [amount] is within the allowed [maxAmount].
  ///
  /// Default cap is ₹1,00,000 (one lakh).
  static bool isWithinLimit(double amount, {double maxAmount = 100000}) {
    return amount <= maxAmount;
  }

  /// Validates [amount] and returns an error string, or `null` if valid.
  ///
  /// Returns `null` when the amount is acceptable.
  static String? validate(double amount, {double maxAmount = 100000}) {
    if (amount.isNaN || amount.isInfinite) {
      return 'Please enter a valid amount.';
    }
    if (amount <= 0) {
      return 'Amount must be greater than ₹ 0.';
    }
    if (!isWithinLimit(amount, maxAmount: maxAmount)) {
      return 'Amount cannot exceed ₹ ${maxAmount.toStringAsFixed(0)}.';
    }
    return null;
  }

  /// Rounds [amount] to 2 decimal places.
  static double round(double amount) {
    return double.parse(amount.toStringAsFixed(2));
  }
}
