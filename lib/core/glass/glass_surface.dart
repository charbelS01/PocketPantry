import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';

/// A pane of Liquid Glass. Every glass element in the app is built from it.
///
/// Layers, from back to front:
/// 1. a soft shadow *outside* the shape (lifts the pane off the background),
/// 2. the backdrop, blurred and made more colourful (the frosted look),
/// 3. a tint gradient, lighter where the light comes from (top-left),
/// 4. a sheen over the top half (light reflected on a curved surface),
/// 5. the content,
/// 6. a specular rim: bright on the lit edge, faint on the opposite edge.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = Radii.card,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.blur = 24,
    this.elevated = true,
    this.highlighted = false,
    this.grouped = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  /// Colour of tinted glass (e.g. the accent for a primary button).
  /// Null = clear glass.
  final Color? tint;

  /// Blur strength of whatever is behind the pane.
  final double blur;

  /// Draws the drop shadow.
  final bool elevated;

  /// Slightly brighter, used while hovered or pressed.
  final bool highlighted;

  /// Shares one backdrop with the nearest [BackdropGroup] (faster in long
  /// lists). Only for panes that never overlap each other.
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shape = BorderRadius.circular(radius);
    final filter = _frostFilter(blur);

    final content = CustomPaint(
      painter: _GlassFillPainter(
        radius: radius,
        tint: tint ?? palette.glassTint,
        tintOpacity: tint != null
            ? 0.82
            : palette.glassTintOpacity + (highlighted ? 0.10 : 0),
        sheenOpacity: (isDark ? 0.10 : 0.35) + (highlighted ? 0.08 : 0),
      ),
      foregroundPainter: _GlassRimPainter(
        radius: radius,
        light: palette.rimLight,
        shade: palette.rimShade,
      ),
      child: Padding(padding: padding, child: child),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 22,
                  // Outer only, and centred: the shadow must not show
                  // through (or as a ghost under) the translucent glass.
                  blurStyle: BlurStyle.outer,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: grouped
            ? BackdropFilter.grouped(filter: filter, child: content)
            : BackdropFilter(filter: filter, child: content),
      ),
    );
  }

  /// Blur first, then boost saturation so colours glow through the glass.
  static ImageFilter _frostFilter(double blur) => ImageFilter.compose(
    outer: ColorFilter.matrix(_saturation),
    inner: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
  );

  static final List<double> _saturation = saturationMatrix(1.6);

  /// Standard colour matrix that scales saturation by [s] (1 = unchanged).
  /// Each row mixes the pixel with its grey value (luma weights below).
  static List<double> saturationMatrix(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final k = 1 - s;
    return [
      r * k + s, g * k, b * k, 0, 0, //
      r * k, g * k + s, b * k, 0, 0, //
      r * k, g * k, b * k + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }
}

class _GlassFillPainter extends CustomPainter {
  const _GlassFillPainter({
    required this.radius,
    required this.tint,
    required this.tintOpacity,
    required this.sheenOpacity,
  });

  final double radius;
  final Color tint;
  final double tintOpacity;
  final double sheenOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    // Tint: stronger at the top-left, where the light comes from.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: (tintOpacity * 1.15).clamp(0, 1)),
            tint.withValues(alpha: tintOpacity * 0.75),
          ],
        ).createShader(rect),
    );

    // Sheen over the top half.
    final sheenRect = Rect.fromLTWH(0, 0, size.width, size.height * 0.55);
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: sheenOpacity),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(sheenRect),
    );
  }

  @override
  bool shouldRepaint(_GlassFillPainter old) =>
      old.radius != radius ||
      old.tint != tint ||
      old.tintOpacity != tintOpacity ||
      old.sheenOpacity != sheenOpacity;
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.radius,
    required this.light,
    required this.shade,
  });

  final double radius;
  final Color light;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.2;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // Bright where light enters, faint in the middle, a softer glint
          // where it leaves (light bending through the edge of the glass).
          colors: [
            light,
            shade,
            shade,
            light.withValues(alpha: light.a * 0.6),
          ],
          stops: const [0, 0.38, 0.7, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassRimPainter old) =>
      old.radius != radius || old.light != light || old.shade != shade;
}
