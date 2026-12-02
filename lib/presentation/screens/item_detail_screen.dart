import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/glass/glass_button.dart';
import '../../core/glass/glass_dialog.dart';
import '../../core/glass/glass_surface.dart';
import '../../core/glass/glass_toast.dart';
import '../../core/glass/glass_top_bar.dart';
import '../../core/glass/liquid_background.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';
import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/freshness_ring.dart';
import '../widgets/pantry_item_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/status_style.dart';
import 'item_form_screen.dart';

/// Required feature 5 — the detail screen: all fields, Edit and Delete.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.item});

  /// The item as it was when the screen opened.
  final PantryItem item;

  static Route<void> route(PantryItem item) =>
      CupertinoPageRoute(builder: (_) => ItemDetailScreen(item: item));

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  /// Last known version. Updated after an edit; kept after a delete so the
  /// screen still shows the item while it slides away.
  late PantryItem _item = widget.item;

  void _edit() =>
      Navigator.of(context).push(ItemFormScreen.route(initial: _item));

  Future<void> _confirmDelete() async {
    final palette = GlassPalette.of(context);
    final item = _item;

    final confirmed = await showGlassDialog<bool>(
      context: context,
      builder: (dialogContext) => GlassAlertDialog(
        icon: Icons.delete_outline_rounded,
        iconColor: palette.expired,
        title: 'Delete ${item.name}?',
        message: 'It will be removed from your pantry.',
        actions: [
          GlassButton(
            label: 'Cancel',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          GlassButton(
            label: 'Delete',
            kind: GlassButtonKind.destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    // Cancel, Esc or a tap outside the dialog: nothing is removed.
    if (confirmed != true || !mounted) return;

    final controller = context.read<PantryController>();
    await controller.delete(item.id);
    if (!mounted) return;

    HapticFeedback.mediumImpact();
    showGlassToast(
      context,
      message: '${item.name} deleted',
      icon: Icons.delete_outline_rounded,
      iconColor: palette.textSecondary,
      actionLabel: 'Undo',
      onAction: () => controller.add(item),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    _item = controller.findById(_item.id) ?? _item;
    final item = _item;

    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    final status = controller.statusOf(item);
    final days = controller.daysLeftOf(item);
    final statusColor = status.color(palette);
    final dateFormat = DateFormat('EEE, d MMM yyyy');
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: LiquidBackground(
        highlight: statusColor,
        child: Column(
          children: [
            GlassTopBar(
              leading: GlassIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                label: 'Back',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: Space.xxl + bottomInset),
                child: ContentWidth(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Hero(
                            tag: PantryItemCard.heroTag(item),
                            child: FreshnessRing(
                              daysLeft: days,
                              status: status,
                              size: 116,
                            ),
                          ),
                        ),
                        const SizedBox(height: Space.md),
                        Semantics(
                          header: true,
                          child: Text(
                            item.name,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: Space.xs,
                          runSpacing: Space.xxs,
                          children: [
                            StatusPill(status: status),
                            Text(
                              expirySentence(days),
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: Space.xl),
                        GlassSurface(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.md,
                            vertical: Space.xxs,
                          ),
                          child: Column(
                            children: [
                              _InfoRow(
                                icon: Icons.event_rounded,
                                label: 'Expiry date',
                                value: dateFormat.format(item.expiryDate),
                              ),
                              _InfoRow(
                                icon: Icons.hourglass_bottom_rounded,
                                label: 'Days left',
                                value: daysLeftText(days),
                              ),
                              _InfoRow(
                                icon: status.icon,
                                iconColor: statusColor,
                                label: 'Status',
                                value: status.label,
                                valueColor: statusColor,
                              ),
                              _InfoRow(
                                icon: item.location.icon,
                                label: 'Storage location',
                                value: item.location.label,
                              ),
                              _InfoRow(
                                icon: Icons.qr_code_rounded,
                                label: 'Barcode',
                                value: item.barcode ?? 'None',
                              ),
                              _InfoRow(
                                icon: Icons.history_rounded,
                                label: 'Added on',
                                value: dateFormat.format(item.createdAt),
                                showDivider: false,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: Space.xl),
                        Row(
                          children: [
                            Expanded(
                              child: GlassButton(
                                label: 'Edit',
                                icon: Icons.edit_rounded,
                                kind: GlassButtonKind.primary,
                                expand: true,
                                onPressed: _edit,
                              ),
                            ),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: GlassButton(
                                label: 'Delete',
                                icon: Icons.delete_outline_rounded,
                                kind: GlassButtonKind.destructive,
                                expand: true,
                                onPressed: _confirmDelete,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One "label … value" line of the detail card.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.valueColor,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;
  final Color? valueColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: palette.hairline))
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Icon(icon, size: 20, color: iconColor ?? palette.textSecondary),
              const SizedBox(width: Space.sm),
              Text(label, style: textTheme.bodyMedium),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? palette.textPrimary,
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
