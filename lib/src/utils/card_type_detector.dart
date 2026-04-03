/// Card type detection utilities for bharat_pay_kit.
library;

/// Represents the detected type of a payment card.
enum CardType {
  /// Visa — starts with 4.
  visa,

  /// Mastercard — starts with 51–55 or 2221–2720.
  mastercard,

  /// RuPay — starts with 6.
  rupay,

  /// American Express — starts with 34 or 37.
  amex,

  /// Unknown / undetected card type.
  unknown,
}

/// Detects the card type from a card number prefix.
///
/// Used by [BharatPayCardWidget] to display the correct card brand label.
abstract final class CardTypeDetector {
  /// Detects the [CardType] from a card [cardNumber] string.
  ///
  /// Accepts numbers with or without spaces/dashes.
  /// Returns [CardType.unknown] if the number is empty or unrecognised.
  static CardType detect(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return CardType.unknown;

    // Amex: 34 or 37
    if (digits.startsWith('34') || digits.startsWith('37')) {
      return CardType.amex;
    }

    // Mastercard: 51–55
    final first2 = int.tryParse(digits.length >= 2 ? digits.substring(0, 2) : '');
    if (first2 != null && first2 >= 51 && first2 <= 55) {
      return CardType.mastercard;
    }

    // Mastercard: 2221–2720
    final first4 = int.tryParse(digits.length >= 4 ? digits.substring(0, 4) : '');
    if (first4 != null && first4 >= 2221 && first4 <= 2720) {
      return CardType.mastercard;
    }

    // Visa: 4
    if (digits.startsWith('4')) return CardType.visa;

    // RuPay: 6
    if (digits.startsWith('6')) return CardType.rupay;

    return CardType.unknown;
  }

  /// Returns the human-readable display name for a [CardType].
  static String getDisplayName(CardType type) {
    switch (type) {
      case CardType.visa:
        return 'Visa';
      case CardType.mastercard:
        return 'Mastercard';
      case CardType.rupay:
        return 'RuPay';
      case CardType.amex:
        return 'Amex';
      case CardType.unknown:
        return 'Card';
    }
  }

  /// Returns the input mask for a [CardType].
  ///
  /// Amex uses 4-6-5 format; all others use 4-4-4-4.
  static String getMask(CardType type) {
    return type == CardType.amex
        ? 'XXXX XXXXXX XXXXX'
        : 'XXXX XXXX XXXX XXXX';
  }

  /// Formats a raw card number string according to its mask.
  static String formatNumber(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    final type = detect(digits);
    final buffer = StringBuffer();
    final groups = type == CardType.amex ? [4, 6, 5] : [4, 4, 4, 4];
    var index = 0;
    for (var i = 0; i < groups.length; i++) {
      if (index >= digits.length) break;
      if (i > 0) buffer.write(' ');
      final end = (index + groups[i]).clamp(0, digits.length);
      buffer.write(digits.substring(index, end));
      index += groups[i];
    }
    return buffer.toString();
  }
}
