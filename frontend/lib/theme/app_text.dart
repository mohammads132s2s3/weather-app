import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';

/// Type scale from the design: 12 / 15 / 17 / 24 / 28 / 88 (Inter).
class AppText {
  static TextStyle label(AppPalette p, {double size = 12}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: FontWeight.w500, color: p.muted);

  static TextStyle value(AppPalette p) =>
      GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.48, height: 1.2, color: p.text);

  static TextStyle title(AppPalette p, {double size = 28}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: FontWeight.w700, letterSpacing: -0.02 * size, color: p.text);

  static TextStyle body(AppPalette p, {double size = 15, FontWeight weight = FontWeight.w400, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color ?? p.text);
}
