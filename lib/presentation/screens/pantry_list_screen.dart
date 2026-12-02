import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/glass/glass_button.dart';
import '../../core/glass/glass_dialog.dart';
import '../../core/glass/glass_top_bar.dart';
import '../../core/glass/liquid_background.dart';
import '../../core/theme/glass_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/platform_insets.dart';
import '../../domain/expiry_status.dart';
import '../../domain/pantry_item.dart';
import '../pantry_controller.dart';
import '../widgets/empty_pantry.dart';
import '../widgets/entrance.dart';
import '../widgets/pantry_item_card.dart';
import '../widgets/rules_dialog.dart';
import '../widgets/status_filter_bar.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// Required feature 2 — the list screen (home).
class PantryListScreen extends StatefulWidget {
  const PantryListScreen({super.key});

  @override
  State<PantryListScreen> createState() => _PantryListScreenState();
}

class _PantryListScreenState extends State<PantryListScreen> {
  /// Null = show all statuses.
  ExpiryStatus? _filter;

  void _openAdd() => Navigator.of(context).push(ItemFormScreen.route());

  void _openDetail(PantryItem item) =>
      Navigator.of(context).push(ItemDetailScreen.route(item));

  void _showRules() => showGlassDialog<void>(
    context: context,
    builder: (_) => const RulesDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PantryController>();
    final items = controller.items; // already in Rule B order
    final visible = _filter == null
        ? items
        : items.where((item) => controller.statusOf(item) == _filter).toList();
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return CallbackShortcuts(
      // Desktop shortcut: Ctrl+N (Windows) / ⌘N (macOS) adds an item.
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _openAdd,
        const SingleActivator(LogicalKeyboardKey.keyN, meta: true): _openAdd,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          // A floating action button lets toasts slide in above it.
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: items.isEmpty
              ? null
              : GlassButton(
                  label: 'Add item',
                  icon: Icons.add_rounded,
                  kind: GlassButtonKind.primary,
                  onPressed: _openAdd,
                ),
          body: LiquidBackground(
            child: Stack(
              children: [
                BackdropGroup(
                  child: CustomScrollView(
                    slivers: [
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _LargeTitleHeader(
                          title: 'PocketPantry (${controller.count})',
                          topInset: topInset(context),
                          onInfo: _showRules,
                        ),
                      ),
                      if (items.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: EmptyPantry.pantry(onAdd: _openAdd),
                          ),
                        )
                      else ...[
                        SliverToBoxAdapter(
                          child: ContentWidth(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                Space.md,
                                Space.xxs,
                                Space.md,
                                Space.md,
                              ),
                              child: StatusFilterBar(
                                counts: controller.statusCounts,
                                total: controller.count,
                                selected: _filter,
                                onChanged: (value) =>
                                    setState(() => _filter = value),
                              ),
                            ),
                          ),
                        ),
                        if (visible.isEmpty)
                          SliverToBoxAdapter(
                            child: EmptyPantry(
                              icon: Icons.filter_list_rounded,
                              title: 'No ${_filter!.label} items',
                              message:
                                  'Nothing in your pantry has this status.',
                            ),
                          )
                        else
                          SliverList.builder(
                            itemCount: visible.length,
                            itemBuilder: (context, index) {
                              final item = visible[index];
                              return ContentWidth(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    Space.md,
                                    0,
                                    Space.md,
                                    Space.sm,
                                  ),
                                  child: Entrance(
                                    key: ValueKey(item.id),
                                    index: index,
                                    child: PantryItemCard(
                                      item: item,
                                      status: controller.statusOf(item),
                                      daysLeft: controller.daysLeftOf(item),
                                      onTap: () => _openDetail(item),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        // Room so the last row can scroll above the add button.
                        SliverToBoxAdapter(
                          child: SizedBox(height: 110 + bottomInset),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// iOS-style large title that turns into a small centred title on a glass
/// bar as the list scrolls under it.
class _LargeTitleHeader extends SliverPersistentHeaderDelegate {
  const _LargeTitleHeader({
    required this.title,
    required this.topInset,
    required this.onInfo,
  });

  final String title;
  final double topInset;
  final VoidCallback onInfo;

  static const double _barHeight = 56;
  static const double _largeTitleHeight = 52;

  @override
  double get minExtent => topInset + _barHeight;

  @override
  double get maxExtent => topInset + _barHeight + _largeTitleHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final palette = GlassPalette.of(context);
    final textTheme = Theme.of(context).textTheme;
    // 0 = fully expanded, 1 = collapsed.
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final barT = overlaps ? 1.0 : t;

    return Stack(
      fit: StackFit.expand,
      children: [
        // The glass bar fades in by growing its blur and tint.
        if (barT > 0)
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24 * barT, sigmaY: 24 * barT),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.glassTint.withValues(
                    alpha: palette.glassTintOpacity * 0.9 * barT,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: palette.hairline.withValues(
                        alpha: palette.hairline.a * barT,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ContentWidth(
          child: Stack(
            children: [
              // Large title, fades out as it scrolls away.
              Positioned(
                left: Space.lg,
                right: Space.lg,
                bottom: Space.xs,
                child: Opacity(
                  opacity: (1 - t * 1.6).clamp(0.0, 1.0),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.displaySmall,
                    ),
                  ),
                ),
              ),
              // Small title, fades in once the large one is mostly gone.
              if (t > 0.6)
                Positioned(
                  top: topInset,
                  height: _barHeight,
                  left: 64,
                  right: 64,
                  child: Center(
                    child: Opacity(
                      opacity: ((t - 0.6) / 0.4).clamp(0.0, 1.0),
                      child: ExcludeSemantics(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: topInset + 6,
                right: Space.md,
                child: GlassIconButton(
                  icon: Icons.info_outline_rounded,
                  label: 'My rules',
                  onPressed: onInfo,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool shouldRebuild(_LargeTitleHeader old) =>
      old.title != title || old.topInset != topInset || old.onInfo != onInfo;
}
