/// 3D flip credit/debit card widget for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../animations/card_flip_animation.dart';
import '../theme/bharat_pay_colors.dart';
import '../utils/card_type_detector.dart';

/// An interactive 3-D credit/debit card widget.
///
/// Displays front and back faces. Tap the card to flip it with a horizontal
/// 3-D rotation animation.
///
/// ```dart
/// BharatPayCardWidget(
///   cardNumber: '4111111111111111',
///   cardHolderName: 'Aarav Sharma',
///   expiryDate: '12/27',
///   cvv: '123',
/// )
/// ```
class BharatPayCardWidget extends StatefulWidget {
  /// The 16-digit card number (spaces and dashes are stripped automatically).
  final String cardNumber;

  /// The full name of the card holder.
  final String cardHolderName;

  /// Expiry date in `MM/YY` format.
  final String expiryDate;

  /// CVV / CVC displayed on the back face.
  final String? cvv;

  /// Detected card type — auto-detected from [cardNumber] if not supplied.
  final CardType? cardType;

  /// Custom gradient colors. Defaults to [BharatPayColors.cardGradient].
  final List<Color>? gradientColors;

  /// Creates a [BharatPayCardWidget].
  const BharatPayCardWidget({
    super.key,
    required this.cardNumber,
    required this.cardHolderName,
    required this.expiryDate,
    this.cvv,
    this.cardType,
    this.gradientColors,
  });

  @override
  State<BharatPayCardWidget> createState() => _BharatPayCardWidgetState();
}

class _BharatPayCardWidgetState extends State<BharatPayCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CardFlipAnimation _flipAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _flipAnim = CardFlipAnimation(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _maskedNumber {
    final digits =
        widget.cardNumber.replaceAll(RegExp(r'\D'), '').padRight(16, '•');
    final type = widget.cardType ?? CardTypeDetector.detect(digits);
    final groups = type == CardType.amex ? [4, 6, 5] : [4, 4, 4, 4];
    final sb = StringBuffer();
    var i = 0;
    for (var g = 0; g < groups.length; g++) {
      if (g > 0) sb.write(' ');
      final seg = digits.substring(i, (i + groups[g]).clamp(0, digits.length));
      // Mask all but last group
      sb.write(g < groups.length - 1
          ? seg.replaceAll(RegExp(r'\d'), '•')
          : seg);
      i += groups[g];
    }
    return sb.toString();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: widget.gradientColors ??
          const [
            BharatPayColors.primary,
            BharatPayColors.secondary,
            BharatPayColors.accent,
          ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final cardType =
        widget.cardType ?? CardTypeDetector.detect(widget.cardNumber);

    return GestureDetector(
      onTap: _flipAnim.flip,
      child: SizedBox(
        width: 340,
        height: 200,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final isFront = _flipAnim.isShowingFront;
            final angle = isFront
                ? _flipAnim.frontAnimation.value
                : _flipAnim.backAnimation.value;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: isFront
                  ? _CardFront(
                      maskedNumber: _maskedNumber,
                      cardHolderName: widget.cardHolderName,
                      expiryDate: widget.expiryDate,
                      cardType: cardType,
                      gradient: gradient,
                    )
                  : _CardBack(
                      cvv: widget.cvv ?? '•••',
                      gradient: gradient,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  final String maskedNumber;
  final String cardHolderName;
  final String expiryDate;
  final CardType cardType;
  final LinearGradient gradient;

  const _CardFront({
    required this.maskedNumber,
    required this.cardHolderName,
    required this.expiryDate,
    required this.cardType,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BharatPayColors.primary.withAlpha(80),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Chip
              Container(
                width: 42,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              // Card type
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  CardTypeDetector.getDisplayName(cardType),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            maskedNumber,
            style: GoogleFonts.rajdhani(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CARD HOLDER',
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      color: Colors.white70,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    cardHolderName.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'EXPIRES',
                    style: GoogleFonts.dmSans(
                      fontSize: 9,
                      color: Colors.white70,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    expiryDate,
                    style: GoogleFonts.rajdhani(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  final String cvv;
  final LinearGradient gradient;

  const _CardBack({required this.cvv, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(3.14159),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: BharatPayColors.secondary.withAlpha(80),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 30),
            // Magnetic stripe
            Container(height: 44, color: Colors.black),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      cvv,
                      style: GoogleFonts.rajdhani(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                        color: BharatPayColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'CVV',
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
