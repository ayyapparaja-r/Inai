import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Inai Matrimony visual design tokens and multi-script typography.
class InaiColors {
  InaiColors._();

  static const Color primary = Color(0xFF8B0E3A); // Auspicious Kumkum Maroon
  static const Color primaryDark = Color(0xFF630828); // Deep Silk Burgundy
  static const Color primaryLight = Color(0xFFF6E6EC);
  static const Color accentGold = Color(0xFFE5A92A); // Bridal Gold / Saffron
  static const Color accentGoldSoft = Color(0xFFFFF5DC);
  static const Color background = Color(0xFFFDF8F6); // Warm Ivory Blush
  static const Color surface = Color(0xFFFFFFFF); // Pure Warm White
  static const Color border = Color(0xFFF0E4E8); // Soft card border
  static const Color trustEmerald = Color(0xFF1E8E5A); // Auspicious Emerald
  static const Color trustEmeraldSoft = Color(0xFFE6F6EE);
  static const Color amberBg = Color(0xFFFFF6DB); // Soft Turmeric Amber bg
  static const Color amberText = Color(0xFF8A6100); // Soft Turmeric Amber text
  static const Color textPrimary = Color(0xFF1F1A1C); // Charcoal Ink
  static const Color textSecondary = Color(0xFF6B5E62); // Warm Slate
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerSoft = Color(0xFFFCECEC);
}

class InaiTheme {
  InaiTheme._();

  static const double minTouchTarget = 48.0;
  static const double desktopMaxWidth = 1280.0;

  static TextTheme _baseTextThemeForLocale(String langCode, TextTheme base) {
    try {
      switch (langCode) {
        case 'ta':
          return GoogleFonts.notoSansTamilTextTheme(base);
        case 'te':
          return GoogleFonts.notoSansTeluguTextTheme(base);
        case 'ml':
          return GoogleFonts.notoSansMalayalamTextTheme(base);
        case 'kn':
          return GoogleFonts.notoSansKannadaTextTheme(base);
        case 'hi':
          return GoogleFonts.notoSansDevanagariTextTheme(base);
        default:
          return GoogleFonts.plusJakartaSansTextTheme(base);
      }
    } catch (_) {
      return base;
    }
  }

  /// Ensures `height: 1.45` safeguard on all text styles so Indic conjuncts
  /// and stacked vowel marks never clip, and keeps body text >= 15sp.
  static TextTheme textThemeForLocale(String langCode) {
    final base = ThemeData.light().textTheme;
    final themed = _baseTextThemeForLocale(langCode, base);

    TextStyle? tune(TextStyle? s, {double? minSize, FontWeight? weight, Color? color}) {
      if (s == null) return null;
      final size = minSize != null && (s.fontSize == null || s.fontSize! < minSize)
          ? minSize
          : s.fontSize;
      return s.copyWith(
        fontSize: size,
        height: 1.45,
        fontWeight: weight ?? s.fontWeight,
        color: color ?? InaiColors.textPrimary,
      );
    }

    return themed.copyWith(
      displayLarge: tune(themed.displayLarge, weight: FontWeight.w700),
      displayMedium: tune(themed.displayMedium, weight: FontWeight.w700),
      displaySmall: tune(themed.displaySmall, weight: FontWeight.w700),
      headlineLarge: tune(themed.headlineLarge, weight: FontWeight.w700),
      headlineMedium: tune(themed.headlineMedium, weight: FontWeight.w700),
      headlineSmall: tune(themed.headlineSmall, minSize: 20, weight: FontWeight.w700),
      titleLarge: tune(themed.titleLarge, minSize: 18, weight: FontWeight.w700),
      titleMedium: tune(themed.titleMedium, minSize: 16, weight: FontWeight.w600),
      titleSmall: tune(themed.titleSmall, minSize: 15, weight: FontWeight.w600),
      bodyLarge: tune(themed.bodyLarge, minSize: 15.5, color: InaiColors.textPrimary),
      bodyMedium: tune(themed.bodyMedium, minSize: 15.0, color: InaiColors.textPrimary),
      bodySmall: tune(themed.bodySmall, minSize: 13.0, color: InaiColors.textSecondary),
      labelLarge: tune(themed.labelLarge, minSize: 15.0, weight: FontWeight.w600),
      labelMedium: tune(themed.labelMedium, minSize: 13.0, weight: FontWeight.w600),
      labelSmall: tune(themed.labelSmall, minSize: 12.0, weight: FontWeight.w600),
    );
  }

  static ThemeData buildTheme(String langCode) {
    final textTheme = textThemeForLocale(langCode);
    final colorScheme = const ColorScheme.light(
      primary: InaiColors.primary,
      onPrimary: Colors.white,
      primaryContainer: InaiColors.primaryLight,
      onPrimaryContainer: InaiColors.primaryDark,
      secondary: InaiColors.accentGold,
      onSecondary: InaiColors.textPrimary,
      secondaryContainer: InaiColors.accentGoldSoft,
      onSecondaryContainer: InaiColors.amberText,
      surface: InaiColors.surface,
      onSurface: InaiColors.textPrimary,
      error: InaiColors.danger,
      onError: Colors.white,
      outline: InaiColors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: InaiColors.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: InaiColors.surface,
        foregroundColor: InaiColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: InaiColors.textPrimary),
        shape: const Border(bottom: BorderSide(color: InaiColors.border, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: InaiColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: InaiColors.border, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: InaiColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: InaiColors.primary,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: const BorderSide(color: InaiColors.primary, width: 1.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: InaiColors.primary,
          minimumSize: const Size(minTouchTarget, minTouchTarget),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: InaiColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: InaiColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: InaiColors.border, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: InaiColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: InaiColors.danger, width: 1.4),
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: InaiColors.textSecondary),
        hintStyle: textTheme.bodyMedium?.copyWith(color: InaiColors.textSecondary.withValues(alpha: 0.7)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: InaiColors.surface,
        selectedColor: InaiColors.primaryLight,
        labelStyle: textTheme.labelMedium,
        side: const BorderSide(color: InaiColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: InaiColors.surface,
        indicatorColor: InaiColors.primaryLight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: InaiColors.primary, size: 24);
          }
          return const IconThemeData(color: InaiColors.textSecondary, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? InaiColors.primary
              : InaiColors.textSecondary;
          return textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(color: InaiColors.border, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: InaiColors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
