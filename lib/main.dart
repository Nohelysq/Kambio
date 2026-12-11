import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CalculadoraCambioApp());
}

class CalculadoraCambioApp extends StatefulWidget {
  const CalculadoraCambioApp({super.key});

  @override
  State<CalculadoraCambioApp> createState() => _CalculadoraCambioAppState();
}

class _CalculadoraCambioAppState extends State<CalculadoraCambioApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _alternarTema() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora al Cambio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.temaClaro,
      darkTheme: AppTheme.temaOscuro,
      themeMode: _themeMode,
      home: HomeScreen(
        esModoOscuro: _themeMode == ThemeMode.dark,
        onToggleTema: _alternarTema,
      ),
    );
  }
}