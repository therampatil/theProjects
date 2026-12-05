import 'package:flutter/material.dart';

extension NezColorsContextExt on BuildContext {
  NezThemeExtension get colors => Theme.of(this).extension<NezThemeExtension>()!;
}

class NezThemeExtension extends ThemeExtension<NezThemeExtension> {
  NezThemeExtension({
    required this.lavender,
    required this.lavenderDark,
    required this.lavenderGlow,
    required this.yellow,
    required this.yellowMuted,
    required this.coral,
    required this.coralDark,
    required this.coralGlow,
    required this.canvas,
    required this.card,
    required this.ink,
    required this.muted,
    required this.strokeLight,
    required this.strokeInk,
    required this.success,
    required this.error,
    required this.whiteGlow07,
    required this.whiteGlow06,
    required this.whiteGlow18,
    required this.whiteGlow30,
    required this.yellowDecor,
    required this.coralDecor,
  });

  final Color lavender;
  final Color lavenderDark;
  final Color lavenderGlow;
  final Color yellow;
  final Color yellowMuted;
  final Color coral;
  final Color coralDark;
  final Color coralGlow;
  final Color canvas;
  final Color card;
  final Color ink;
  final Color muted;
  final Color strokeLight;
  final Color strokeInk;
  final Color success;
  final Color error;
  final Color whiteGlow07;
  final Color whiteGlow06;
  final Color whiteGlow18;
  final Color whiteGlow30;
  final Color yellowDecor;
  final Color coralDecor;

  @override
  ThemeExtension<NezThemeExtension> copyWith({
    Color? lavender,
    Color? lavenderDark,
    Color? lavenderGlow,
    Color? yellow,
    Color? yellowMuted,
    Color? coral,
    Color? coralDark,
    Color? coralGlow,
    Color? canvas,
    Color? card,
    Color? ink,
    Color? muted,
    Color? strokeLight,
    Color? strokeInk,
    Color? success,
    Color? error,
    Color? whiteGlow07,
    Color? whiteGlow06,
    Color? whiteGlow18,
    Color? whiteGlow30,
    Color? yellowDecor,
    Color? coralDecor,
  }) {
    return NezThemeExtension(
      lavender: lavender ?? this.lavender,
      lavenderDark: lavenderDark ?? this.lavenderDark,
      lavenderGlow: lavenderGlow ?? this.lavenderGlow,
      yellow: yellow ?? this.yellow,
      yellowMuted: yellowMuted ?? this.yellowMuted,
      coral: coral ?? this.coral,
      coralDark: coralDark ?? this.coralDark,
      coralGlow: coralGlow ?? this.coralGlow,
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      strokeLight: strokeLight ?? this.strokeLight,
      strokeInk: strokeInk ?? this.strokeInk,
      success: success ?? this.success,
      error: error ?? this.error,
      whiteGlow07: whiteGlow07 ?? this.whiteGlow07,
      whiteGlow06: whiteGlow06 ?? this.whiteGlow06,
      whiteGlow18: whiteGlow18 ?? this.whiteGlow18,
      whiteGlow30: whiteGlow30 ?? this.whiteGlow30,
      yellowDecor: yellowDecor ?? this.yellowDecor,
      coralDecor: coralDecor ?? this.coralDecor,
    );
  }

  @override
  ThemeExtension<NezThemeExtension> lerp(ThemeExtension<NezThemeExtension>? other, double t) {
    if (other is! NezThemeExtension) return this;
    return NezThemeExtension(
      lavender: Color.lerp(lavender, other.lavender, t)!,
      lavenderDark: Color.lerp(lavenderDark, other.lavenderDark, t)!,
      lavenderGlow: Color.lerp(lavenderGlow, other.lavenderGlow, t)!,
      yellow: Color.lerp(yellow, other.yellow, t)!,
      yellowMuted: Color.lerp(yellowMuted, other.yellowMuted, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      coralDark: Color.lerp(coralDark, other.coralDark, t)!,
      coralGlow: Color.lerp(coralGlow, other.coralGlow, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      strokeLight: Color.lerp(strokeLight, other.strokeLight, t)!,
      strokeInk: Color.lerp(strokeInk, other.strokeInk, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      whiteGlow07: Color.lerp(whiteGlow07, other.whiteGlow07, t)!,
      whiteGlow06: Color.lerp(whiteGlow06, other.whiteGlow06, t)!,
      whiteGlow18: Color.lerp(whiteGlow18, other.whiteGlow18, t)!,
      whiteGlow30: Color.lerp(whiteGlow30, other.whiteGlow30, t)!,
      yellowDecor: Color.lerp(yellowDecor, other.yellowDecor, t)!,
      coralDecor: Color.lerp(coralDecor, other.coralDecor, t)!,
    );
  }
}

class NezColors {
  static NezThemeExtension light = NezThemeExtension(
    lavender: Color(0xFF8B7FD4),
    lavenderDark: Color(0xFF7068B8),
    lavenderGlow: Color(0x2E8B7FD4),
    yellow: Color(0xFFF5E642),
    yellowMuted: Color(0x26F5E642),
    coral: Color(0xFFFF7B7B),
    coralDark: Color(0xFFFF5555),
    coralGlow: Color(0x59FF7B7B),
    canvas: Color(0xFFFAF8F2),
    card: Color(0xFFFFFDF6),
    ink: Color(0xFF1A1A2E),
    muted: Color(0xFF6B6591),
    strokeLight: Color(0xFFDAD5F0),
    strokeInk: Color(0x1A1A1A2E),
    success: Color(0xFF2D9B6B),
    error: Color(0xFFFF5555),
    whiteGlow07: Color(0x12FFFFFF),
    whiteGlow06: Color(0x0FFFFFFF),
    whiteGlow18: Color(0x2EFFFFFF),
    whiteGlow30: Color(0x4DFFFFFF),
    yellowDecor: Color(0x40F5E642),
    coralDecor: Color(0xE5FF7B7B),
  );

  static NezThemeExtension dark = NezThemeExtension(
    lavender: Color(0xFFA19CFF),
    lavenderDark: Color(0xFF8D88E6),
    lavenderGlow: Color(0x2EA19CFF),
    yellow: Color(0xFFFFD460),
    yellowMuted: Color(0x26FFD460),
    coral: Color(0xFFFF8275),
    coralDark: Color(0xFFFF9C93),
    coralGlow: Color(0x59FF8275),
    canvas: Color(0xFF1A1A24),
    card: Color(0xFF252530),
    ink: Color(0xFFF9F7F4),
    muted: Color(0xFF9E9E9E),
    strokeLight: Color(0xFF363645),
    strokeInk: Color(0x40F9F7F4),
    success: Color(0xFF66BB6A),
    error: Color(0xFFEF5350),
    whiteGlow07: Color(0x12FFFFFF),
    whiteGlow06: Color(0x0FFFFFFF),
    whiteGlow18: Color(0x2EFFFFFF),
    whiteGlow30: Color(0x4DFFFFFF),
    yellowDecor: Color(0x40FFD460),
    coralDecor: Color(0xE5FF8275),
  );
}
