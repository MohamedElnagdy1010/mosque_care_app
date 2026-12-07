import 'package:flutter/material.dart';

class KhademColors {
  const KhademColors._();

  static const background = Color(0xFFFAF8F3);
  static const cream = Color(0xFFFFF4E2);
  static const lightSand = Color(0xFFFBE8C9);
  static const sand = Color(0xFFF8DFB4);
  static const surface = Color(0xFFFDF5E7);
  static const darkBrown = Color(0xFF4A2A16);
  static const brown = Color(0xFF795735);
  static const gold = Color(0xFFD6A343);
}

final khademTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: KhademColors.background,
  colorScheme: ColorScheme.fromSeed(seedColor: KhademColors.brown),
  fontFamilyFallback: const ['NotoSansArabic'],
);
