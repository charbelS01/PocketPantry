import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';

/// The colourful, slowly moving backdrop that the glass panes blur.
///
/// Liquid Glass only looks like glass when there is something colourful
/// behind it, so every screen is drawn on top of this widget.
///
/// All instances compute their blob positions from the wall clock, so when a
/// new screen slides in, its background lines up with the one underneath and
/// looks like a single fixed backdrop.
class LiquidBackground extends StatefulWidget {
  const LiquidBackground({super.key, required this.child, this.highlight});

  final Widget child;

  /// Optional extra glow (e.g. the status colour on the detail screen).
  final Color? highlight;

  @override
  State<LiquidBackground> createState() => _LiquidBackgroundState();
}

class _LiquidBackgroundState extends State<LiquidBackground>
    with SingleTickerProviderStateMixin {
  // Only used as a "repaint every frame" signal; the painter reads the clock.
  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" setting: keep the background still.
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isAnimating) {
      _ticker.repeat();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _LiquidPainter(
              repaint: _ticker,
              palette: palette,
              highlight: widget.highlight,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// One colour blob: where it rests, how big it is and how fast it drifts.
class _Blob {
  const _Blob(this.anchor, this.radius, this.periodSeconds, this.phase);

  final Offset anchor; // 0–1 fractions of the screen
  final double radius; // fraction of the longest screen side
  final double periodSeconds;
  final double phase;
}

class _LiquidPainter extends CustomPainter {
  _LiquidPainter({
    required Listenable repaint,
    required this.palette,
    required this.highlight,
    required this.isDark,
  }) : super(repaint: repaint);

  final GlassPalette palette;
  final Color? highlight;
  final bool isDark;

  static const _blobs = [
    _Blob(Offset(0.12, 0.08), 0.55, 23, 0.0),
    _Blob(Offset(0.92, 0.32), 0.50, 29, 1.7),
    _Blob(Offset(0.08, 0.72), 0.58, 31, 3.1),
    _Blob(Offset(0.86, 0.96), 0.52, 37, 4.4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.background);

    final seconds = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final longest = math.max(size.width, size.height);
    final blobAlpha = isDark ? 0.55 : 0.75;

    for (var i = 0; i < _blobs.length; i++) {
      final blob = _blobs[i];
      final angle = 2 * math.pi * seconds / blob.periodSeconds + blob.phase;
      // A gentle figure-of-eight drift around the anchor point.
      final center = Offset(
        size.width * blob.anchor.dx + math.sin(angle) * size.width * 0.10,
        size.height * blob.anchor.dy +
            math.cos(angle * 0.8) * size.height * 0.06,
      );
      final color = palette.blobs[i % palette.blobs.length];
      _drawGlow(canvas, center, longest * blob.radius, color, blobAlpha);
    }

    final glow = highlight;
    if (glow != null) {
      _drawGlow(
        canvas,
        Offset(size.width * 0.5, size.height * 0.16),
        longest * 0.42,
        glow,
        isDark ? 0.45 : 0.40,
      );
    }
  }

  void _drawGlow(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double alpha,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_LiquidPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.highlight != highlight;
}
