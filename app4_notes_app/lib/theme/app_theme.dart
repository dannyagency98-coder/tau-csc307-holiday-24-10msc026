import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const marigold = Color(0xFFF2B53A);
  static const marigoldDeep = Color(0xFFD99A1C);
  static const ink = Color(0xFF2A1C08);
  static const inkSoft = Color(0xFF5E4720);
}

abstract final class AppTheme {
  static ThemeData get light => _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF8A4B08)).copyWith(
      primary: const Color(0xFF8A4B08),
      onPrimary: Colors.white,
      surface: const Color(0xFFFBF8F1),
      surfaceContainer: Colors.white,
      onSurface: const Color(0xFF2A1C08),
      onSurfaceVariant: const Color(0xFF6F604A),
      outlineVariant: const Color(0xFFE8DFCD),
    ),
  );

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF8A4B08),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFF2B53A),
      onPrimary: const Color(0xFF2A1C08),
      surface: const Color(0xFF14110B),
      surfaceContainer: const Color(0xFF201B12),
      onSurface: const Color(0xFFF4EDE0),
      onSurfaceVariant: const Color(0xFFB9AC95),
      outlineVariant: const Color(0xFF383022),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Bricolage Grotesque',
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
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
        errorMaxLines: 2,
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
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary,
        side: BorderSide(color: scheme.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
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
