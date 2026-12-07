import 'package:flutter/material.dart';

import 'khadem_colors.dart';

abstract final class KhademTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: KhademColors.primary,
      primary: KhademColors.primary,
      onPrimary: Colors.white,
      primaryContainer: KhademColors.mint,
      onPrimaryContainer: KhademColors.primary,
      secondary: KhademColors.evergreen,
      onSecondary: Colors.white,
      secondaryContainer: KhademColors.tint,
      onSecondaryContainer: KhademColors.primary,
      tertiary: KhademColors.accent,
      onTertiary: KhademColors.ink,
      tertiaryContainer: KhademColors.accentSurface,
      onTertiaryContainer: KhademColors.ink,
      surface: Colors.white,
      onSurface: KhademColors.ink,
      onSurfaceVariant: KhademColors.muted,
      surfaceContainerLow: KhademColors.background,
      surfaceContainer: KhademColors.tint,
      surfaceContainerHigh: KhademColors.mint,
      outline: KhademColors.muted,
      outlineVariant: KhademColors.outline,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: KhademColors.outline),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamilyFallback: const ['NotoSansArabic'],
      colorScheme: scheme,
      scaffoldBackgroundColor: KhademColors.background,
      appBarTheme: const AppBarThemeData(
        backgroundColor: KhademColors.background,
        foregroundColor: KhademColors.primary,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: KhademColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(
            color: KhademColors.evergreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
