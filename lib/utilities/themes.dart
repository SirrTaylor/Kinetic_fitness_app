import 'package:flutter/material.dart';

class AppColors {
  static const darkGreen = Color(0xFF1F271B);
  static const teal = Color(0xFF0B4F6C);
  static const blue = Color(0xFF145C9E);
  static const lightGreen = Color(0xFF68D061);
  static const offWhite = Color(0xFFF2EFED);
}

final appTheme = ThemeData(
  primaryColor: AppColors.teal,
  scaffoldBackgroundColor: AppColors.offWhite,
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: EdgeInsets.symmetric(horizontal: 70, vertical: 15),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    filled: true,
    fillColor: Colors.white,
  ),
);
