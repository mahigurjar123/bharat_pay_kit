/// Currency formatting utilities for bharat_pay_kit.
library;

/// Provides consistent currency formatting across all bharat_pay_kit widgets.
abstract final class CurrencyFormatter {
  /// Formats [amount] as a human-readable currency string.
  ///
  /// Examples:
  /// - `format(999.0)` → `'₹ 999.00'`
  /// - `format(1234.5, currency: 'USD')` → `'$ 1,234.50'`
  static String format(double amount, {String currency = 'INR'}) {
    final symbol = currencySymbol(currency);
    final rounded = amount.toStringAsFixed(2);
    // Insert comma separators for Indian numbering (or standard for others)
    final parts = rounded.split('.');
    final intPart = _addCommas(parts[0], currency);
    return '$symbol $intPart.${parts[1]}';
  }

  /// Formats large amounts in compact notation.
  ///
  /// Examples:
  /// - `formatCompact(1500)` → `'₹ 1.5K'`
  /// - `formatCompact(1200000)` → `'₹ 12L'` (Indian lakh notation)
  static String formatCompact(double amount, {String currency = 'INR'}) {
    final symbol = currencySymbol(currency);
    if (amount >= 10000000) {
      return '$symbol ${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '$symbol ${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '$symbol ${(amount / 1000).toStringAsFixed(1)}K';
    }
    return format(amount, currency: currency);
  }

  /// Converts [amount] from major unit (₹) to smallest unit (paise).
  ///
  /// Example: `toSmallestUnit(10.0)` → `1000`
  static int toSmallestUnit(double amount, {String currency = 'INR'}) {
    // Most currencies use 100 sub-units (paise, cents).
    return (amount * 100).round();
  }

  /// Converts [amount] from smallest unit (paise) to major unit (₹).
  ///
  /// Example: `fromSmallestUnit(1000)` → `10.0`
  static double fromSmallestUnit(int amount, {String currency = 'INR'}) {
    return amount / 100.0;
  }

  /// Returns the symbol for a given ISO 4217 [currency] code.
  ///
  /// Defaults to the currency code itself if not recognised.
  static String currencySymbol(String currency) {
    switch (currency.toUpperCase()) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'JPY':
        return '¥';
      case 'AED':
        return 'د.إ';
      case 'SGD':
        return 'S\$';
      case 'AUD':
        return 'A\$';
      case 'CAD':
        return 'C\$';
      default:
        return currency;
    }
  }

  // ─── Private ─────────────────────────────────────────────────────────────

  /// Adds comma separators. Uses Indian numbering system for INR.
  static String _addCommas(String intPart, String currency) {
    if (currency.toUpperCase() == 'INR') {
      return _indianNumberFormat(intPart);
    }
    // Standard Western: groups of 3
    final buffer = StringBuffer();
    final len = intPart.length;
    for (var i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) buffer.write(',');
      buffer.write(intPart[i]);
    }
    return buffer.toString();
  }

  static String _indianNumberFormat(String intPart) {
    if (intPart.length <= 3) return intPart;
    final buffer = StringBuffer();
    final len = intPart.length;
    // Last 3 digits, then groups of 2
    buffer.write(intPart.substring(0, len - 3));
    final leading = buffer.toString();
    final result = StringBuffer();
    for (var i = 0; i < leading.length; i++) {
      if (i > 0 && (leading.length - i) % 2 == 0) result.write(',');
      result.write(leading[i]);
    }
    if (result.isNotEmpty) result.write(',');
    result.write(intPart.substring(len - 3));
    return result.toString();
  }
}
