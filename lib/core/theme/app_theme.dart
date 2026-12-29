import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class AppTheme {
  static const corMarca = Color(0xFF0F5C5C);
  static const corDestaque = Color(0xFFF5B14C);
  static const corSobreDestaque = Color(0xFF2B1D05);

  static const barraSobreMarca = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  static ThemeData get claro => _criar(Brightness.light);

  static ThemeData get escuro => _criar(Brightness.dark);

  static ThemeData _criar(Brightness brilho) {
    final base = ColorScheme.fromSeed(seedColor: corMarca, brightness: brilho);
    final cores = brilho == Brightness.light
        ? base.copyWith(
            primary: corMarca,
            surface: const Color(0xFFF4F7F6),
            surfaceContainerLowest: Colors.white,
          )
        : base;
    final preenchimento = brilho == Brightness.light
        ? Colors.white
        : cores.surfaceContainerHigh;

    OutlineInputBorder borda(Color cor, [double largura = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: cor, width: largura),
        );

    return ThemeData(
      colorScheme: cores,
      scaffoldBackgroundColor: cores.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: corMarca,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: barraSobreMarca,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: preenchimento,
        errorMaxLines: 2,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        enabledBorder: borda(cores.outlineVariant),
        focusedBorder: borda(cores.primary, 2),
        errorBorder: borda(cores.error),
        focusedErrorBorder: borda(cores.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: corDestaque,
        foregroundColor: corSobreDestaque,
        elevation: 2,
        extendedTextStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
