import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color verdeBosque = Color(0xFF2D6A2F);
  static const Color azulMarino  = Color(0xFF1B2F6E);
  static const Color dorado      = Color(0xFFC9A84C);
  static const Color fondoClaro  = Color(0xFFF5F7FA);
  static const Color oscuro      = Color(0xFF0D1B2A);
  static const Color verdeLigero = Color(0xFFE8F5E9);
  static const Color grisTexto   = Color(0xFF757575);
  static const Color grisClaro   = Color(0xFFEEEEEE);
  static const Color rojo        = Color(0xFFD32F2F);

  static ThemeData get theme => ThemeData(
    primaryColor: verdeBosque,
    scaffoldBackgroundColor: fondoClaro,
    colorScheme: const ColorScheme.light(
      primary: verdeBosque,
      secondary: dorado,
      surface: fondoClaro,
      error: rojo,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: const IconThemeData(color: oscuro),
      titleTextStyle: GoogleFonts.poppins(
        color: oscuro, fontSize: 18, fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: verdeBosque,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: grisClaro),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: grisClaro),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: verdeBosque, width: 2),
      ),
    ),
  );
}
