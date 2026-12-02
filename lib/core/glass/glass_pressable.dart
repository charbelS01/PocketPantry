import 'package:flutter/material.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';

/// Makes any glass shape behave like a button on every platform:
///
/// * touch: shrinks slightly while pressed and springs back on release,
/// * mouse: pointer cursor and a brighter "hover" glass,
/// * keyboard: reachable with Tab, shows a focus ring, Enter/Space activate,
/// * screen readers: announced as a button with a label.
///
/// [builder] receives `highlighted` (hovered or pressed) so the glass can glow.
class GlassPressable extends StatefulWidget {
  const GlassPressable({
    super.key,
    required this.builder,
    required this.onPressed,
    this.radius = Radii.pill,
    this.semanticLabel,
    this.pressedScale = 0.96,
    this.selected,
  });

  final Widget Function(BuildContext context, bool highlighted) builder;

  /// Null disables the control.
  final VoidCallback? onPressed;

  /// Shape of the keyboard focus ring.
  final double radius;
  final String? semanticLabel;
  final double pressedScale;

  /// For toggle-like controls (segments): announced as selected.
  final bool? selected;

  @override
  State<GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<GlassPressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);

    return Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _pressed ? widget.pressedScale : 1,
            duration: _pressed ? Motion.fast : Motion.medium,
            curve: _pressed ? Curves.easeOut : Motion.spring,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: _focused
                    ? Border.all(color: palette.accent, width: 2.5)
                    : null,
              ),
              child: widget.builder(context, _pressed || _hovered),
            ),
          ),
        ),
      ),
    );
  }
}
