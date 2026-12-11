import 'package:flutter/material.dart';

class AppColores {
  static const Color primario = Color(0xFF6D28D9);      // Violeta Intenso
  static const Color acentoClaro = Color(0xFF0D9488);   // Verde Azulado (Teal)
  static const Color acentoOscuro = Color(0xFF2DD4BF);  // Menta brillante

  static const Color fondoClaro = Color(0xFFF9F8FC);
  static const Color fondoOscuro = Color(0xFF0F0B1A);
}

class AppTheme {
  static ThemeData get temaClaro {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColores.primario,
        secondary: AppColores.acentoClaro,
        secondaryContainer: const Color(0xFFCCFBF1),    // Verde menta suave
        onSecondaryContainer: const Color(0xFF115E59),  // Texto verde oscuro
        brightness: Brightness.light,
        surface: AppColores.fondoClaro,
      ),
    );
  }

  static ThemeData get temaOscuro {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColores.primario,
        secondary: AppColores.acentoOscuro,
        secondaryContainer: const Color(0xFF134E4A),    // Verde oscuro profundo
        onSecondaryContainer: const Color(0xFF99F6E4),  // Texto menta claro
        brightness: Brightness.dark,
        surface: AppColores.fondoOscuro,
      ),
    );
  }
}