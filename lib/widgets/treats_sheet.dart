import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import 'animations.dart';
import 'item_art.dart';

/// "Would you like to add some sweet treats?" upsell shown after adding a drink.
Future<void> showTreatsSheet(BuildContext context, MenuItem drink) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.espresso.withValues(alpha: 0.4),
    isScrollControlled: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 700),
      reverseDuration: Duration(milliseconds: 400),
    ),
    builder: (_) => _TreatsSheet(drink: drink),
  );
}

class _TreatsSheet extends StatefulWidget {
  const _TreatsSheet({required this.drink});
  final MenuItem drink;

  @override
  State<_TreatsSheet> createState() => _TreatsSheetState();
}

class _TreatsSheetState extends State<_TreatsSheet> {
  final _controller = PageController(viewportFraction: 0.62);
  final _treats = menu
      .where(
        (m) =>
            m.category == Category.pastries || m.category == Category.desserts,
      )
      .toList();
  final Set<MenuItem> _added = {};
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(
      () => setState(() => _page = _controller.page ?? 0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add(MenuItem treat) {
    HapticFeedback.lightImpact();
    cart.add(treat, null, 1);
    setState(() => _added.add(treat));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final current = _treats[_page.round().clamp(0, _treats.length - 1)];

    return Container(
      height: size.height * 0.84,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.cream,
            Color.lerp(AppColors.cream, current.accent, 0.6)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ConstrainedBox(
              // Grows with the text, so long names never push the button out.
              constraints: BoxConstraints(minHeight: size.height * 0.28),
              child: Stack(
                children: [
                  // The drink they just ordered, peeking in from the left.
                  Positioned(
                    left: -size.width * 0.16,
                    bottom: 0,
                    child: FadeSlideIn(
                      offset: const Offset(-0.4, 0),
                      duration: const Duration(milliseconds: 900),
                      child: ItemArt(
                        item: widget.drink,
                        size: size.height * 0.27,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(size.width * 0.38, 18, 24, 12),
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 200),
                      offset: const Offset(0.3, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.drink.name,
                            textAlign: TextAlign.right,
                            style: serif(26),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Would you like to add\nsome sweet treats?',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Pressable(
                            onTap: () => Navigator.of(context).pop(),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: _added.isEmpty
                                    ? AppColors.espresso
                                    : AppColors.caramel,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Text(
                                  _added.isEmpty
                                      ? 'No, thanks!'
                                      : 'Done (${_added.length})',
                                  key: ValueKey(_added.length),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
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
            const SizedBox(height: 8),
            // Name + price of the centred treat.
            SizedBox(
              height: 74,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                ),
                child: Column(
                  key: ValueKey(current.name),
                  children: [
                    Text(peso(current.price), style: serif(26)),
                    const SizedBox(height: 4),
                    Text(
                      current.name,
                      style: const TextStyle(
                        color: AppColors.espresso,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 350),
                offset: const Offset(0.4, 0),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final art = math.min(c.maxHeight * 0.85, c.maxWidth * 0.55);
                    final page = _page.round();
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        PageView.builder(
                          controller: _controller,
                          itemCount: _treats.length,
                          onPageChanged: (_) => HapticFeedback.selectionClick(),
                          itemBuilder: (_, i) {
                            final treat = _treats[i];
                            final distance = (_page - i).abs().clamp(0.0, 1.0);
                            return Center(
                              child: Opacity(
                                opacity: 1 - distance * 0.5,
                                child: Transform.scale(
                                  scale: 1 - distance * 0.3,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      ItemArt(item: treat, size: art),
                                      Positioned(
                                        right: 0,
                                        top: art * 0.15,
                                        child: _addButton(treat),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        // Previous / next buttons.
                        Positioned(
                          left: 14,
                          child: _arrow(
                            Icons.chevron_left_rounded,
                            page > 0 ? () => _go(page - 1) : null,
                            'treat_prev',
                          ),
                        ),
                        Positioned(
                          right: 14,
                          child: _arrow(
                            Icons.chevron_right_rounded,
                            page < _treats.length - 1
                                ? () => _go(page + 1)
                                : null,
                            'treat_next',
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _go(int page) {
    HapticFeedback.selectionClick();
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _arrow(IconData icon, VoidCallback? onTap, String key) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: onTap == null ? 0.3 : 1,
      child: Pressable(
        key: Key(key),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.espresso.withValues(alpha: 0.85),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: AppColors.cream, size: 28),
        ),
      ),
    );
  }

  Widget _addButton(MenuItem treat) {
    final added = _added.contains(treat);
    return Pressable(
      key: Key('add_treat_${treat.name}'),
      onTap: added ? null : () => _add(treat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: added ? AppColors.caramel : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, a) => RotationTransition(
            turns: Tween(begin: 0.6, end: 1.0).animate(a),
            child: ScaleTransition(scale: a, child: child),
          ),
          child: Icon(
            added ? Icons.check_rounded : Icons.add_rounded,
            key: ValueKey(added),
            color: added ? Colors.white : AppColors.espresso,
            size: 24,
          ),
        ),
      ),
    );
  }
}
