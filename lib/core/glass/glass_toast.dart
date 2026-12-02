import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

/// A short glass message at the bottom of the screen ("Milk added"),
/// with an optional action such as Undo. Disappears after 4 seconds.
void showGlassToast(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_rounded,
  Color? iconColor,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final palette = GlassPalette.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final screenWidth = MediaQuery.sizeOf(context).width;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        padding: EdgeInsets.zero,
        width: math.min(screenWidth - Space.xxl, 440),
        clipBehavior: Clip.none,
        content: GlassSurface(
          radius: Radii.pill,
          blur: 30,
          padding: const EdgeInsets.fromLTRB(Space.md, 6, 6, 6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Layout.minTouchTarget),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor ?? palette.ok),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: palette.accent,
                      minimumSize: const Size(64, Layout.minTouchTarget),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      onAction();
                    },
                    child: Text(actionLabel),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
}
