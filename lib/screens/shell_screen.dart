import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store.dart';
import '../theme.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';

class _Tab {
  const _Tab(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const _tabs = [
  _Tab('Home', Icons.home_outlined, Icons.home_rounded),
  _Tab('Menu', Icons.menu_book_outlined, Icons.menu_book_rounded),
  _Tab('Favorites', Icons.favorite_border_rounded, Icons.favorite_rounded),
  _Tab('Orders', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
];

/// The main screen: four tabs with a floating, animated bottom bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = 0});
  final int initialTab;

  /// Lets any tab switch to another tab, e.g. "Browse menu" → Home.
  static MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late int _index = widget.initialTab;

  void goTo(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomeScreen(),
      MenuScreen(),
      FavoritesScreen(),
      OrdersScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          for (var i = 0; i < pages.length; i++)
            _TabPage(active: i == _index, child: pages[i]),
          Positioned(
            left: 16,
            right: 16,
            bottom: 12 + MediaQuery.paddingOf(context).bottom,
            child: ListenableBuilder(
              listenable: store,
              builder: (_, _) => _NavBar(index: _index, onTap: goTo),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps every tab alive but only shows (and animates) the active one.
class _TabPage extends StatelessWidget {
  const _TabPage({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Note: the fade/slide animations must sit OUTSIDE TickerMode,
    // otherwise a tab you leave freezes mid-fade and stays on top.
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: !active,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          child: AnimatedSlide(
            offset: active ? Offset.zero : const Offset(0, 0.025),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            child: AnimatedScale(
              scale: active ? 1 : 0.985,
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              // Pause animations of hidden tabs, and only let the
              // visible tab run Hero animations.
              child: TickerMode(
                enabled: active,
                child: HeroMode(enabled: active, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.espresso,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: AppColors.espresso.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            // Flexible lets the selected label shrink instead of overflowing.
            Flexible(
              flex: i == index ? 5 : 2,
              child: _NavItem(
                tab: _tabs[i],
                selected: i == index,
                badge: i == 3 ? store.orders.length : 0,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final _Tab tab;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final pill = AnimatedContainer(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      height: 48,
      padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.caramel : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, a) => ScaleTransition(
              scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
              child: child,
            ),
            child: Icon(
              selected ? tab.activeIcon : tab.icon,
              key: ValueKey(selected),
              size: 23,
              color: selected
                  ? Colors.white
                  : AppColors.cream.withValues(alpha: 0.6),
            ),
          ),
          // The label slides open only on the selected tab.
          Flexible(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              child: selected
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      key: Key('tab_${tab.label}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          pill,
          // Order count floats on the icon, so it never takes extra width.
          if (badge > 0 && !selected)
            Positioned(
              top: 4,
              right: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.caramel,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.espresso, width: 1.5),
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
