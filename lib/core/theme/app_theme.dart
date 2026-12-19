import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NeonColors {
  static const Color background = Color(0xFF0A0E1A);
  static const Color surface = Color(0xFF12182B);
  static const Color cardGlass = Color(0xFF161F36);

  static const Color neonCyan = Color(0xFF00F5FF);
  static const Color neonPink = Color(0xFFFF2A85);
  static const Color neonWhiteCore = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8A99B8);
}

class AppTheme {
  static ThemeData get darkNeonTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeonColors.background,
      fontFamily: GoogleFonts.orbitron().fontFamily,
      useMaterial3: true,
    );
  }

  static List<BoxShadow> neonGlow(Color color, {double intensity = 1.0}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.55 * intensity),
        blurRadius: 14 * intensity,
        spreadRadius: 1,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.25 * intensity),
        blurRadius: 28 * intensity,
        spreadRadius: 4,
      ),
    ];
  }

  static TextStyle neonTextStyle({
    required double fontSize,
    required Color glowColor,
    Color textColor = Colors.white,
    FontWeight fontWeight = FontWeight.bold,
    double letterSpacing = 2.0,
  }) {
    return GoogleFonts.orbitron(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: textColor,
      letterSpacing: letterSpacing,
      shadows: [
        Shadow(color: glowColor, blurRadius: 10),
        Shadow(color: glowColor.withValues(alpha: 0.6), blurRadius: 22),
      ],
    );
  }
}
