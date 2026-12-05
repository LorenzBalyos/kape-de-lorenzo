import 'package:flutter/material.dart';

import '../data.dart';
import '../screens/cart_screen.dart';
import '../theme.dart';
import 'animations.dart';

/// Space to leave at the bottom of each tab so content clears the nav bar.
const double kNavSpace = 104;

/// "Nov 14, 2026 · 9:51 AM"
String friendlyDate(DateTime t) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '${months[t.month - 1]} ${t.day}, ${t.year} · $h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
}

/// Rounded pill button with a soft shadow.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onTap,
    required this.child,
    this.color = AppColors.espresso,
    this.height = 58,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// Small frosted circular icon button.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.dark = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.7),
        ),
        child: Icon(
          icon,
          size: 20,
          color: dark ? AppColors.cream : AppColors.espresso,
        ),
      ),
    );
  }
}

/// Bag icon with a bouncing item counter. Opens the bag when tapped.
class BagButton extends StatelessWidget {
  const BagButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) {
        final count = cart.count;
        return Pressable(
          onTap: () => Navigator.of(context)
              .push(SlideUpRoute(page: const CartScreen())),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 2,
                  top: 2,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 21,
                      color: AppColors.espresso,
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  top: -2,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: CurvedAnimation(
                        parent: animation,
                        curve: Curves.elasticOut,
                        reverseCurve: Curves.easeIn,
                      ),
                      child: child,
                    ),
                    child: count == 0
                        ? const SizedBox.shrink(key: ValueKey(0))
                        : Container(
                            key: ValueKey(count),
                            constraints: const BoxConstraints(minWidth: 22),
                            height: 22,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.caramel,
                              borderRadius: BorderRadius.circular(11),
                              border:
                                  Border.all(color: AppColors.cream, width: 2),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A price that smoothly counts up or down whenever it changes.
class AnimatedPrice extends StatelessWidget {
  const AnimatedPrice({super.key, required this.value, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(peso(v), style: style),
    );
  }
}
