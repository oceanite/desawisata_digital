// WBS 3.3.1 — tema: Material 3, ikon & tombol besar untuk literasi
// digital beragam.
import 'package:flutter/material.dart';

class Warna {
  static const primary = Color(0xFF1D546C);
  static const secondary = Color(0xFF1A3D64);
  static const gelap = Color(0xFF0C2B4E);
  static const latar = Color(0xFFF4F4F4);

  static const hijau = Color(0xFF2E7D32);
  static const kuning = Color(0xFFF9A825);
  static const merah = Color(0xFFC62828);
}

ThemeData temaAplikasi() {
  final skema = ColorScheme.fromSeed(seedColor: Warna.primary).copyWith(
    primary: Warna.primary,
    secondary: Warna.secondary,
    tertiary: Warna.gelap,
    surface: Colors.white,
    error: Warna.merah,
  );
  const tinggiTombol = Size(64, 56);
  const teksTombol = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
  final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.latar,
    appBarTheme: const AppBarTheme(
      backgroundColor: Warna.gelap,
      foregroundColor: Colors.white,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(fontSize: 18),
      bodyMedium: TextStyle(fontSize: 16),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
    iconTheme: const IconThemeData(size: 28),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: tinggiTombol, textStyle: teksTombol, shape: bentuk),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: tinggiTombol, textStyle: teksTombol, shape: bentuk),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(minimumSize: tinggiTombol, textStyle: teksTombol, shape: bentuk),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      labelStyle: const TextStyle(fontSize: 17),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    // tanggal berformat Indonesia lebih panjang; headline bawaan (24 sp)
    // meluap di dialog rentang tanggal mode input pada layar sempit
    datePickerTheme: const DatePickerThemeData(
      rangePickerHeaderHeadlineStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: TextStyle(fontSize: 16),
    ),
  );
}
