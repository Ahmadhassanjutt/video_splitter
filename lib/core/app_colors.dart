import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const bg = Color(0xFF070812);
  static const surface = Color(0xFF12122A);
  static const purple = Color(0xFF7C3AED);
  static const violet = Color(0xFFA855F7);
  static const cyan = Color(0xFF06B6D4);
  static const pink = Color(0xFFEC4899);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFFB8B8D0);

  static const mainGradient = LinearGradient(
    colors: [purple, violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const bgGradient = LinearGradient(
    colors: [Color(0xFF0B0620), bg, Color(0xFF04121E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
