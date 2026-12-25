import 'package:material_ui/material_ui.dart';

import '../models/card_design.dart';

abstract final class AppColors {
  static const paper = Color(0xFFF6F1E3);
  static const ink = Color(0xFF1B1E1C);
  static const inkSoft = Color(0xFF6B6650);
}

abstract final class AppTheme {
  static ThemeData light(CardDesign design) => _build(
    design,
    ColorScheme.fromSeed(seedColor: design.colors.base).copyWith(
      primary: design.colors.base,
      surface: const Color(0xFFFAF9F6),
      surfaceContainer: Colors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: const Color(0xFF5D625E),
      outlineVariant: const Color(0xFFE2E1DB),
    ),
  );

  static ThemeData dark(CardDesign design) => _build(
    design,
    ColorScheme.fromSeed(
      seedColor: design.colors.base,
      brightness: Brightness.dark,
    ).copyWith(
      primary: design.colors.soft,
      onPrimary: design.colors.deep,
      surface: const Color(0xFF111312),
      surfaceContainer: const Color(0xFF1B1E1C),
      onSurface: const Color(0xFFEDEEEB),
      onSurfaceVariant: const Color(0xFFADB2AE),
      outlineVariant: const Color(0xFF303532),
    ),
  );

  static ThemeData _build(CardDesign design, ColorScheme scheme) {
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    return ThemeData(
      colorScheme: scheme,
      extensions: [design.colors],
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Bricolage Grotesque',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleSpacing: 20,
        titleTextStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        titleTextStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
