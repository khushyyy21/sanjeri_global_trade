import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Golden theme colors
  static const Color primaryGold = Color(0xFFD4AF37); // Classic Metallic Gold
  static const Color darkGold = Color(0xFF996515); // Darker shade for contrast
  static const Color lightGold = Color(0xFFF9F6EE); // Very light gold for backgrounds
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Color(0xFFEEEEEE);
  static const Color textDark = Color(0xFF1A1A1A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: white,
      colorScheme: const ColorScheme.light(
        primary: primaryGold,
        secondary: black,
        surface: white,
        onPrimary: black,
        onSecondary: white,
        onSurface: textDark,
      ),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        titleLarge: GoogleFonts.outfit(
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontWeight: FontWeight.w900,
          color: textDark,
          letterSpacing: 0.5,
        ),
        bodyLarge: GoogleFonts.outfit(
          color: textDark,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: Colors.grey[800],
          fontSize: 14,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: white,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: black),
        titleTextStyle: TextStyle(
          color: textDark,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: black, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: black, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: primaryGold, width: 2.0),
          borderRadius: BorderRadius.zero,
        ),
        errorBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
        labelStyle: const TextStyle(color: black),
        floatingLabelStyle: const TextStyle(color: primaryGold),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: black,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: black, width: 1.5),
            borderRadius: BorderRadius.zero,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: black,
          side: const BorderSide(color: black, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: black, width: 1.5),
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }

  // Border helper style
  static BoxBorder get blackBorder => Border.all(color: black, width: 1.5);
  
  // Custom container decoration
  static BoxDecoration goldenCardDecoration({Color color = white}) {
    return BoxDecoration(
      color: color,
      border: getBorder(),
      boxShadow: const [
        BoxShadow(
          color: black,
          offset: Offset(4, 4),
          blurRadius: 0,
        ),
      ],
    );
  }

  static Border getBorder({double width = 1.5}) {
    return Border.all(color: black, width: width);
  }
}
