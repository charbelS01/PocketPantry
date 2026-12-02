import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

/// Shows [builder] as a dialog: the screen behind blurs and dims (Apple uses
/// blur to say "the background is paused"), and the card pops in with a
/// small spring. Tapping outside or pressing Esc closes it.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String barrierLabel = 'Close',
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: Colors.transparent,
    transitionDuration: Motion.medium,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final palette = GlassPalette.of(context);
      final fade = CurvedAnimation(
        parent: animation,
        curve: Motion.enter,
        reverseCurve: Curves.easeIn,
      );
      final pop = CurvedAnimation(
        parent: animation,
        curve: Motion.spring,
        reverseCurve: Curves.easeIn,
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: AnimatedBuilder(
              animation: fade,
              builder: (context, _) => BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 10 * fade.value,
                  sigmaY: 10 * fade.value,
                ),
                child: ColoredBox(
                  color: palette.scrim.withValues(
                    alpha: palette.scrim.a * fade.value,
                  ),
                ),
              ),
            ),
          ),
          FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1).animate(pop),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

/// A glass alert card: optional icon, title, message and a row of buttons.
class GlassAlertDialog extends StatelessWidget {
  const GlassAlertDialog({
    super.key,
    required this.title,
    required this.message,
    required this.actions,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String message;
  final List<Widget> actions;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              child: GlassSurface(
                radius: Radii.sheet,
                blur: 30,
                padding: const EdgeInsets.fromLTRB(
                  Space.xl,
                  Space.xl,
                  Space.xl,
                  Space.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 36, color: iconColor ?? palette.accent),
                      const SizedBox(height: Space.sm),
                    ],
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: Space.xl),
                    Row(
                      children: [
                        for (var i = 0; i < actions.length; i++) ...[
                          if (i > 0) const SizedBox(width: Space.sm),
                          Expanded(child: actions[i]),
                        ],
                      ],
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
