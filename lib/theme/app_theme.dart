import 'package:flutter/material.dart';

class AppColores {
  // Morado principal que identifica la aplicación
  static const Color acentoClaro = Color(0xFF7C3AED);
  static const Color acentoOscuro = Color(0xFFA78BFA);
}

class AppTheme {
  static ThemeData get temaClaro {
    const color = AppColores.acentoClaro;
    const scheme = ColorScheme.light(
      primary: color,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEDE9FE),
      onPrimaryContainer: Color(0xFF2E1065),
      secondary: color,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF3EFFB),
      onSecondaryContainer: Color(0xFF4C1D95),
      surface: Color(0xFFF8F7FC),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF1EFF7),
      surfaceContainer: Color(0xFFEAE7F3),
      surfaceContainerHigh: Color(0xFFE2DFEE),
      onSurface: Color(0xFF18181B),
      onSurfaceVariant: Color(0xFF646473),
      outlineVariant: Color(0xFFE4E1EE),
      error: Color(0xFFB91C1C),
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2E1065),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  static ThemeData get temaOscuro {
    const color = AppColores.acentoOscuro;
    const scheme = ColorScheme.dark(
      primary: color,
      onPrimary: Color(0xFF1E0B4B),
      primaryContainer: Color(0xFF3B1F70),
      onPrimaryContainer: Color(0xFFF3EFFE),
      secondary: color,
      onSecondary: Color(0xFF1E0B4B),
      secondaryContainer: Color(0xFF2C1B4E),
      onSecondaryContainer: Color(0xFFE9E2FD),
      surface: Color(0xFF0F0E13),
      surfaceContainerLowest: Color(0xFF181620),
      surfaceContainerLow: Color(0xFF14121B),
      surfaceContainer: Color(0xFF211F2C),
      surfaceContainerHigh: Color(0xFF2B2838),
      onSurface: Color(0xFFF4F4F7),
      onSurfaceVariant: Color(0xFFA09DB0),
      outlineVariant: Color(0xFF2D2A3A),
      error: Color(0xFFF87171),
      errorContainer: Color(0xFF450A0A),
      onErrorContainer: Color(0xFFFECACA),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF3B1F70),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF3EFFE),
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
