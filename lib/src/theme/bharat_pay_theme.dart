/// BharatPayTheme — Material3 theme configuration for bharat_pay_kit.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bharat_pay_colors.dart';

/// Provides light and dark [ThemeData] and shared text styles for
/// all bharat_pay_kit widgets.
///
/// Apply [BharatPayTheme.lightTheme] or [BharatPayTheme.darkTheme] to your
/// [MaterialApp] for consistent styling:
///
/// ```dart
/// MaterialApp(
///   theme: BharatPayTheme.lightTheme,
///   darkTheme: BharatPayTheme.darkTheme,
/// );
/// ```
abstract final class BharatPayTheme {
  // ─── Themes ──────────────────────────────────────────────────────────────

  /// Full Material3 light theme using [BharatPayColors].
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: BharatPayColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: BharatPayColors.surface,
      textTheme: _textTheme(Brightness.light),
      appBarTheme: AppBarTheme(
        backgroundColor: BharatPayColors.surface,
        foregroundColor: BharatPayColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: headingStyle.copyWith(fontSize: 18),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BharatPayColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: buttonStyle,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: BharatPayColors.primary.withAlpha(80)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: BharatPayColors.primary, width: 2),
        ),
      ),
    );
  }

  /// Full Material3 dark theme using [BharatPayColors] dark variants.
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: BharatPayColors.primary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      textTheme: _textTheme(Brightness.dark),
      appBarTheme: AppBarTheme(
        backgroundColor: BharatPayColors.surfaceDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: headingStyle.copyWith(fontSize: 18, color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: BharatPayColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: buttonStyle,
        ),
      ),
      cardTheme: CardThemeData(
        color: BharatPayColors.surfaceDark,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ─── Text Styles ─────────────────────────────────────────────────────────

  /// Poppins 20px bold — section headings.
  static TextStyle get headingStyle => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: BharatPayColors.textPrimary,
      );

  /// DM Sans 14px regular — body copy.
  static TextStyle get bodyStyle => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: BharatPayColors.textSecondary,
      );

  /// Poppins 32px bold — large amount display.
  static TextStyle get amountStyle => GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: BharatPayColors.textPrimary,
      );

  /// Rajdhani 18px with letter-spacing — credit/debit card numbers.
  static TextStyle get cardNumberStyle => GoogleFonts.rajdhani(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.5,
        color: Colors.white,
      );

  /// Poppins 16px semibold — button labels.
  static TextStyle get buttonStyle => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // ─── Private ─────────────────────────────────────────────────────────────

  static TextTheme _textTheme(Brightness brightness) {
    final baseColor = brightness == Brightness.light
        ? BharatPayColors.textPrimary
        : Colors.white;
    return GoogleFonts.poppinsTextTheme().apply(
      bodyColor: baseColor,
      displayColor: baseColor,
    );
  }
}
