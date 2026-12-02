import 'package:flutter/animation.dart';

/// Spacing scale on a 4-point grid. Use these instead of magic numbers.
abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii. Glass shapes are rounded, like Apple's Liquid Glass.
abstract final class Radii {
  static const double field = 16;
  static const double card = 24;
  static const double sheet = 32;
  static const double pill = 999;
}

/// Animation timings: short for feedback, longer for screen changes.
abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  /// Things entering the screen decelerate.
  static const Curve enter = Curves.easeOutCubic;

  /// A small overshoot that feels springy, for press-release and pop-ins.
  static const Curve spring = Curves.easeOutBack;
}

/// Layout limits.
abstract final class Layout {
  /// Minimum size of anything tappable (Apple HIG: 44 pt).
  static const double minTouchTarget = 44;

  /// On tablets and desktops the content stays a comfortable reading width.
  static const double maxContentWidth = 640;
}
