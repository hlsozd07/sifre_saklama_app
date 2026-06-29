import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core Colors for Soft Modern Theme
  static const Color backgroundStart = Color(0xFF1E1E2E); // Deep soft navy
  static const Color backgroundColor = backgroundStart;
  static const Color backgroundEnd = Color(0xFF2D2B42);   // Soft purple-grey
  static const Color primaryAccent = Color(0xFFB4A1FF);   // Soft lavender
  static const Color secondaryAccent = Color(0xFFFFB4A2); // Soft peach
  static const Color glassCardColor = Color(0x1AFFFFFF);  // Translucent white
  static const Color glassBorderColor = Color(0x26FFFFFF); // Soft semi-transparent white
  static const Color textColor = Color(0xFFF3F3F3);       // Off-white
  static const Color hintColor = Color(0xFF9E9CB5);       // Soft grey-purple

  // Text Styles (Using Poppins for a modern, friendly, geometric look)
  static TextStyle get displayLarge => GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textColor,
        letterSpacing: 1.0,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 18,
        color: textColor,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 16,
        color: textColor,
      );

  static TextStyle get labelLarge => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: 0.5,
      );

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundStart,
      primaryColor: primaryAccent,
      textTheme: TextTheme(
        displayLarge: displayLarge,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        labelLarge: labelLarge,
      ),
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        secondary: secondaryAccent,
        surface: glassCardColor,
      ),
    );
  }
}
