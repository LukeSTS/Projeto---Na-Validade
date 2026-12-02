import 'package:flutter/material.dart';

/// Cores do app (as mesmas do protótipo em HTML).
class Cores {
  static const fundo = Color(0xFFF5F6F4);
  static const superficie = Color(0xFFFFFFFF);
  static const texto = Color(0xFF1A1D1B);
  static const textoSuave = Color(0xFF5B625E);
  static const borda = Color(0xFFDCE1DE);
  static const primaria = Color(0xFF0F6E5F);
  static const primariaEscura = Color(0xFF0B5348);
  static const primariaClara = Color(0xFFE3F1EE);
  static const alerta = Color(0xFF9A4508);
  static const alertaClara = Color(0xFFFDF0E1);
  static const perigo = Color(0xFFB42318);
  static const perigoClara = Color(0xFFFDE8E6);
  static const sucesso = Color(0xFF166534);
}

ThemeData temaApp() {
  final bordaPadrao = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: Cores.borda),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Cores.primaria,
      primary: Cores.primaria,
      surface: Cores.superficie,
    ),
    scaffoldBackgroundColor: Cores.fundo,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Cores.superficie,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      hintStyle: const TextStyle(color: Cores.textoSuave),
      border: bordaPadrao,
      enabledBorder: bordaPadrao,
      focusedBorder: bordaPadrao.copyWith(
        borderSide: const BorderSide(color: Cores.primaria, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Cores.primaria,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
