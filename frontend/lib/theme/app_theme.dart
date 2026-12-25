import 'package:flutter/material.dart';

import 'app_palette.dart';

class AppTheme {
  static final ThemeData light = _build(AppPalette.light, Brightness.light);
  static final ThemeData dark = _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent2,
      onSecondary: p.onAccent,
      error: b == Brightness.light ? const Color(0xFFB3261E) : const Color(0xFFF2B8B5),
      onError: b == Brightness.light ? Colors.white : const Color(0xFF601410),
      surface: p.card,
      onSurface: p.text,
    );
    final base = ThemeData(useMaterial3: true, brightness: b, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      textTheme: base.textTheme.apply(bodyColor: p.text, displayColor: p.text),
      extensions: [p],
    );
  }
}
