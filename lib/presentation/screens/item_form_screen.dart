import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/glass/glass_button.dart';
import '../../core/glass/glass_dialog.dart';
import '../../core/glass/glass_pressable.dart';
import '../../core/glass/glass_segmented_control.dart';
import '../../core/glass/glass_surface.dart';
import '../../core/glass/glass_text_field.dart';
import '../../core/glass/glass_toast.dart';
import '../../core/glass/glass_top_bar.dart';
import '../../core/glass/liquid_background.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/date_utils.dart';
import '../../data/barcode_lookup_service.dart';
import '../../domain/expiry_status.dart';
import '../../domain/item_validators.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_location.dart';
import '../pantry_controller.dart';
import '../widgets/status_pill.dart';
import '../widgets/status_style.dart';

/// Required features 3 and 4 — the add / edit form with barcode lookup.
///
/// [initial] is null when adding a new item, or the item being edited.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.initial});

  final PantryItem? initial;

  /// Slides up from the bottom, like a modal sheet.
  static Route<PantryItem> route({PantryItem? initial}) => CupertinoPageRoute(
    fullscreenDialog: true,
    builder: (_) => ItemFormScreen(initial: initial),
  );

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  late final _nameController = TextEditingController(
    text: widget.initial?.name,
  );
  late final _barcodeController = TextEditingController(
    text: widget.initial?.barcode,
  );
  late DateTime? _expiryDate = widget.initial?.expiryDate;
  late StorageLocation? _location = widget.initial?.location;

  /// After the first Save tap, fields re-check themselves while typing.
  bool _submitted = false;
  bool _saved = false;

  bool _lookingUp = false;
  LookupResult? _lookupResult;
  String? _barcodeError;

  bool get _isAdding => widget.initial == null;

  DateTime get _today =>
      CalendarDays.dateOnly(context.read<PantryController>().today);

  /// True when something differs from what was there when the form opened.
  bool get _hasChanges {
    final initial = widget.initial;
    return _nameController.text.trim() != (initial?.name ?? '') ||
        _barcodeController.text.trim() != (initial?.barcode ?? '') ||
        _expiryDate != initial?.expiryDate ||
        _location != initial?.location;
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- barcode

  Future<void> _lookUp() async {
    final barcode = _barcodeController.text.trim();
    final error = barcode.isEmpty
        ? 'Type a barcode first'
        : ItemValidators.barcode(barcode);
    setState(() {
      _barcodeError = error;
      _lookupResult = null;
    });
    if (error != null) return;

    _hideKeyboard();
    setState(() => _lookingUp = true);

    final result = await context.read<BarcodeLookupService>().lookUp(barcode);
    if (!mounted) return;

    setState(() {
      _lookingUp = false;
      _lookupResult = result;
      if (result is LookupFound) _nameController.text = result.productName;
    });
    if (_submitted) _formKey.currentState!.validate();
  }

  // ------------------------------------------------------------------- date

  /// Unfocuses the text field itself (not just the page), so the keyboard
  /// does not come back when a dialog such as the date picker closes.
  void _hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    _hideKeyboard();
    final today = _today;
    final current = field.value ?? today;
    // The brief only forbids past dates when adding. When editing, a past
    // date is allowed (e.g. correcting an item that has already expired).
    final firstDate = _isAdding
        ? today
        : DateTime(today.year - 5, today.month, today.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(firstDate) ? firstDate : current,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 10),
      helpText: 'Expiry date',
      confirmText: 'Choose',
    );
    if (picked != null) _setDate(field, picked);
  }

  void _setDate(FormFieldState<DateTime> field, DateTime date) {
    field.didChange(date);
    setState(() => _expiryDate = date);
  }

  // ------------------------------------------------------------------- save

  Future<void> _save() async {
    setState(() => _submitted = true);

    // Nothing is saved until every field is valid.
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.heavyImpact();
      if (ItemValidators.name(_nameController.text) != null) {
        _nameFocus.requestFocus();
      }
      return;
    }

    final controller = context.read<PantryController>();
    final barcode = _barcodeController.text.trim();
    final item = PantryItem(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      location: _location!,
      barcode: barcode.isEmpty ? null : barcode,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );

    if (_isAdding) {
      await controller.add(item);
    } else {
      await controller.update(item);
    }
    if (!mounted) return;

    HapticFeedback.lightImpact();
    showGlassToast(
      context,
      message: _isAdding ? '${item.name} added' : 'Changes saved',
    );
    await _leave(item);
  }

  /// PopScope only lets the screen close after a rebuild with `_saved` set,
  /// so mark it, wait for that frame, then close.
  Future<void> _leave([PantryItem? result]) async {
    setState(() => _saved = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(result);
  }

  /// Asked when leaving with unsaved changes.
  Future<void> _confirmDiscard() async {
    final palette = GlassPalette.of(context);
    final discard = await showGlassDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        icon: Icons.edit_off_rounded,
        iconColor: palette.soon,
        title: 'Discard changes?',
        message: 'What you typed in this form will be lost.',
        actions: [
          GlassButton(
            label: 'Keep editing',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          GlassButton(
            label: 'Discard',
            kind: GlassButtonKind.destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (discard == true && mounted) await _leave();
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      canPop: _saved || !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyS, control: true): _save,
          const SingleActivator(LogicalKeyboardKey.keyS, meta: true): _save,
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).maybePop(),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: LiquidBackground(
              child: Column(
                children: [
                  GlassTopBar(
                    leading: GlassIconButton(
                      icon: Icons.close_rounded,
                      label: 'Cancel',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    title: _isAdding ? 'New item' : 'Edit item',
                    trailing: GlassButton(
                      label: 'Save',
                      icon: Icons.check_rounded,
                      kind: GlassButtonKind.primary,
                      compact: true,
                      onPressed: _save,
                    ),
                  ),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _submitted
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          0,
                          Space.xs,
                          0,
                          Space.xxl + bottomInset,
                        ),
                        children: [
                          ContentWidth(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.md,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildBarcodeSection(),
                                  const SizedBox(height: Space.xl),
                                  _buildNameSection(),
                                  const SizedBox(height: Space.xl),
                                  _buildDateSection(),
                                  const SizedBox(height: Space.xl),
                                  _buildLocationSection(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarcodeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('Barcode', hint: 'Optional'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GlassTextField(
                controller: _barcodeController,
                hintText: 'e.g. 3017624010701',
                prefixIcon: Icons.qr_code_rounded,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.search,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: ItemValidators.barcode,
                forceErrorText: _barcodeError,
                onSubmitted: (_) => _lookUp(),
                onChanged: (_) => setState(() {
                  _barcodeError = null;
                  _lookupResult = null;
                }),
              ),
            ),
            const SizedBox(width: Space.xs),
            GlassButton(
              label: 'Look up',
              icon: Icons.search_rounded,
              kind: GlassButtonKind.primary,
              compact: true,
              isLoading: _lookingUp,
              onPressed: _lookUp,
            ),
          ],
        ),
        _LookupMessage(result: _lookupResult),
      ],
    );
  }

  Widget _buildNameSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel('Name', isRequired: true),
        GlassTextField(
          controller: _nameController,
          focusNode: _nameFocus,
          hintText: 'e.g. Milk',
          maxLength: ItemValidators.maxNameLength,
          textInputAction: TextInputAction.done,
          validator: ItemValidators.name,
          onChanged: (_) => setState(() {}), // updates the counter
        ),
      ],
    );
  }

  Widget _buildDateSection() {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final today = _today;

    return FormField<DateTime>(
      initialValue: _expiryDate,
      validator: (value) =>
          ItemValidators.expiryDate(value, today: today, isAdding: _isAdding),
      builder: (field) {
        final date = field.value;
        final days = date == null ? null : daysLeft(date, today);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionLabel('Expiry date', isRequired: true),
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.field),
                border: field.hasError
                    ? Border.all(color: palette.expired, width: 1.6)
                    : null,
              ),
              child: GlassPressable(
                radius: Radii.field,
                pressedScale: 0.98,
                semanticLabel: date == null
                    ? 'Choose an expiry date'
                    : 'Expiry date ${DateFormat.yMMMMEEEEd().format(date)}. '
                          'Change',
                onPressed: () => _pickDate(field),
                builder: (context, highlighted) => GlassSurface(
                  radius: Radii.field,
                  elevated: false,
                  highlighted: highlighted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.md,
                    vertical: Space.sm,
                  ),
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          color: palette.accent,
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                date == null
                                    ? 'Choose a date'
                                    : DateFormat('EEE, d MMM yyyy')
                                          .format(date),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: date == null
                                      ? palette.textTertiary
                                      : palette.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (days != null)
                                Text(
                                  expirySentence(days),
                                  style: textTheme.bodyMedium,
                                ),
                            ],
                          ),
                        ),
                        if (days != null)
                          StatusPill(status: statusForDaysLeft(days))
                        else
                          Icon(
                            Icons.chevron_right_rounded,
                            color: palette.textTertiary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            _QuickDates(
              today: today,
              selected: date,
              onPick: (picked) => _setDate(field, picked),
            ),
            FieldMessage(text: field.errorText),
          ],
        );
      },
    );
  }

  Widget _buildLocationSection() {
    final palette = GlassPalette.of(context);

    return FormField<StorageLocation>(
      initialValue: _location,
      validator: ItemValidators.location,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionLabel('Storage location', isRequired: true),
          GlassSegmentedControl<StorageLocation>(
            selected: field.value,
            hasError: field.hasError,
            onChanged: (location) {
              field.didChange(location);
              setState(() => _location = location);
            },
            segments: [
              for (final location in StorageLocation.values)
                GlassSegment(
                  value: location,
                  semanticLabel: location.label,
                  builder: (context, selected) => ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          location.icon,
                          size: 18,
                          color: selected
                              ? palette.accent
                              : palette.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            location.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? palette.textPrimary
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          FieldMessage(text: field.errorText),
        ],
      ),
    );
  }
}

