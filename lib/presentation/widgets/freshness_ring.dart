import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/glass_palette.dart';
import '../../domain/expiry_status.dart';
import 'status_style.dart';

/// A ring that empties as the expiry date gets closer, with the number of
/// days in the middle. Full ring = two weeks or more; expired = full red ring.
class FreshnessRing extends StatelessWidget {
  const FreshnessRing({
    super.key,
    required this.daysLeft,
    required this.status,
    this.size = 56,
  });

  final int daysLeft;
  final ExpiryStatus status;
  final double size;

  static const int _fullRingDays = 14;

  double get _fraction {
    if (daysLeft < 0) return 1;
    return (daysLeft / _fullRingDays).clamp(0.06, 1.0);
  }

  String get _caption => switch (daysLeft) {
    < 0 => 'ago',
    0 => 'today',
    1 => 'day',
    _ => 'days',
  };

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final color = status.color(palette);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // The ring is laid out at its own size, then scaled to whatever space it
    // gets. During the Hero flight between list and detail that space is
    // smaller than `size` (and not always square), so the ring shrinks as a
    // whole instead of squashing or overflowing its text.
    // The Material gives the text its theme style while the ring flies in
    // the Overlay (outside any page); without it Flutter draws its yellow
    // "missing Material" underline under the numbers.
    return ExcludeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: FittedBox(
          child: SizedBox.square(
            dimension: size,
            // No `begin`: a new ring is drawn straight at its value, and the
            // arc only animates when the days left change (e.g. after an
            // edit). With `begin: 0` every new copy of the ring refilled from
            // empty: on opening an item (the Hero makes new copies), on
            // coming back (the row's ring is put back after the flight) and
            // when a row scrolled back into view.
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _fraction),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => CustomPaint(
                painter: _RingPainter(
                  fraction: value,
                  color: color,
                  track: palette.hairline,
                  strokeWidth: size * 0.085,
                ),
                child: child,
              ),
              child: Padding(
                padding: EdgeInsets.all(size * 0.16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        child: Text(
                          '${daysLeft.abs()}',
                          style: TextStyle(
                            fontSize: size * 0.34,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                            color: palette.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    Text(
                      _caption,
                      style: TextStyle(
                        fontSize: size * 0.165,
                        fontWeight: FontWeight.w600,
                        height: 1.1,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.color,
    required this.track,
    required this.strokeWidth,
  });

  final double fraction;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);
    canvas.drawArc(
      rect,
      -math.pi / 2, // start at 12 o'clock
      2 * math.pi * fraction,
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}
