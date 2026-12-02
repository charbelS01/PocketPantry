import 'package:flutter/material.dart';

import '../../core/glass/glass_pressable.dart';
import '../../core/glass/glass_surface.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';
import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import 'freshness_ring.dart';
import 'status_pill.dart';
import 'status_style.dart';

/// One row of the list (required feature 2): name, status label, days text
/// and the extra field (storage location). Tapping opens the detail screen.
class PantryItemCard extends StatelessWidget {
  const PantryItemCard({
    super.key,
    required this.item,
    required this.status,
    required this.daysLeft,
    required this.onTap,
  });

  final PantryItem item;
  final ExpiryStatus status;
  final int daysLeft;
  final VoidCallback onTap;

  /// Shared with the detail screen so the ring flies between the screens.
  static String heroTag(PantryItem item) => 'ring-${item.id}';

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final secondary = textTheme.bodyMedium;

    return GlassPressable(
      radius: Radii.card,
      pressedScale: 0.98,
      onPressed: onTap,
      builder: (context, highlighted) => GlassSurface(
        grouped: true,
        highlighted: highlighted,
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Row(
          children: [
            Hero(
              tag: heroTag(item),
              child: FreshnessRing(daysLeft: daysLeft, status: status),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: Space.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusPill(status: status),
                      Text(daysLeftText(daysLeft), style: secondary),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.location.icon,
                            size: 15,
                            color: palette.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Text(item.location.label, style: secondary),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.textTertiary),
          ],
        ),
      ),
    );
  }
}
