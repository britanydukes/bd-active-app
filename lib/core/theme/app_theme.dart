import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    scaffoldBackgroundColor: AppColors.background,

    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Colors.black,
      onPrimary: Colors.white,
      secondary: Colors.black,
      onSecondary: Colors.white,
      error: Colors.red,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Colors.black,
    ),

    // 🔥 TEXT THEME
    textTheme: GoogleFonts.oswaldTextTheme().copyWith(
      bodyLarge: GoogleFonts.poppins(
        color: Colors.black,
        fontSize: 16,
      ),
      bodyMedium: GoogleFonts.poppins(
        color: Colors.black87,
        fontSize: 14,
      ),
    ),

    // 🔥 APP BAR
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      elevation: 0,
      centerTitle: true,
      toolbarHeight: 75,
      titleTextStyle: GoogleFonts.oswald(
        color: Colors.black,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
    ),

    // 🔥 CARDS (for dashboard later)
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
    ),

    // 🔥 NAVIGATION BAR (THIS IS WHAT YOU WANTED)
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.black,
      elevation: 8,
      indicatorColor: Colors.white.withOpacity(0.08),

      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(
          color: Colors.white70,
          fontSize: 11,
        );
      }),

      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(
            color: Colors.white,
            size: 22,
          );
        }
        return const IconThemeData(
          color: Colors.white70,
          size: 20,
        );
      }),
    ),
  );
}