import 'package:flutter/material.dart';

/// Identidade visual herdada do Bloco 1: azul-marinho e dourado.
/// Dourado é reservado para prioridade alta e destaques; o resto da
/// interface usa tons neutros (Few, 2006; Bloco 2, seção 3.5).
const azulMarinho = Color(0xFF15264B);
const dourado = Color(0xFFC9A227);
const douradoClaro = Color(0xFFF6EDCF);
const fundo = Color(0xFFF4F6FA);
const cinzaTexto = Color(0xFF5B6475);

ThemeData temaRitmo() {
  final esquema = ColorScheme.fromSeed(
    seedColor: azulMarinho,
    primary: azulMarinho,
    secondary: dourado,
    surface: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: fundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: azulMarinho,
      foregroundColor: Colors.white,
      centerTitle: false,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: dourado,
      foregroundColor: azulMarinho,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: dourado.withValues(alpha: 0.35),
    ),
    navigationRailTheme: NavigationRailThemeData(
      indicatorColor: dourado.withValues(alpha: 0.35),
    ),
  );
}
