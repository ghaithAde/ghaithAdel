import 'package:flutter/material.dart';

class AppTheme {
  static const Color skyBlue = Color(0xFF1E88E5);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color darkBackground = Color(0xFF05070A);
  static const Color darkSurface = Color(0xFF111418);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: skyBlue,
      brightness: Brightness.light,
      primary: skyBlue,
      surface: Colors.white,
    );

    return _baseTheme(colorScheme).copyWith(
      scaffoldBackgroundColor: lightBackground,
      cardTheme: _cardTheme(Colors.white, Colors.black.withOpacity(0.04)),
      dividerColor: const Color(0xFFE2E8F0),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: skyBlue,
          brightness: Brightness.dark,
          primary: skyBlue,
          surface: darkSurface,
        ).copyWith(
          onSurface: const Color(0xFFEAF2F8),
          surfaceContainerHighest: const Color(0xFF1A1F25),
          outline: const Color(0xFF2C3540),
          outlineVariant: const Color(0xFF202832),
        );

    return _baseTheme(colorScheme).copyWith(
      scaffoldBackgroundColor: darkBackground,
      cardTheme: _cardTheme(darkSurface, Colors.black.withOpacity(0.28)),
      dividerColor: const Color(0xFF26313C),
    );
  }

  static ThemeData _baseTheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFFEAF2F8)
        : const Color(0xFF101828);
    final mutedTextColor = isDark
        ? const Color(0xFF9CA3AF)
        : const Color(0xFF64748B);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Tahoma',
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      primaryColor: skyBlue,
      iconTheme: IconThemeData(color: mutedTextColor),
      primaryIconTheme: const IconThemeData(color: skyBlue),
      textTheme: Typography.material2021().black.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: skyBlue,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Tahoma',
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: skyBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: isDark
              ? const Color(0xFF2D3748)
              : const Color(0xFFE5E7EB),
          disabledForegroundColor: isDark
              ? const Color(0xFF9CA3AF)
              : const Color(0xFF94A3B8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: skyBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: skyBlue),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF151A20) : Colors.white,
        labelStyle: TextStyle(color: mutedTextColor),
        hintStyle: TextStyle(color: mutedTextColor),
        prefixIconColor: skyBlue,
        suffixIconColor: skyBlue,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: skyBlue, width: 1.4),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: skyBlue,
        unselectedItemColor: mutedTextColor,
        type: BottomNavigationBarType.fixed,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? const Color(0xFF1F2937)
            : const Color(0xFF111827),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontFamily: 'Tahoma',
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? skyBlue : mutedTextColor,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? skyBlue.withOpacity(0.35)
              : colorScheme.outlineVariant,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : textColor,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? skyBlue
                : colorScheme.surface,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
    );
  }

  static CardTheme _cardTheme(Color color, Color shadowColor) {
    return CardTheme(
      color: color,
      surfaceTintColor: Colors.transparent,
      shadowColor: shadowColor,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
