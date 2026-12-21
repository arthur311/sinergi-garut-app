import 'package:flutter/material.dart';

const hijau = Color(0xFF005A2D);
const hijauLembut = Color(0xFFE6F2E9);
const latar = Color(0xFFF4F8F5);
const teksRedup = Color(0xFF46604C);
const merah = Color(0xFFB3261E);

ThemeData temaApp() {
  final skema = ColorScheme.fromSeed(seedColor: hijau).copyWith(primary: hijau, onPrimary: Colors.white, surface: Colors.white, error: merah);
  final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));
  const isi = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: latar,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: const AppBarTheme(backgroundColor: hijau, foregroundColor: Colors.white, centerTitle: false),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(64, 48), padding: isi, shape: bentuk, textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, fontSize: 14))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48), padding: isi, shape: bentuk, side: const BorderSide(color: hijau, width: 1.5), textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, fontSize: 14))),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: const TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, fontSize: 14))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      errorMaxLines: 3,
      helperMaxLines: 3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFA9BCAD), width: 1.5)),
    ),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Colors.white, indicatorColor: Color(0xFFCFE6D5)),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
