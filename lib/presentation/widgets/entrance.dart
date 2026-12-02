import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// Fades and slides a list item in when it first appears. Items start one
/// after another (40 ms apart) so the list "pours" in. Skipped entirely when
/// the user asked the system to reduce motion.
class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final delayMs = index.clamp(0, 8) * 40;
    final totalMs = 340 + delayMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(delayMs / totalMs, 1, curve: Motion.enter),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 18 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
