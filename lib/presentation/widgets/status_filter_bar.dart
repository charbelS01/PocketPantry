import 'package:flutter/material.dart';

import '../../core/glass/glass_segmented_control.dart';
import '../../core/theme/glass_palette.dart';
import '../../domain/expiry_status.dart';
import 'status_style.dart';

/// Summary + filter in one control: "All 6 · Expired 1 · Soon 2 · OK 3".
/// The selected filter only hides rows; the order always follows Rule B.
class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({
    super.key,
    required this.counts,
    required this.total,
    required this.selected,
    required this.onChanged,
  });

  final Map<ExpiryStatus, int> counts;
  final int total;

  /// Null means "All".
  final ExpiryStatus? selected;
  final ValueChanged<ExpiryStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);

    GlassSegment<ExpiryStatus?> segment(
      ExpiryStatus? status,
      String label,
      int count,
      Color countColor,
    ) {
      return GlassSegment<ExpiryStatus?>(
        value: status,
        semanticLabel: '$label, $count ${count == 1 ? 'item' : 'items'}',
        builder: (context, isSelected) => ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: countColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? palette.textPrimary
                      : palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GlassSegmentedControl<ExpiryStatus?>(
      height: 52,
      selected: selected,
      onChanged: onChanged,
      segments: [
        segment(null, 'All', total, palette.textPrimary),
        for (final status in ExpiryStatus.values)
          segment(
            status,
            status.label,
            counts[status] ?? 0,
            status.color(palette),
          ),
      ],
    );
  }
}
