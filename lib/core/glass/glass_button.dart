import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';
import 'glass_pressable.dart';
import 'glass_surface.dart';

enum GlassButtonKind {
  /// Accent-tinted glass: the one main action of a screen.
  primary,

  /// Clear glass: secondary actions.
  secondary,

  /// Red-tinted glass: deleting.
  destructive,
}

/// A pill-shaped Liquid Glass button with an optional icon and a loading state.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = GlassButtonKind.secondary,
    this.isLoading = false,
    this.expand = false,
    this.compact = false,
  });

  final String label;
  final IconData? icon;

  /// Null shows the button as disabled.
  final VoidCallback? onPressed;
  final GlassButtonKind kind;

  /// Shows a spinner instead of the icon and disables the button.
  final bool isLoading;

  /// Fill the available width.
  final bool expand;

  /// 44 pt high instead of 52 pt.
  final bool compact;

  // A red that keeps white text readable (contrast ≥ 4.5:1) in both themes.
  static const Color _destructiveFill = Color(0xFFD93036);

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final enabled = onPressed != null && !isLoading;

    final (Color? tint, Color foreground) = switch (kind) {
      GlassButtonKind.primary => (palette.accent, palette.onAccent),
      GlassButtonKind.destructive => (_destructiveFill, Colors.white),
      GlassButtonKind.secondary => (null, palette.textPrimary),
    };

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: foreground,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 20, color: foreground),
        if (isLoading || icon != null) const SizedBox(width: Space.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: foreground),
          ),
        ),
      ],
    );

    return AnimatedOpacity(
      duration: Motion.fast,
      opacity: enabled ? 1 : (isLoading ? 0.75 : 0.45),
      child: GlassPressable(
        onPressed: enabled ? onPressed : null,
        semanticLabel: isLoading ? '$label, loading' : null,
        builder: (context, highlighted) => GlassSurface(
          radius: Radii.pill,
          tint: tint,
          highlighted: highlighted,
          elevated: kind != GlassButtonKind.secondary,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: compact ? Layout.minTouchTarget : 52,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? Space.md : Space.lg,
              ),
              child: Center(widthFactor: 1, heightFactor: 1, child: content),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round 44 × 44 glass button with an icon and a tooltip / screen-reader
/// label (icon-only buttons must always say what they do).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    return Tooltip(
      message: label,
      child: GlassPressable(
        onPressed: onPressed,
        semanticLabel: label,
        pressedScale: 0.9,
        builder: (context, highlighted) => GlassSurface(
          radius: Radii.pill,
          highlighted: highlighted,
          child: SizedBox.square(
            dimension: Layout.minTouchTarget,
            child: Icon(icon, size: 22, color: color ?? palette.textPrimary),
          ),
        ),
      ),
    );
  }
}