/// Small label above each field, with "*" for required fields.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.isRequired = false, this.hint});

  final String text;
  final bool isRequired;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: palette.textSecondary,
    );

    return Padding(
      padding: const EdgeInsets.only(left: Space.xxs, bottom: Space.xs),
      child: Row(
        children: [
          Text(text.toUpperCase(), style: style),
          if (isRequired)
            Text(' *', style: style.copyWith(color: palette.expired)),
          const Spacer(),
          if (hint != null)
            Text(
              hint!,
              style: TextStyle(fontSize: 13, color: palette.textTertiary),
            ),
        ],
      ),
    );
  }
}

/// One-tap shortcuts next to the date picker: Today, +3 days, +1 week…
class _QuickDates extends StatelessWidget {
  const _QuickDates({
    required this.today,
    required this.selected,
    required this.onPick,
  });

  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onPick;

  static const _options = {
    'Today': 0,
    '+3 days': 3,
    '+1 week': 7,
    '+2 weeks': 14,
    '+1 month': 30,
  };

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);

    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final MapEntry(key: label, value: days) in _options.entries)
          Builder(
            builder: (context) {
              final date = DateTime(today.year, today.month, today.day + days);
              final isSelected = selected == date;
              return GlassPressable(
                pressedScale: 0.92,
                semanticLabel: 'Expiry date $label',
                selected: isSelected,
                onPressed: () => onPick(date),
                builder: (context, highlighted) => GlassSurface(
                  radius: Radii.pill,
                  elevated: false,
                  highlighted: highlighted,
                  tint: isSelected ? palette.accent : null,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 36,
                      minWidth: Layout.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? palette.onAccent
                                : palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// The answer of the barcode lookup, under the barcode field.
class _LookupMessage extends StatelessWidget {
  const _LookupMessage({required this.result});

  final LookupResult? result;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final message = switch (result) {
      LookupFound(:final productName) => (
        Icons.check_circle_rounded,
        palette.ok,
        'Found “$productName”. Name filled in.',
      ),
      LookupNotFound() => (
        Icons.search_off_rounded,
        palette.soon,
        'Product not found',
      ),
      LookupFailed() => (
        Icons.wifi_off_rounded,
        palette.expired,
        'No connection, try again',
      ),
      null => null,
    };

    return FieldMessage(
      text: message?.$3,
      icon: message?.$1 ?? Icons.info_rounded,
      color: message?.$2,
    );
  }
}
