import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class CadenceColors {
  static const Color primary = Color(0xFF059669);
  static const Color accent = Color(0xFF10B981);
  static const Color softEmerald = Color(0xFFECFDF5);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primaryText = Color(0xFF0F172A);
  static const Color secondaryText = Color(0xFF475569);
  static const Color border = Color(0xFFE2E8F0);

  const CadenceColors._();
}

ThemeData cadenceLightTheme() {
  final baseTextTheme = ThemeData.light().textTheme;
  final textTheme = baseTextTheme.copyWith(
    displayLarge: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.displayLarge),
    displayMedium: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.displayMedium),
    displaySmall: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.displaySmall),
    headlineLarge: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.headlineLarge),
    headlineMedium: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.headlineMedium),
    headlineSmall: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.headlineSmall),
    titleLarge: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.titleLarge),
    titleMedium: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.titleMedium),
    titleSmall: GoogleFonts.plusJakartaSans(textStyle: baseTextTheme.titleSmall),
    bodyLarge: GoogleFonts.inter(textStyle: baseTextTheme.bodyLarge),
    bodyMedium: GoogleFonts.inter(textStyle: baseTextTheme.bodyMedium),
    bodySmall: GoogleFonts.inter(textStyle: baseTextTheme.bodySmall),
    labelLarge: GoogleFonts.inter(textStyle: baseTextTheme.labelLarge),
    labelMedium: GoogleFonts.inter(textStyle: baseTextTheme.labelMedium),
    labelSmall: GoogleFonts.inter(textStyle: baseTextTheme.labelSmall),
  );
  final colorScheme = ColorScheme.fromSeed(
    seedColor: CadenceColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: CadenceColors.primary,
    secondary: CadenceColors.accent,
    surface: CadenceColors.surface,
    onSurface: CadenceColors.primaryText,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: CadenceColors.background,
    cardTheme: CardThemeData(
      color: CadenceColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: CadenceColors.border),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: CadenceColors.background,
      foregroundColor: CadenceColors.primaryText,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: CadenceColors.primary,
        foregroundColor: CadenceColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textTheme: textTheme.apply(
      bodyColor: CadenceColors.primaryText,
      displayColor: CadenceColors.primaryText,
    ),
  );
}