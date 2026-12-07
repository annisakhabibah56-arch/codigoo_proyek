import 'package:flutter/material.dart';

const Color kBlue = Color(0xFF1F6FEB);
const Color kBlue2 = Color(0xFF0B4FC2);
const Color kNavy = Color(0xFF0D2F73);
const Color kOrange = Color(0xFFFF9F1C);
const Color kGreen = Color(0xFF22B573);
const Color kRed = Color(0xFFEF4444);
const Color kText = Color(0xFF16294D);
const Color kLine = Color(0xFFE4ECF8);

ThemeData buildTheme(bool dark) {
  final base = ColorScheme.fromSeed(
    seedColor: kBlue,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  final cs = base.copyWith(
    primary: kBlue,
    onPrimary: Colors.white,
    surface: dark ? const Color(0xFF13224A) : Colors.white,
    onSurface: dark ? const Color(0xFFE8EFFF) : kText,
  );
  final line = dark ? const Color(0xFF23366B) : kLine;
  final fill = dark ? const Color(0xFF0F1C3F) : const Color(0xFFF3F8FF);
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor:
        dark ? const Color(0xFF0B1630) : const Color(0xFFEAF3FF),
    dividerColor: line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fill,
      border: border(line),
      enabledBorder: border(line),
      focusedBorder: border(kBlue),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
  );
}

Color muted(BuildContext c) =>
    Theme.of(c).colorScheme.onSurface.withValues(alpha: 0.6);
Color lineC(BuildContext c) => Theme.of(c).dividerColor;
Color softC(BuildContext c) => Theme.of(c).brightness == Brightness.dark
    ? const Color(0xFF0F1C3F)
    : const Color(0xFFF3F8FF);
Color surfaceC(BuildContext c) => Theme.of(c).colorScheme.surface;
