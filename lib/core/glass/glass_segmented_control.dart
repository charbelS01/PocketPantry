import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';
import 'glass_pressable.dart';
import 'glass_surface.dart';

/// One choice of a [GlassSegmentedControl].
class GlassSegment<T> {
  const GlassSegment({
    required this.value,
    required this.semanticLabel,
    required this.builder,
  });

  final T value;
  final String semanticLabel;

  /// Builds the segment content; `selected` lets it change colour.
  final Widget Function(BuildContext context, bool selected) builder;
}

/// A row of choices on one glass pill. A brighter "droplet" slides with a
/// little spring to the selected choice.
///
/// [selected] can be null (nothing chosen yet), e.g. a required form field.
class GlassSegmentedControl<T> extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = 48,
    this.hasError = false,
  });

  final List<GlassSegment<T>> segments;
  final T? selected;
  final ValueChanged<T> onChanged;
  final double height;

  /// Draws a red outline (used by form validation).
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = segments.indexWhere((s) => s.value == selected);
    const inset = Space.xxs;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.field + inset),
        border: hasError
            ? Border.all(color: palette.expired, width: 1.4)
            : null,
      ),
      child: GlassSurface(
        radius: Radii.field + inset,
        elevated: false,
        padding: const EdgeInsets.all(inset),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final segmentWidth = constraints.maxWidth / segments.length;
              return Stack(
                children: [
                  // The sliding droplet behind the selected segment.
                  AnimatedPositioned(
                    duration: Motion.slow,
                    curve: Motion.spring,
                    left: selectedIndex < 0 ? 0 : selectedIndex * segmentWidth,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    child: AnimatedOpacity(
                      duration: Motion.medium,
                      opacity: selectedIndex < 0 ? 0 : 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: isDark ? 0.16 : 0.78,
                          ),
                          borderRadius: BorderRadius.circular(Radii.field),
                          border: Border.all(color: palette.rimLight, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: palette.shadow,
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < segments.length; i++)
                        Expanded(
                          child: GlassPressable(
                            radius: Radii.field,
                            pressedScale: 0.94,
                            selected: i == selectedIndex,
                            semanticLabel: segments[i].semanticLabel,
                            onPressed: () => onChanged(segments[i].value),
                            builder: (context, _) => Center(
                              child: segments[i].builder(
                                context,
                                i == selectedIndex,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
