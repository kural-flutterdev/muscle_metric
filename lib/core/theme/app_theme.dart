import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Kinetic Volt / Kinetic Noir Palette (Google Stitch Design System)
  static const Color background = Color(0xFF0E0E0E);
  static const Color surface = Color(0xFF0E0E0E);
  static const Color surfaceContainerLow = Color(0xFF131313);
  static const Color surfaceContainer = Color(0xFF1A1A1A);
  static const Color surfaceContainerHigh = Color(0xFF20201F);
  static const Color surfaceContainerHighest = Color(0xFF262626);
  static const Color surfaceVariant = Color(0xFF262626);
  static const Color surfaceBright = Color(0xFF2C2C2C);
  static const Color surfaceDim = Color(0xFF0E0E0E);

  // Vibrant Accents
  static const Color primaryVolt = Color(0xFFCAFD00); // Kinetic Volt Lime (#CCFF00 / #CAFD00)
  static const Color primaryVoltTint = Color(0xFFF3FFCA);
  static const Color primaryVoltDim = Color(0xFFBEEE00);
  static const Color onPrimary = Color(0xFF3A4A00);
  static const Color onPrimaryDark = Color(0xFF516700);

  static const Color electricCyan = Color(0xFF00E3FD); // Secondary
  static const Color secondaryContainer = Color(0xFF006875);
  static const Color onSecondary = Color(0xFF004D57);

  static const Color electricViolet = Color(0xFFAC89FF); // Tertiary
  static const Color tertiaryContainer = Color(0xFF7000FF);
  static const Color onTertiary = Color(0xFF290067);

  static const Color accentCrimson = Color(0xFFFF7351); // Error
  static const Color errorContainer = Color(0xFFB92902);
  static const Color accentAmber = Color(0xFFFFB800);

  static const Color outline = Color(0xFF767575);
  static const Color outlineVariant = Color(0xFF484847);

  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFADAAAA);
  static const Color textMutedDark = Color(0xFF767575);

  // Backward-compatibility aliases
  static const Color darkBackground = background;
  static const Color darkSurface = surfaceContainerLow;
  static const Color darkCard = surfaceContainerHighest;
  static const Color darkBorder = outlineVariant;
  static const Color darkBorderSubtle = Color(0x1AFFFFFF);
  static const Color primaryNeon = primaryVolt;
  static const Color secondaryNeon = electricCyan;
  static const Color primaryGreen = primaryVolt;
  static const Color secondaryGreen = electricCyan;
  static const Color electricIndigo = electricViolet;

  // Light Theme Palette
  static const Color lightBackground = Color(0xFFF5F9F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFEEF5F0);
  static const Color lightBorder = Color(0xFFD6E4D9);
  static const Color primaryLight = Color(0xFF516700);
  static const Color secondaryLight = Color(0xFF006875);
  static const Color textPrimaryLight = Color(0xFF0E0E0E);
  static const Color textSecondaryLight = Color(0xFF484847);

  // Kinetic Volt Linear Gradient for Primary CTAs
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryVoltTint, primaryVolt],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> get voltGlow => [
    BoxShadow(
      color: primaryVolt.withValues(alpha: 0.35),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get cyanGlow => [
    BoxShadow(
      color: electricCyan.withValues(alpha: 0.35),
      blurRadius: 14,
      offset: const Offset(0, 3),
    ),
  ];

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    primaryColor: primaryVolt,
    colorScheme: const ColorScheme.dark(
      primary: primaryVolt,
      primaryContainer: primaryVolt,
      secondary: electricCyan,
      secondaryContainer: secondaryContainer,
      tertiary: electricViolet,
      tertiaryContainer: tertiaryContainer,
      error: accentCrimson,
      surface: surface,
      onPrimary: onPrimary,
      onSecondary: onSecondary,
      onSurface: textPrimaryDark,
      onSurfaceVariant: textSecondaryDark,
      outline: outline,
      outlineVariant: outlineVariant,
    ),
    textTheme: GoogleFonts.manropeTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 28,
        fontWeight: FontWeight.bold,
      ),
      headlineLarge: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        color: textPrimaryDark,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: GoogleFonts.manrope(
        color: textPrimaryDark,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.manrope(
        color: textPrimaryDark,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: GoogleFonts.manrope(
        color: textSecondaryDark,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: GoogleFonts.manrope(
        color: textPrimaryDark,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      labelMedium: GoogleFonts.manrope(
        color: textSecondaryDark,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textPrimaryDark),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceContainerLow,
      selectedItemColor: primaryVolt,
      unselectedItemColor: textSecondaryDark,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(
      color: outlineVariant,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: surfaceContainerHighest,
      contentTextStyle: const TextStyle(color: textPrimaryDark, fontWeight: FontWeight.w500),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceContainerHighest,
      hintStyle: const TextStyle(color: textSecondaryDark, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryVolt, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceContainerHighest,
      disabledColor: surfaceContainerLow,
      selectedColor: primaryVolt.withValues(alpha: 0.2),
      secondarySelectedColor: primaryVolt,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      labelStyle: const TextStyle(color: textPrimaryDark, fontSize: 13, fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: onPrimary, fontSize: 13, fontWeight: FontWeight.bold),
      brightness: Brightness.dark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
      checkmarkColor: primaryVolt,
    ),
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBackground,
    primaryColor: primaryLight,
    colorScheme: const ColorScheme.light(
      primary: primaryLight,
      secondary: secondaryLight,
      tertiary: accentAmber,
      error: accentCrimson,
      surface: lightSurface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textPrimaryLight,
    ),
    textTheme: GoogleFonts.manropeTextTheme(ThemeData.light().textTheme).copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        color: textPrimaryLight,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: GoogleFonts.spaceGrotesk(
        color: textPrimaryLight,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        color: textPrimaryLight,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.manrope(
        color: textPrimaryLight,
        fontSize: 15,
      ),
      bodyMedium: GoogleFonts.manrope(
        color: textSecondaryLight,
        fontSize: 13,
      ),
    ),
    cardTheme: CardThemeData(
      color: lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: lightBorder, width: 1),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: lightBackground,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textPrimaryLight),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: lightSurface,
      selectedItemColor: primaryLight,
      unselectedItemColor: textSecondaryLight,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(
      color: lightBorder,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF1B2E20),
      contentTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: lightCard,
      hintStyle: const TextStyle(color: textSecondaryLight, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: lightBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryLight, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: lightCard,
      disabledColor: lightSurface,
      selectedColor: primaryLight.withValues(alpha: 0.15),
      secondarySelectedColor: primaryLight,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      labelStyle: const TextStyle(color: textPrimaryLight, fontSize: 13, fontWeight: FontWeight.w600),
      secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
      brightness: Brightness.light,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: lightBorder.withValues(alpha: 0.8), width: 1),
      ),
      checkmarkColor: primaryLight,
    ),
  );
}
