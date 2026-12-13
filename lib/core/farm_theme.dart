import 'package:flutter/material.dart';

const forest = Color(0xff173d32);
const paper = Color(0xfff6f5ed);
const cream = Color(0xfffffdf7);
const ink = Color(0xff192b22);
const muted = Color(0xff4c6152);
const leaf = Color(0xffdcead4);
const lime = Color(0xffdaeb9a);
const border = Color(0xffdde2d4);
const wheat = Color(0xfff0e4c5);
const ochre = Color(0xff694d23);
const blush = Color(0xfff5e3dc);

ThemeData farmTheme(String? fontFamily) {
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  final button = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
    shape: WidgetStatePropertyAll(shape),
  );
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: border),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: fontFamily,
    colorScheme: ColorScheme.fromSeed(seedColor: forest).copyWith(
      primary: forest,
      onPrimary: cream,
      primaryContainer: leaf,
      onPrimaryContainer: forest,
      surface: cream,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainer: paper,
      surfaceContainerHigh: leaf,
      outline: muted,
      outlineVariant: border,
    ),
    scaffoldBackgroundColor: paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
    ),
    cardTheme: CardThemeData(
      color: cream,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: button),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        side: const WidgetStatePropertyAll(BorderSide(color: border)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: button.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? null : forest,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? null : cream,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cream,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      contentPadding: const EdgeInsets.all(14),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: cream,
      selectedColor: leaf,
      side: const BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: cream,
      indicatorColor: leaf,
      height: 68,
    ),
    dividerColor: border,
  );
}
