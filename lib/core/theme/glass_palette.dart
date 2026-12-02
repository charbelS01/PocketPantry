import 'package:flutter/material.dart';

/// Colour tokens for the Liquid Glass look, with a light and a dark version.
///
/// Stored as a [ThemeExtension] so any widget can read the current set with
/// `GlassPalette.of(context)` and the right colours follow the system theme.
@immutable
class GlassPalette extends ThemeExtension<GlassPalette> {
  const GlassPalette({
    required this.background,
    required this.blobs,
    required this.glassTint,
    required this.glassTintOpacity,
    required this.rimLight,
    required this.rimShade,
    required this.shadow,
    required this.fieldFill,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accent,
    required this.onAccent,
    required this.expired,
    required this.soon,
    required this.ok,
    required this.scrim,
  });

  /// Base colour behind everything.
  final Color background;

  /// Soft colour blobs drifting in the background; glass refracts them.
  final List<Color> blobs;

  /// Colour mixed into every glass pane and how strong it is (0–1).
  final Color glassTint;
  final double glassTintOpacity;

  /// Bright edge where light hits the glass, and the dim opposite edge.
  final Color rimLight;
  final Color rimShade;

  final Color shadow;

  /// Inputs inside a glass card (no blur on blur, as Apple recommends).
  final Color fieldFill;
  final Color hairline;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  final Color accent;
  final Color onAccent;

  /// Status colours, always shown together with an icon and a word.
  final Color expired;
  final Color soon;
  final Color ok;

  /// Darkens the screen behind dialogs.
  final Color scrim;

  static GlassPalette of(BuildContext context) =>
      Theme.of(context).extension<GlassPalette>()!;

  static const light = GlassPalette(
    background: Color(0xFFEFF3F9),
    blobs: [
      Color(0xFF7FE0BC), // mint
      Color(0xFFFFBE94), // peach
      Color(0xFFBBA9FF), // lavender
      Color(0xFF8CCBFF), // sky
    ],
    glassTint: Colors.white,
    glassTintOpacity: 0.50,
    rimLight: Color(0xF2FFFFFF),
    rimShade: Color(0x40FFFFFF),
    shadow: Color(0x1F1B2A4A),
    fieldFill: Color(0x99FFFFFF),
    hairline: Color(0x1A0E1525),
    textPrimary: Color(0xFF0E1525),
    textSecondary: Color(0xA30E1525), // 64 %
    textTertiary: Color(0x730E1525), // 45 %
    accent: Color(0xFF1E62E6),
    onAccent: Colors.white,
    expired: Color(0xFFC81E1E),
    soon: Color(0xFFB45309),
    ok: Color(0xFF15803D),
    scrim: Color(0x470A1020),
  );

  static const dark = GlassPalette(
    background: Color(0xFF060A14),
    blobs: [
      Color(0xFF0F8A7A), // teal
      Color(0xFF4338CA), // indigo
      Color(0xFF8B2FC9), // plum
      Color(0xFFB4621A), // amber glow
    ],
    glassTint: Colors.white,
    glassTintOpacity: 0.10,
    rimLight: Color(0x80FFFFFF),
    rimShade: Color(0x14FFFFFF),
    shadow: Color(0x73000000),
    fieldFill: Color(0x14FFFFFF),
    hairline: Color(0x1FFFFFFF),
    textPrimary: Color(0xFFF5F7FB),
    textSecondary: Color(0xB3F5F7FB), // 70 %
    textTertiary: Color(0x80F5F7FB), // 50 %
    accent: Color(0xFF2F6FEA),
    onAccent: Colors.white,
    expired: Color(0xFFFF7A70),
    soon: Color(0xFFFBBF24),
    ok: Color(0xFF4ADE80),
    scrim: Color(0x80000000),
  );

  @override
  GlassPalette copyWith() => this;

  /// Light and dark are swapped as a whole, so no colour blending is needed.
  @override
  GlassPalette lerp(GlassPalette? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
