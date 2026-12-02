import 'package:flutter/material.dart';

import '../../core/glass/glass_button.dart';
import '../../core/glass/glass_surface.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';

/// Shown when there is nothing to list: the whole pantry is empty
/// (with a button to add the first item) or the chosen filter has no items.
class EmptyPantry extends StatelessWidget {
  const EmptyPantry({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.kitchen_rounded,
    this.onAdd,
  });

  /// The empty-pantry state, with the exact text required by the brief.
  const EmptyPantry.pantry({Key? key, required VoidCallback onAdd})
    : this(
        key: key,
        title: 'Your pantry is empty',
        message:
            'Add the food you buy and PocketPantry will show '
            'you what to use first.',
        onAdd: onAdd,
      );

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xxl,
        vertical: Space.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassSurface(
            radius: Radii.pill,
            child: SizedBox.square(
              dimension: 104,
              child: Icon(icon, size: 48, color: palette.accent),
            ),
          ),
          const SizedBox(height: Space.xl),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: Space.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          if (onAdd != null) ...[
            const SizedBox(height: Space.xl),
            GlassButton(
              label: 'Add your first item',
              icon: Icons.add_rounded,
              kind: GlassButtonKind.primary,
              onPressed: onAdd,
            ),
          ],
        ],
      ),
    );
  }
}
