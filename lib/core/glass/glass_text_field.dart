import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/glass_palette.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

/// A text input on a glass pane, with its error message *below* the glass.
///
/// It is a [FormField], so `Form.validate()` checks it like any other field.
/// The validator always reads [controller.text], so text filled in by code
/// (e.g. the barcode lookup) is validated too.
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    super.key,
    required this.controller,
    this.validator,
    this.forceErrorText,
    this.hintText,
    this.prefixIcon,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? Function(String value)? validator;

  /// Shows this error no matter what the validator says (null = none).
  final String? forceErrorText;

  final String? hintText;
  final IconData? prefixIcon;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;

  /// Shows a "12/40" counter. Typing more is allowed so the user sees why
  /// the value is invalid instead of the keyboard silently ignoring them.
  final int? maxLength;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  FocusNode? _ownFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return FormField<String>(
      validator: (_) =>
          widget.forceErrorText ??
          widget.validator?.call(widget.controller.text),
      builder: (field) {
        final error = widget.forceErrorText ?? field.errorText;
        final length = widget.controller.text.length;
        final max = widget.maxLength;
        final borderColor = error != null
            ? palette.expired
            : _focusNode.hasFocus
            ? palette.accent
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedContainer(
              duration: Motion.fast,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.field),
                border: borderColor == null
                    ? null
                    : Border.all(color: borderColor, width: 1.6),
              ),
              child: GlassSurface(
                radius: Radii.field,
                elevated: false,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  inputFormatters: widget.inputFormatters,
                  onSubmitted: widget.onSubmitted,
                  style: textTheme.bodyLarge,
                  onChanged: (value) {
                    field.didChange(value);
                    widget.onChanged?.call(value);
                  },
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    prefixIcon: widget.prefixIcon == null
                        ? null
                        : Icon(widget.prefixIcon, color: palette.textSecondary),
                    filled: false,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: 15,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: FieldMessage(text: error)),
                if (max != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: Space.xs),
                    child: Text(
                      '$length/$max',
                      style: textTheme.labelMedium?.copyWith(
                        color: length > max
                            ? palette.expired
                            : palette.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The small message under a field. Animates in and out; read aloud by
/// screen readers when it appears.
class FieldMessage extends StatelessWidget {
  const FieldMessage({
    super.key,
    required this.text,
    this.icon = Icons.error_rounded,
    this.color,
  });

  final String? text;
  final IconData icon;

  /// Defaults to the error red.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final messageColor = color ?? palette.expired;
    final message = text;

    return AnimatedSize(
      duration: Motion.medium,
      curve: Motion.enter,
      alignment: Alignment.topLeft,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 6, left: Space.xxs),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(icon, size: 16, color: messageColor),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        message,
                        style: TextStyle(
                          color: messageColor,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
