import 'package:flutter/material.dart';

import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';
import '../../domain/expiry_status.dart';
import 'status_style.dart';

/// The status label of a row: icon + word on a tinted capsule.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final ExpiryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color(GlassPalette.of(context));
    return Semantics(
      label: 'Status ${status.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(7, 4, 10, 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
