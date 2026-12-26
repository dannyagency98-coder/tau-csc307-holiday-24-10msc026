import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const plum = Color(0xFF6B1840);
  static const plumDeep = Color(0xFF4C0E2C);
  static const rose = Color(0xFFF0C9DA);
  static const mauve = Color(0xFFB9708F);
  static const peach = Color(0xFFFFB88A);
}

abstract final class AppTheme {
  static ThemeData get light => _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF7A1F4B)).copyWith(
      primary: const Color(0xFF7A1F4B),
      onPrimary: Colors.white,
      surface: const Color(0xFFFBF7F8),
      surfaceContainer: Colors.white,
      onSurface: const Color(0xFF2A1420),
      onSurfaceVariant: const Color(0xFF735C67),
      outlineVariant: const Color(0xFFEBDDE3),
    ),
  );

  static ThemeData get dark => _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF7A1F4B),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFF5A8C8),
      onPrimary: const Color(0xFF4A0A2A),
      surface: const Color(0xFF160E12),
      surfaceContainer: const Color(0xFF22171C),
      onSurface: const Color(0xFFF6EAEF),
      onSurfaceVariant: const Color(0xFFBFA8B2),
      outlineVariant: const Color(0xFF3B2A32),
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
        titleSpacing: 20,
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
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surfaceContainer,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Bricolage Grotesque',
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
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
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primary,
        selectedIconTheme: IconThemeData(color: scheme.onPrimary),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: scheme.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: const TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        backgroundColor: scheme.onSurface,
        actionTextColor: scheme.inversePrimary,
        contentTextStyle: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 16,
          color: scheme.surface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        constraints: const BoxConstraints(maxWidth: 520),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainer,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surface,
        headerBackgroundColor: scheme.primary,
        headerForegroundColor: scheme.onPrimary,
        headerHeadlineStyle: const TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 30,
          fontWeight: FontWeight.w800,
        ),
        dividerColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

extension MoneyColors on ColorScheme {
  Color get income => brightness == Brightness.light
      ? const Color(0xFF1B7A4B)
      : const Color(0xFF7FD6A8);

  Color get expense => brightness == Brightness.light
      ? const Color(0xFFB3261E)
      : const Color(0xFFFFB4AB);
}
