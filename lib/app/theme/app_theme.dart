import 'package:flutter/material.dart';

/// Palet warna Vistara — Travel Sky Blue & Crisp Cloud Neutrals.
abstract final class AppColors {
  // Brand Accent (Travel Sky Blue + Sunlit Amber — seragam dengan logo Vistara)
  static const primary = Color(0xFF0284C7); // Travel Sky Blue
  static const primaryDark = Color(0xFF0369A1); // Deep Ocean Blue
  static const primaryGradientEnd = Color(0xFF1D63ED); // Royal Travel Blue
  static const primarySoft = Color(0xFFE0F2FE); // Soft Sky Tint

  static const secondary = Color(0xFFF59E0B); // Sunlit Amber (pin & route accent)
  static const secondaryLight = Color(0xFFFCD34D); // Bright Sun Gold (on dark)
  static const secondarySoft = Color(0xFFFEF3C7); // Warm Sun Tint

  // Crisp Cool Neutrals (Slate-inspired — bersih & modern untuk travel)
  static const background = Color(0xFFF8FAFC); // Crisp Cloud Canvas
  static const surface = Color(0xFFFFFFFF); // Pure White
  static const surfaceSubtle = Color(0xFFF1F5F9); // Slate 100
  static const border = Color(0xFFE2E8F0); // Slate 200

  static const textPrimary = Color(0xFF0F172A); // Deep Slate Ink
  static const textSecondary = Color(0xFF475569); // Slate 600
  static const textMuted = Color(0xFF94A3B8); // Slate 400
  static const darkCanvas = Color(0xFF0B1324); // Deep Midnight Ocean

  // Semantic Status (terpisah jelas dari warna brand Sky Blue)
  static const success = Color(0xFF10B981);
  static const successSoft = Color(0xFFDCFCE7);
  static const successText = Color(0xFF065F46);

  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFEF3C7);
  static const warningText = Color(0xFF92400E);

  static const error = Color(0xFFDC2626);
  static const errorSoft = Color(0xFFFEE2E2);
  static const errorText = Color(0xFF991B1B);

  static const info = Color(0xFF4F46E5); // Indigo untuk status Selesai
  static const infoSoft = Color(0xFFEEF2FF);
  static const infoText = Color(0xFF3730A3);
}

/// Token skala jarak konsisten (kelipatan 4 px) untuk seluruh halaman Vistara.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double maxContentWidth = 1200;

  static double pageX(bool isDesktop) => isDesktop ? 40 : 20;
  static double sectionY(bool isDesktop) => isDesktop ? 96 : 64;
}

/// Token sudut membulat konsisten (4 tier: sm 12, md 16, lg 22, pill 999).
abstract final class AppRadius {
  static const double sm = 12; // input, inner controls, stepper box
  static const double md = 16; // editorial photos, inner glass dock
  static const double lg = 22; // poster cards, Vistara Pass, main cards
  static const double pill = 999; // buttons, search bar, chips, badges

  // Alias semantik agar konsisten di seluruh fitur
  static const double input = sm;
  static const double photo = md;
  static const double card = lg;
  static const double container = lg;
}

/// Token tipografi editorial Vistara (Instrument Serif display + Plus Jakarta Sans UI).
abstract final class AppTypography {
  static const String fontFamily = 'Plus Jakarta Sans';
  static const String serifFamily = 'Instrument Serif';
  static const List<String> fontFallback = ['Inter', 'Roboto', 'sans-serif'];
  static const List<String> serifFallback = [
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  static TextStyle editorialSerif({
    required double size,
    Color color = AppColors.textPrimary,
    bool italic = false,
    FontWeight weight = FontWeight.w400,
    double height = 1.08,
    double letterSpacing = -0.5,
  }) => TextStyle(
    fontFamily: serifFamily,
    fontFamilyFallback: serifFallback,
    fontSize: size,
    fontWeight: weight,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    letterSpacing: letterSpacing,
    height: height,
    color: color,
  );

  static TextStyle displayHero({required bool isDesktop}) => editorialSerif(
    size: isDesktop ? 72 : 44,
    color: Colors.white,
    weight: FontWeight.w700,
    height: 1.04,
    letterSpacing: isDesktop ? -1.4 : -0.8,
  );

  static TextStyle heroAccent({required bool isDesktop}) => editorialSerif(
    size: isDesktop ? 72 : 44,
    color: AppColors.secondaryLight,
    italic: true,
    weight: FontWeight.w700,
    height: 1.04,
    letterSpacing: isDesktop ? -1.4 : -0.8,
  );

  static TextStyle displaySection({
    required bool isDesktop,
    Color color = AppColors.textPrimary,
  }) => editorialSerif(
    size: isDesktop ? 44 : 30,
    color: color,
    height: 1.08,
    letterSpacing: isDesktop ? -0.8 : -0.5,
  );

  static TextStyle sectionAccent({
    required bool isDesktop,
    Color color = AppColors.primary,
  }) => editorialSerif(
    size: isDesktop ? 44 : 30,
    color: color,
    italic: true,
    height: 1.08,
    letterSpacing: isDesktop ? -0.8 : -0.5,
  );

  static TextStyle cardTitle({Color color = Colors.white}) => editorialSerif(
    size: 24,
    color: color,
    height: 1.12,
    letterSpacing: -0.4,
  );

  static const TextStyle eyebrow = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.primary,
  );

  static TextStyle microLabel({Color color = AppColors.textSecondary}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: color,
      );

  static TextStyle priceLarge({Color color = AppColors.primary}) => TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: color,
  );

  static TextStyle priceMedium({Color color = AppColors.textPrimary}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color,
      );
}

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primaryDark,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.secondarySoft,
      onSecondaryContainer: AppColors.textPrimary,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorSoft,
      onErrorContainer: AppColors.errorText,
    );

    const textTheme = TextTheme(
      displayLarge: TextStyle(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        letterSpacing: -2.0,
        height: 1.06,
        color: AppColors.textPrimary,
      ),
      displayMedium: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.1,
        height: 1.12,
        color: AppColors.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.15,
        color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
        color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.55,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.45,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      labelSmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,
      fontFamilyFallback: AppTypography.fontFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceSubtle,
        selectedColor: AppColors.textPrimary,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
