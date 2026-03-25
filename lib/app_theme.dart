import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ====================================================================
// 🎨 1. EL DICCIONARIO DE COLORES
// ====================================================================
class AppPalette {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color accentMain;
  final Color accentSoft;
  final Color textDark;
  final Color textMuted;
  final Color border;

  const AppPalette({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.accentMain,
    required this.accentSoft,
    required this.textDark,
    required this.textMuted,
    required this.border,
  });

  static const AppPalette sakuraQuartz = AppPalette(
    bgPrimary: Color(0xFFFDFBF7),
    bgSecondary: Color(0xFFF5DFE5),
    accentMain: Color(0xFFCB798B),
    accentSoft: Color(0xFFF0D5DB),
    textDark: Color(0xFF2C363F),
    textMuted: Color(0xFFA6A6A6),
    border: Color(0xFFEBE6E0),
  );

  static const AppPalette claretVelvet = AppPalette(
    bgPrimary: Color(0xFFFFF0F5),
    bgSecondary: Color(0xFFFFFFFF),
    accentMain: Color(0xFF7F1734),
    accentSoft: Color(0xFFE8D0D8),
    textDark: Color(0xFF3A1C24),
    textMuted: Color(0xFFB098A0),
    border: Color(0xFFF2E3E8),
  );

  static const AppPalette zenMatcha = AppPalette(
    bgPrimary: Color(0xFFFDFBF7),
    bgSecondary: Color(0xFFFFFFFF),
    accentMain: Color(0xFF939D7A),
    accentSoft: Color(0xFFE2E6DA),
    textDark: Color(0xFF2E332A),
    textMuted: Color(0xFFA1A69C),
    border: Color(0xFFEDEBE6),
  );

  static const AppPalette nakedClay = AppPalette(
    bgPrimary: Color(0xFFF9F7F1),
    bgSecondary: Color(0xFFFFFFFF),
    accentMain: Color(0xFFCBBEB5),
    accentSoft: Color(0xFFEBE6E2),
    textDark: Color(0xFF383533),
    textMuted: Color(0xFFA8A3A0),
    border: Color(0xFFEFECE6),
  );

  static const AppPalette slateMuse = AppPalette(
    bgPrimary: Color(0xFFFFFFFF),
    bgSecondary: Color(0xFFDFE2DC),
    accentMain: Color(0xFF8B9DA6),
    accentSoft: Color(0xFFD3DADB),
    textDark: Color(0xFF283036),
    textMuted: Color(0xFF9AA4A8),
    border: Color(0xFFF0F2F0),
  );
}

// ====================================================================
// 🖋️ 2. EL ARMARIO DE TIPOGRAFÍAS
// ====================================================================
class AppTypography {
  static TextTheme vogueCombo(Color textDark, Color textMuted) {
    return TextTheme(
      displayLarge: GoogleFonts.bodoniModa(
        fontSize: 42,
        fontWeight: FontWeight.bold,
        color: textDark,
      ),
      headlineMedium: GoogleFonts.bodoniModa(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        fontStyle: FontStyle.italic,
        color: textDark,
      ),
      titleMedium: GoogleFonts.montserrat(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textDark,
        letterSpacing: 1.2,
      ),
      bodyMedium: GoogleFonts.montserrat(fontSize: 14, color: textMuted),
      labelSmall: GoogleFonts.montserrat(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: textMuted,
        letterSpacing: 1.5,
      ),
    );
  }
}

// ====================================================================
// ⚙️ 3. EL GENERADOR DE TEMAS
// ====================================================================
class AppTheme {
  static ThemeData buildTheme({
    required AppPalette palette,
    required TextTheme Function(Color, Color) typographyCombo,
  }) {
    final textTheme = typographyCombo(palette.textDark, palette.textMuted);
    return ThemeData(
      scaffoldBackgroundColor: palette.bgPrimary,
      primaryColor: palette.accentMain,
      dividerColor: palette.border,
      textTheme: textTheme,
      cardTheme: CardTheme(
        color: palette.bgSecondary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
    );
  }
}

// ====================================================================
// 🚀 4. EL GESTOR DE CAMBIO (ThemeManager) - ¡Debe estar aquí!
// ====================================================================
class ThemeManager {
  static final List<AppPalette> availablePalettes = [
    AppPalette.sakuraQuartz,
    AppPalette.nakedClay,
    AppPalette.zenMatcha,
    AppPalette.claretVelvet,
    AppPalette.slateMuse,
  ];

  static int _currentIndex = 0;

  static final ValueNotifier<AppPalette> currentPalette = ValueNotifier(
    availablePalettes[_currentIndex],
  );

  static void nextTheme() {
    _currentIndex = (_currentIndex + 1) % availablePalettes.length;
    currentPalette.value = availablePalettes[_currentIndex];
  }
}
