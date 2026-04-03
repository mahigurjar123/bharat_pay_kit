/// Unit tests for bharat_pay_kit.
library;

import 'package:bharat_pay_kit/bharat_pay_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ─── BharatPayException ─────────────────────────────────────────────────

  group('BharatPayException', () {
    test('invalidAmount has code 1001', () {
      final e = BharatPayException.invalidAmount();
      expect(e.code, equals(1001));
      expect(e.message, contains('greater than zero'));
    });

    test('invalidEmail has code 1002', () {
      final e = BharatPayException.invalidEmail();
      expect(e.code, equals(1002));
    });

    test('gatewayNotConfigured contains gateway name', () {
      final e = BharatPayException.gatewayNotConfigured('Razorpay');
      expect(e.code, equals(1003));
      expect(e.gatewayName, equals('Razorpay'));
      expect(e.message, contains('Razorpay'));
    });

    test('networkError has code 1004', () {
      expect(BharatPayException.networkError().code, equals(1004));
    });

    test('userCancelled has code 1005', () {
      expect(BharatPayException.userCancelled().code, equals(1005));
    });

    test('toString includes code and message', () {
      final e = BharatPayException.invalidAmount();
      expect(e.toString(), contains('BharatPayException'));
      expect(e.toString(), contains('1001'));
    });
  });

  // ─── PaymentRequest ─────────────────────────────────────────────────────

  group('PaymentRequest.validate()', () {
    test('throws on amount = 0', () {
      expect(
        () => PaymentRequest(
          amount: 0,
          orderId: 'o1',
          customerName: 'Test',
          customerEmail: 'test@test.com',
          customerPhone: '9999999999',
        ).validate(),
        throwsA(isA<BharatPayException>()),
      );
    });

    test('throws on negative amount', () {
      expect(
        () => PaymentRequest(
          amount: -100,
          orderId: 'o1',
          customerName: 'Test',
          customerEmail: 'test@test.com',
          customerPhone: '9999999999',
        ).validate(),
        throwsA(isA<BharatPayException>()),
      );
    });

    test('throws on empty orderId', () {
      expect(
        () => PaymentRequest(
          amount: 100,
          orderId: '',
          customerName: 'Test',
          customerEmail: 'test@test.com',
          customerPhone: '9999999999',
        ).validate(),
        throwsA(isA<BharatPayException>()),
      );
    });

    test('throws on invalid email', () {
      expect(
        () => PaymentRequest(
          amount: 100,
          orderId: 'o1',
          customerName: 'Test',
          customerEmail: 'not-an-email',
          customerPhone: '9999999999',
        ).validate(),
        throwsA(isA<BharatPayException>()),
      );
    });

    test('does not throw on valid request', () {
      expect(
        () => PaymentRequest(
          amount: 100,
          orderId: 'order_123',
          customerName: 'Priya',
          customerEmail: 'priya@example.com',
          customerPhone: '9876543210',
        ).validate(),
        returnsNormally,
      );
    });
  });

  // ─── PaymentResponse ────────────────────────────────────────────────────

  group('PaymentResponse', () {
    test('success factory sets isSuccess = true', () {
      final r = PaymentResponse.success(gateway: PaymentGateway.razorpay);
      expect(r.isSuccess, isTrue);
      expect(r.isFailure, isFalse);
    });

    test('failure factory sets isSuccess = false', () {
      final r = PaymentResponse.failure(
        gateway: PaymentGateway.razorpay,
        errorMessage: 'Declined',
      );
      expect(r.isSuccess, isFalse);
      expect(r.isFailure, isTrue);
      expect(r.errorMessage, equals('Declined'));
    });

    test('success toMap contains gateway name', () {
      final r = PaymentResponse.success(gateway: PaymentGateway.stripe);
      final map = r.toMap();
      expect(map['gateway'], equals('stripe'));
      expect(map['isSuccess'], isTrue);
    });
  });

  // ─── CurrencyFormatter ──────────────────────────────────────────────────

  group('CurrencyFormatter', () {
    test('format(999.0) returns ₹ 999.00', () {
      expect(CurrencyFormatter.format(999.0), equals('₹ 999.00'));
    });

    test('format(1000.0) for USD returns \$ 1,000.00', () {
      expect(
        CurrencyFormatter.format(1000.0, currency: 'USD'),
        equals('\$ 1,000.00'),
      );
    });

    test('toSmallestUnit(10.0) returns 1000', () {
      expect(CurrencyFormatter.toSmallestUnit(10.0), equals(1000));
    });

    test('fromSmallestUnit(1000) returns 10.0', () {
      expect(CurrencyFormatter.fromSmallestUnit(1000), equals(10.0));
    });

    test('currencySymbol returns ₹ for INR', () {
      expect(CurrencyFormatter.currencySymbol('INR'), equals('₹'));
    });

    test('currencySymbol returns \$ for USD', () {
      expect(CurrencyFormatter.currencySymbol('USD'), equals('\$'));
    });
  });

  // ─── AmountValidator ────────────────────────────────────────────────────

  group('AmountValidator', () {
    test('isValid(0) returns false', () {
      expect(AmountValidator.isValid(0), isFalse);
    });

    test('isValid(-1) returns false', () {
      expect(AmountValidator.isValid(-1), isFalse);
    });

    test('isValid(100) returns true', () {
      expect(AmountValidator.isValid(100), isTrue);
    });

    test('isWithinLimit(50000) with default cap returns true', () {
      expect(AmountValidator.isWithinLimit(50000), isTrue);
    });

    test('isWithinLimit(200000) with default cap returns false', () {
      expect(AmountValidator.isWithinLimit(200000), isFalse);
    });

    test('validate(0) returns non-null error string', () {
      expect(AmountValidator.validate(0), isNotNull);
    });

    test('validate(100) returns null', () {
      expect(AmountValidator.validate(100), isNull);
    });

    test('round(99.999) returns 100.0', () {
      expect(AmountValidator.round(99.999), equals(100.0));
    });
  });

  // ─── CardTypeDetector ───────────────────────────────────────────────────

  group('CardTypeDetector', () {
    test('detects Visa from 4111111111111111', () {
      expect(
        CardTypeDetector.detect('4111111111111111'),
        equals(CardType.visa),
      );
    });

    test('detects Mastercard from 5200000000000000', () {
      expect(
        CardTypeDetector.detect('5200000000000000'),
        equals(CardType.mastercard),
      );
    });

    test('detects RuPay from 6000000000000000', () {
      expect(
        CardTypeDetector.detect('6000000000000000'),
        equals(CardType.rupay),
      );
    });

    test('detects Amex from 371449635398431', () {
      expect(
        CardTypeDetector.detect('371449635398431'),
        equals(CardType.amex),
      );
    });

    test('returns unknown for empty string', () {
      expect(CardTypeDetector.detect(''), equals(CardType.unknown));
    });

    test('getDisplayName returns Visa', () {
      expect(CardTypeDetector.getDisplayName(CardType.visa), equals('Visa'));
    });

    test('getMask for Amex is 4-6-5 format', () {
      expect(
        CardTypeDetector.getMask(CardType.amex),
        equals('XXXX XXXXXX XXXXX'),
      );
    });
  });
}
