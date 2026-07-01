import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralised Material 3 theme. Dark by default to match the "bomb defusal
/// room" tone; toggled by SettingsService.darkMode for light mode too.
class AppTheme {
  AppTheme._();

  static const Color seed = Color(0xFFFF3B30); // alarm red
  static const Color bgDark = Color(0xFF0B0E14);
  static const Color surfaceDark = Color(0xFF161A23);

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ).copyWith(
        surface: surfaceDark,
      ),
      scaffoldBackgroundColor: bgDark,
    );
    final textTheme = GoogleFonts.orbitronTextTheme(base.textTheme).copyWith(
      bodyMedium: GoogleFonts.rajdhani(textStyle: base.textTheme.bodyMedium, fontSize: 16),
      bodyLarge: GoogleFonts.rajdhani(textStyle: base.textTheme.bodyLarge, fontSize: 18),
    );
    return base.copyWith(
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
    );
    return base.copyWith(
      textTheme: GoogleFonts.orbitronTextTheme(base.textTheme),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
