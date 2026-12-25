import 'package:flutter/material.dart';

/// Design tokens from the approved design, as a ThemeExtension so that
/// light <-> dark changes interpolate smoothly.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accent2,
    required this.onAccent,
    required this.line,
    required this.heroA,
    required this.heroB,
    required this.shadow,
  });

  final Color bg, card, text, muted, accent, accent2, onAccent, line, heroA, heroB;
  final List<BoxShadow> shadow;

  static const light = AppPalette(
    bg: Color(0xFFF2F4F8),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF0F172A),
    muted: Color(0xFF556079),
    accent: Color(0xFF2F6BFF),
    accent2: Color(0xFF6B5BFF),
    onAccent: Color(0xFFFFFFFF),
    line: Color(0xFFE3E8F0),
    heroA: Color(0xFFD6E6FF),
    heroB: Color(0xFFF3F7FF),
    shadow: [
      BoxShadow(color: Color.fromRGBO(15, 23, 42, .06), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color.fromRGBO(15, 23, 42, .05), blurRadius: 18, offset: Offset(0, 6)),
    ],
  );

  static const dark = AppPalette(
    bg: Color(0xFF0B1020),
    card: Color(0xFF151B30),
    text: Color(0xFFEEF1F8),
    muted: Color(0xFFA1AAC4),
    accent: Color(0xFF86AEFF),
    accent2: Color(0xFFA78BFA),
    onAccent: Color(0xFF0B1020),
    line: Color(0xFF252D48),
    heroA: Color(0xFF26356B),
    heroB: Color(0xFF2B2455),
    shadow: [
      BoxShadow(color: Color.fromRGBO(0, 0, 0, .4), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color.fromRGBO(0, 0, 0, .25), blurRadius: 24, offset: Offset(0, 8)),
    ],
  );

  @override
  AppPalette copyWith({Color? bg, Color? card, Color? text, Color? muted, Color? accent, Color? accent2, Color? onAccent, Color? line, Color? heroA, Color? heroB, List<BoxShadow>? shadow}) {
    return AppPalette(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accent2: accent2 ?? this.accent2,
      onAccent: onAccent ?? this.onAccent,
      line: line ?? this.line,
      heroA: heroA ?? this.heroA,
      heroB: heroB ?? this.heroB,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      line: Color.lerp(line, other.line, t)!,
      heroA: Color.lerp(heroA, other.heroA, t)!,
      heroB: Color.lerp(heroB, other.heroB, t)!,
      shadow: BoxShadow.lerpList(shadow, other.shadow, t) ?? shadow,
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get pal => Theme.of(this).extension<AppPalette>()!;
}
