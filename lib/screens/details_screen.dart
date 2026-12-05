import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets/animations.dart';
import '../widgets/common.dart';
import '../widgets/item_art.dart';
import '../widgets/customize_sheet.dart';
import '../widgets/treats_sheet.dart';
import '../widgets/menu_card.dart' show FavoriteButton;

class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key, required this.item});
  final MenuItem item;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  CupSize _size = CupSize.medium;
  Customization _custom = const Customization();
  int _qty = 1;
  bool _added = false;

  MenuItem get item => widget.item;

  int get _unitPrice => item.isDrink
      ? item.price + _size.extra + _custom.price
      : item.price;
  int get _total => _unitPrice * _qty;

  Future<void> _addToBag() async {
    if (_added) return;
    HapticFeedback.mediumImpact();
    cart.add(item, item.isDrink ? _size : null, _qty, custom: _custom);
    setState(() => _added = true);

    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    if (item.isDrink) {
      await showTreatsSheet(context, item);
      if (!mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.cream,
                Color.lerp(AppColors.cream, item.accent, 0.75)!,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth, h = c.maxHeight;
                final photo = math.min(h * 0.5, w * 0.95);
                return Stack(
                  children: [
                    // Big photo bleeding off the right edge.
                    Positioned(
                      right: -photo * 0.2,
                      top: h * 0.27,
                      child: AnimatedScale(
                        scale: item.isDrink ? _size.scale : 1,
                        alignment: Alignment.bottomCenter,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutBack,
                        child: Hero(
                          tag: item.heroTag,
                          child: ItemArt(item: item, size: photo),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _topBar(),
                        _text(w),
                        const Spacer(),
                        _priceBlock(),
                        const SizedBox(height: 14),
                        if (item.isDrink) ...[
                          _sizes(),
                          const SizedBox(height: 18),
                          _customizeButton(),
                        ] else
                          _freshBadge(),
                        const SizedBox(height: 18),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 650),
                          offset: const Offset(0, 0.6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Row(
                              children: [
                                _stepper(),
                                const SizedBox(width: 12),
                                Expanded(child: _addButton()),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).pop(),
          ),
          const Spacer(),
          FavoriteButton(item: item),
          const SizedBox(width: 10),
          const BagButton(),
        ],
      ),
    );
  }

  Widget _text(double w) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            offset: const Offset(-0.15, 0),
            child: SizedBox(
              width: w * 0.7,
              child: Text(item.name, style: serif(34)),
            ),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
            delay: const Duration(milliseconds: 260),
            offset: const Offset(-0.15, 0),
            child: SizedBox(
              width: w * 0.62,
              child: Text(
                item.description,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceBlock() {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 350),
      offset: const Offset(-0.3, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedPrice(value: _total, style: serif(34)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  item.isDrink
                      ? Icons.local_cafe_outlined
                      : Icons.bakery_dining_outlined,
                  size: 18,
                  color: AppColors.mocha,
                ),
                const SizedBox(width: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    item.isDrink ? '${_size.title} · ${_size.oz}' : 'Per piece',
                    key: ValueKey(_size),
                    style: const TextStyle(
                      color: AppColors.mocha,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sizes() {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 450),
      offset: const Offset(-0.3, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: CupSize.values.map((s) {
            final selected = s == _size;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Pressable(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _size = s);
                },
                child: AnimatedContainer(
                  key: Key('size_${s.label}'),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.espresso
                        : Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.espresso : AppColors.sand,
                      width: 1.4,
                    ),
                  ),
                  child: SmoothTextStyle(
                    duration: const Duration(milliseconds: 320),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.cream : AppColors.espresso,
                    ),
                    child: Text(s.label),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _openCustomize() async {
    HapticFeedback.selectionClick();
    final result = await showCustomizeSheet(context, item, _custom);
    if (result != null && mounted) setState(() => _custom = result);
  }

  /// Button that opens the customize sheet and shows what was changed.
  Widget _customizeButton() {
    final labels = _custom.labels;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 550),
      offset: const Offset(-0.3, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Pressable(
          key: const Key('customize'),
          onTap: _openCustomize,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: labels.isEmpty ? Colors.transparent : AppColors.caramel,
                width: 1.4,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.tune_rounded, size: 20, color: AppColors.mocha),
                const SizedBox(width: 10),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      labels.isEmpty
                          ? 'Customize · ice, sugar, milk, shots, syrup'
                          : labels.join(' · '),
                      key: ValueKey(labels.join()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: labels.isEmpty
                            ? AppColors.muted
                            : AppColors.espresso,
                        fontWeight:
                            labels.isEmpty ? FontWeight.w500 : FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                if (_custom.price > 0)
                  Text(
                    '+${peso(_custom.price)}',
                    style: const TextStyle(
                      color: AppColors.caramel,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _freshBadge() {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 450),
      offset: const Offset(-0.3, 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wb_sunny_outlined,
                  size: 16, color: AppColors.caramel),
              const SizedBox(width: 6),
              Text(
                'Baked fresh this morning · ${item.kcal} kcal',
                style: const TextStyle(
                  color: AppColors.espresso,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepper() {
    Widget button(IconData icon, VoidCallback? onTap) => Pressable(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: onTap == null
                  ? AppColors.muted.withValues(alpha: 0.4)
                  : AppColors.espresso,
            ),
          ),
        );

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(29),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove_rounded,
              _qty > 1 ? () => setState(() => _qty--) : null),
          SizedBox(
            width: 26,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, a) => ScaleTransition(
                  scale: a,
                  child: FadeTransition(opacity: a, child: child),
                ),
                child: Text(
                  '$_qty',
                  key: ValueKey(_qty),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.espresso,
                  ),
                ),
              ),
            ),
          ),
          button(Icons.add_rounded, () => setState(() => _qty++)),
        ],
      ),
    );
  }

  Widget _addButton() {
    return PrimaryButton(
      key: const Key('add_to_bag'),
      onTap: _addToBag,
      color: _added ? AppColors.caramel : AppColors.espresso,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.7, end: 1.0).animate(a),
            child: child,
          ),
        ),
        child: _added
            ? const Row(
                key: ValueKey('added'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Added!',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              )
            : const Row(
                key: ValueKey('add'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      'Add to cart',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.cream,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.keyboard_double_arrow_right_rounded,
                      color: AppColors.cream, size: 20),
                ],
              ),
      ),
    );
  }
}
