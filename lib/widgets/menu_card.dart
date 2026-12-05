import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../screens/details_screen.dart';
import '../store.dart';
import '../theme.dart';
import 'animations.dart';
import 'item_art.dart';

/// Photo card used in the Menu grid and on Favorites.
class MenuCard extends StatelessWidget {
  const MenuCard({super.key, required this.item});
  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      key: Key('menu_${item.name}'),
      onTap: () => Navigator.of(context)
          .push(FadeScaleRoute(page: DetailsScreen(item: item))),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: item.accent.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (_, c) => Center(
                        child: Hero(
                          tag: item.heroTag,
                          child: ItemArt(
                            item: item,
                            size: c.biggest.shortestSide * 0.95,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(item: item, size: 34),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.espresso,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  peso(item.price),
                  style: const TextStyle(
                    color: AppColors.caramel,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.category.label,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Heart that pops when toggled.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.item, this.size = 46});
  final MenuItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final fav = store.isFavorite(item);
        return Pressable(
          key: Key('fav_${item.name}'),
          onTap: () {
            HapticFeedback.lightImpact();
            store.toggleFavorite(item);
          },
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.8),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (child, a) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: a,
                  curve: Curves.elasticOut,
                  reverseCurve: Curves.easeIn,
                ),
                child: child,
              ),
              child: Icon(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(fav),
                size: size * 0.46,
                color: fav ? const Color(0xFFE0555F) : AppColors.espresso,
              ),
            ),
          ),
        );
      },
    );
  }
}

