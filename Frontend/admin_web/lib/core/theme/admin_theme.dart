import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared Inai Matrimony visual tokens adapted for high-density Desktop Admin UI.
class AdminColors {
  AdminColors._();

  static const Color kumkumMaroon = Color(0xFF8B0E3A);
  static const Color deepSilkBurgundy = Color(0xFF630828);
  static const Color bridalGold = Color(0xFFE5A92A);
  static const Color bridalGoldSoft = Color(0xFFFFF6DB);
  static const Color warmIvoryBlush = Color(0xFFFDF8F6);
  static const Color pureWarmWhite = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFF0E4E8);
  static const Color auspiciousEmerald = Color(0xFF1E8E5A);
  static const Color emeraldSoft = Color(0xFFE7F6EE);
  static const Color softTurmericBg = Color(0xFFFFF6DB);
  static const Color softTurmericText = Color(0xFF8A6100);
  static const Color charcoalInk = Color(0xFF1F1A1C);
  static const Color warmSlate = Color(0xFF6B5E62);
  static const Color dangerRed = Color(0xFFC62828);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color infoBlue = Color(0xFF1D4ED8);
  static const Color infoSoft = Color(0xFFEFF6FF);
}

class AdminTheme {
  AdminTheme._();

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminColors.kumkumMaroon,
        primary: AdminColors.kumkumMaroon,
        onPrimary: AdminColors.pureWarmWhite,
        secondary: AdminColors.bridalGold,
        onSecondary: AdminColors.charcoalInk,
        surface: AdminColors.pureWarmWhite,
        onSurface: AdminColors.charcoalInk,
        error: AdminColors.dangerRed,
      ),
      scaffoldBackgroundColor: AdminColors.warmIvoryBlush,
      dividerColor: AdminColors.border,
      cardTheme: CardThemeData(
        color: AdminColors.pureWarmWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AdminColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AdminColors.pureWarmWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AdminColors.kumkumMaroon,
            width: 1.5,
          ),
        ),
        labelStyle: const TextStyle(color: AdminColors.warmSlate, fontSize: 13),
        hintStyle: const TextStyle(color: AdminColors.warmSlate, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AdminColors.kumkumMaroon,
          foregroundColor: AdminColors.pureWarmWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AdminColors.kumkumMaroon,
          side: const BorderSide(color: AdminColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(AdminColors.warmIvoryBlush),
        dataRowColor: WidgetStatePropertyAll(AdminColors.pureWarmWhite),
        dividerThickness: 1,
        headingTextStyle: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          color: AdminColors.warmSlate,
          letterSpacing: 0.3,
        ),
        dataTextStyle: TextStyle(
          fontSize: 13.5,
          color: AdminColors.charcoalInk,
        ),
      ),
    );

    final bodyFontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    final textTheme = base.textTheme.apply(
      fontFamily: bodyFontFamily,
      bodyColor: AdminColors.charcoalInk,
      displayColor: AdminColors.charcoalInk,
    );

    return base.copyWith(
      textTheme: textTheme,
    );
  }

  static TextStyle displayTitle({
    double fontSize = 22,
    Color color = AdminColors.charcoalInk,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color,
      letterSpacing: -0.2,
    );
  }
}
