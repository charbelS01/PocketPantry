import 'package:flutter/material.dart';

import '../../core/config/student_rules.dart';
import '../../core/glass/glass_button.dart';
import '../../core/glass/glass_surface.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';

/// "My rules": the three ID-based rules this app follows (info button).
class RulesDialog extends StatelessWidget {
  const RulesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            type: MaterialType.transparency,
            child: GlassSurface(
              radius: Radii.sheet,
              blur: 30,
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'My rules',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Space.xxs),
                  Text(
                    'Worked out from student ID ${StudentRules.studentId}',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: Space.lg),
                  const _RuleRow(
                    letter: 'A',
                    title: 'Soon threshold',
                    value: '${StudentRules.soonThresholdDays} days',
                    reason: 'Last digit is 3',
                  ),
                  const _RuleRow(
                    letter: 'B',
                    title: 'Sort order',
                    value: StudentRules.sortOrderLabel,
                    reason: 'Second-to-last digit 6 is even; ties A–Z',
                  ),
                  const _RuleRow(
                    letter: 'C',
                    title: 'Extra field',
                    value: StudentRules.extraFieldLabel,
                    reason: 'Digit sum 22, and 22 mod 3 = 1',
                  ),
                  const SizedBox(height: Space.md),
                  GlassButton(
                    label: 'Got it',
                    kind: GlassButtonKind.primary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.letter,
    required this.title,
    required this.value,
    required this.reason,
  });

  final String letter;
  final String title;
  final String value;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              letter,
              style: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.bodyMedium),
                Text(value, style: textTheme.titleMedium),
                Text(
                  reason,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
