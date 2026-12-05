import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';
import '../widgets/menu_card.dart';

/// The full menu as a 2-column photo grid, grouped by category.
/// Category chips at the top glide to each section and follow the scroll.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _scroll = ScrollController();
  final _viewportKey = GlobalKey();
  final _sectionKeys = {for (final c in Category.values) c: GlobalKey()};
  Category _active = Category.values.first;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateActive);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Highlights the chip of the section currently at the top.
  void _updateActive() {
    final viewport = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null) return;
    final top = viewport.localToGlobal(Offset.zero).dy;
    var active = Category.values.first;
    for (final c in Category.values) {
      final box = _sectionKeys[c]!.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy - top <= 80) {
        active = c;
      }
    }
    if (active != _active) setState(() => _active = active);
  }

  void _jumpTo(Category c) {
    HapticFeedback.selectionClick();
    final ctx = _sectionKeys[c]!.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            FadeSlideIn(
              offset: const Offset(0, -0.3),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                child: Row(
                  children: [
                    const LogoMark(size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Our Menu', style: serif(32)),
                          Text(
                            '${menu.length} handcrafted drinks & treats',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    const BagButton(),
                  ],
                ),
              ),
            ),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              offset: const Offset(0.3, 0),
              child: _chips(),
            ),
            Expanded(
              child: SingleChildScrollView(
                key: _viewportKey,
                controller: _scroll,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, kNavSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final c in Category.values) _section(c),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// All categories visible at once in a 3 × 2 grid, so nothing needs
  /// scrolling.
  Widget _chips() {
    const values = Category.values;
    Widget chip(Category c) {
      final selected = c == _active;
      return Expanded(
        child: Pressable(
          key: Key('chip_${c.name}'),
          onTap: () => _jumpTo(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.espresso
                  : Colors.white.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(20),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(c.icon,
                      size: 16,
                      color: selected ? AppColors.caramel : AppColors.muted),
                  const SizedBox(width: 5),
                  SmoothTextStyle(
                    duration: const Duration(milliseconds: 380),
                    style: TextStyle(
                      color: selected ? AppColors.cream : AppColors.espresso,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    child: Text(c.label),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget row(Iterable<Category> cats) => Row(
          children: [
            for (final (i, c) in cats.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              chip(c),
            ],
          ],
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Column(
        children: [
          row(values.take(3)),
          const SizedBox(height: 8),
          row(values.skip(3)),
        ],
      ),
    );
  }

  Widget _section(Category c) {
    final items = menu.where((m) => m.category == c).toList();
    return Column(
      key: _sectionKeys[c],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 18, 2, 12),
          child: Row(
            children: [
              Text(c.label, style: serif(24)),
              const SizedBox(width: 8),
              Text(
                '${items.length}',
                style: const TextStyle(
                  color: AppColors.caramel,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1.2,
                  color: AppColors.sand.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.74,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) => MenuCard(item: items[i]),
        ),
      ],
    );
  }
}
