import 'dart:ui';

import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const seed = Color(0xFF1B8A5A);
  static const emerald = Color(0xFF10B981);
  static const earth = Color(0xFF9B6B43);
  static const leaf = Color(0xFF64A12D);

  static ThemeData light() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ).copyWith(
          primary: seed,
          secondary: earth,
          tertiary: leaf,
          surface: const Color(0xFFF7FAF7),
        );
    return _theme(colorScheme);
  }

  static ThemeData dark() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: emerald,
          brightness: Brightness.dark,
        ).copyWith(
          primary: emerald,
          secondary: const Color(0xFFD0A77A),
          tertiary: const Color(0xFF9FD56C),
          surface: const Color(0xFF101713),
        );
    return _theme(colorScheme);
  }

  static ThemeData _theme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
      textTheme: Typography.material2021().black.apply(
        fontFamily: 'Roboto',
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  static BoxDecoration ecoGradient(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          scheme.primary.withValues(alpha: 0.95),
          scheme.tertiary.withValues(alpha: 0.88),
          scheme.secondary.withValues(alpha: 0.76),
        ],
      ),
      borderRadius: BorderRadius.circular(8),
      boxShadow: [
        BoxShadow(
          blurRadius: 24,
          offset: const Offset(0, 16),
          color: scheme.primary.withValues(alpha: 0.18),
        ),
      ],
    );
  }

  static ImageFilter get glassBlur => ImageFilter.blur(sigmaX: 16, sigmaY: 16);
}
