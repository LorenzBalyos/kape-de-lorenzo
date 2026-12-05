import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/menu_card.dart';
import 'shell_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final items = store.favorites;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabHeader(
                  title: 'Favorites',
                  subtitle: items.isEmpty
                      ? 'Your go-to drinks and treats'
                      : '${items.length} saved ${items.length == 1 ? 'item' : 'items'}',
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: items.isEmpty
                        ? EmptyState(
                            key: const ValueKey('empty'),
                            icon: Icons.favorite_border_rounded,
                            title: 'No favorites yet',
                            message:
                                'Tap the ♡ on any drink or treat\nto save it here.',
                            onBrowse: () => MainShell.of(context)?.goTo(0),
                          )
                        : GridView.builder(
                            key: const ValueKey('grid'),
                            padding: const EdgeInsets.fromLTRB(
                                20, 8, 20, kNavSpace),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.74,
                            ),
                            itemCount: items.length,
                            itemBuilder: (_, i) => FadeSlideIn(
                              delay: Duration(milliseconds: 60 * (i % 8)),
                              offset: const Offset(0, 0.25),
                              child: MenuCard(item: items[i]),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Big serif title used at the top of each tab.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      offset: const Offset(0, -0.3),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 20, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: serif(32)),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      subtitle,
                      key: ValueKey(subtitle),
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
            const BagButton(),
          ],
        ),
      ),
    );
  }
}

/// Friendly empty screen with a gently floating icon.
class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onBrowse,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onBrowse;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: kNavSpace),
      child: Center(
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _float,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, -8 * Curves.easeInOut.transform(_float.value)),
                  child: child,
                ),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.latte.withValues(alpha: 0.8),
                  ),
                  child: Icon(widget.icon, size: 42, color: AppColors.mocha),
                ),
              ),
              const SizedBox(height: 20),
              Text(widget.title, style: serif(24)),
              const SizedBox(height: 8),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5),
              ),
              if (widget.onBrowse != null) ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: 190,
                  child: PrimaryButton(
                    onTap: widget.onBrowse,
                    height: 50,
                    child: const Text(
                      'Browse menu',
                      style: TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
