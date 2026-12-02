import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/platform_insets.dart';

/// Floating navigation bar in the new Apple style: no solid bar, just glass
/// buttons floating over the content, with a centred title.
class GlassTopBar extends StatelessWidget {
  const GlassTopBar({super.key, this.leading, this.title, this.trailing});

  final Widget? leading;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.md,
        topInset(context) + Space.xs,
        Space.md,
        Space.xs,
      ),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            // Same width on both sides keeps the title truly centred.
            SizedBox(
              width: 110,
              child: Align(
                alignment: Alignment.centerLeft,
                child: leading ?? const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: title == null
                  ? const SizedBox.shrink()
                  : Semantics(
                      header: true,
                      child: Text(
                        title!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
            ),
            SizedBox(
              width: 110,
              child: Align(
                alignment: Alignment.centerRight,
                child: trailing ?? const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centres page content and limits its width on tablets and desktops.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
        child: child,
      ),
    );
  }
}
