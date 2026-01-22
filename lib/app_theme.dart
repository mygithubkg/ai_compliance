import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color Palette
  static const Color background = Color(0xFF0A0E14); // Deep Void
  static const Color surface = Color(0xFF1A1F26); // Glass Surface
  static const Color primaryAccent = Color(0xFF00F0FF); // Electric Cyan
  static const Color secondary = Color(0xFF7000FF); // Electric Violet
  static const Color error = Color(0xFFFF2A6D); // Neon Red
  static const Color textHeadline = Color(0xFFFFFFFF); // White
  static const Color textBody = Color(0xFFE0E6ED); // Light Gray

  // Glass Surface with Opacity
  static Color get surfaceGlass => surface.withOpacity(0.6);

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryAccent,
      colorScheme: ColorScheme.dark(
        background: background,
        surface: surface,
        primary: primaryAccent,
        secondary: secondary,
        error: error,
        onBackground: textBody,
        onSurface: textBody,
        onPrimary: background,
        onSecondary: textHeadline,
        onError: textHeadline,
      ),
      
      // Typography
      textTheme: TextTheme(
        // Headlines - Space Grotesk Bold
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        displaySmall: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        headlineLarge: GoogleFonts.spaceGrotesk(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        headlineSmall: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
        
        // Body - Inter Regular
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: textBody,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: textBody,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: textBody,
        ),
        
        // Labels
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: textBody,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textBody,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: textBody,
        ),
      ),
      
      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textHeadline,
        ),
      ),
      
      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primaryAccent,
        unselectedItemColor: textBody.withOpacity(0.5),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  // Code/Data Typography - JetBrains Mono
  static TextStyle get codeStyle => GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textBody,
  );

  static TextStyle get codeBoldStyle => GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: textHeadline,
  );
}
