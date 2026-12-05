import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// ─── Nez Design System — Typography ──────────────────────────────────────────
///
/// Two font roles:
///   Display / headings → Nunito  (Extra Bold 900, punchy editorial)
///   Body / labels      → Buenard (Bold 700, warm readable serif)
///
/// Import with:
///   import 'package:nez_app/core/theme/nez_typography.dart';
///
/// Usage:  NezTextStyle.display(fontSize: 56)
///         NezTextStyle.body()
/// ─────────────────────────────────────────────────────────────────────────────
abstract final class NezTextStyle {
  // ─────────────────────────────────────────────────────────────────────────
  // DISPLAY  (Nunito 900) — hero headlines, section titles, CTA labels
  // ─────────────────────────────────────────────────────────────────────────

  /// Giant hero headline (60–64 px), tight line-height, editorial yellow.
  static TextStyle heroDisplay({
    double fontSize = 62,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 0.92,
        letterSpacing: -1.5,
      );

  /// Large section heading — "Login to continue.", "Create your account." etc.
  static TextStyle displayLarge({
    double fontSize = 40,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 1.05,
        letterSpacing: -0.5,
      );

  /// Medium display heading — used inside preference forms.
  static TextStyle displayMedium({
    double fontSize = 32,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        height: 1.05,
        letterSpacing: -0.5,
      );

  /// Pill / chip label (e.g. "WELCOME BACK", "STEP 2 OF 3").
  static TextStyle chipLabel({
    double fontSize = 11,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.6,
      );

  /// Eyebrow / sub-label in hero panel ("ONLY THE BEST", "JOIN TODAY").
  static TextStyle eyebrow({
    double fontSize = 11,
    Color color = Colors.white,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.8,
      );

  /// All-caps field label above inputs ("EMAIL", "PASSWORD").
  static TextStyle fieldLabel({
    double fontSize = 12,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.4,
      );

  /// Button label (primary CTA).
  static TextStyle button({
    double fontSize = 17,
    Color color = Colors.white,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      );

  /// Social button label (Google / Apple).
  static TextStyle socialButton({
    double fontSize = 14,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
      );

  /// Question label inside preference forms.
  static TextStyle questionLabel({
    double fontSize = 15,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.3,
      );

  // ─────────────────────────────────────────────────────────────────────────
  // BODY  (Buenard 700) — subtitles, hints, option tile text, tags
  // ─────────────────────────────────────────────────────────────────────────

  /// Page / section subtitle beneath the display heading.
  static TextStyle subtitle({
    double fontSize = 14,
    Color? color,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.35,
      );

  /// Input placeholder / hint text.
  static TextStyle hint({
    double fontSize = 16,
    Color? color,
  }) =>
      GoogleFonts.buenard(
        color: (color ?? Colors.grey).withValues(alpha: 0.5),
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
      );

  /// Body text inside inputs, option tiles, and rich-text blocks.
  static TextStyle body({
    double fontSize = 17,
    Color? color,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
      );

  /// Smaller body — divider labels, italic links, terms text.
  static TextStyle bodySmall({
    double fontSize = 13,
    Color? color,
    bool italic = false,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        height: 1.45,
      );

  /// Inline link / underlined text (e.g. "Forgot password?").
  static TextStyle link({
    double fontSize = 14,
    Color? color,
    bool italic = false,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        decoration: TextDecoration.underline,
        decorationColor: color,
      );

  /// Error / feedback message text inside alert blocks.
  static TextStyle errorText({
    double fontSize = 14,
    Color? color,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.3,
      );

  /// Category chip label inside chip components.
  static TextStyle categoryChip({
    double fontSize = 13,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
      );

  /// Option tile label (radio-tile text in preferences2).
  static TextStyle optionTile({
    double fontSize = 14,
    Color? color,
  }) =>
      GoogleFonts.buenard(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.35,
      );
}
