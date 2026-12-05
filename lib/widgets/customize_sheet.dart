import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import 'animations.dart';
import 'common.dart';

/// Sheet for adjusting a drink: ice, sugar, milk, espresso shots, syrup and
/// whipped cream. Only options that make sense for the drink are shown.
/// Returns the new customization, or null if dismissed.
Future<Customization?> showCustomizeSheet(
  BuildContext context,
  MenuItem item,
  Customization current,
) {
  return showModalBottomSheet<Customization>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.espresso.withValues(alpha: 0.4),
    isScrollControlled: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 550),
      reverseDuration: Duration(milliseconds: 350),
    ),
    builder: (_) => _CustomizeSheet(item: item, initial: current),
  );
}

class _CustomizeSheet extends StatefulWidget {
  const _CustomizeSheet({required this.item, required this.initial});
  final MenuItem item;
  final Customization initial;

  @override
  State<_CustomizeSheet> createState() => _CustomizeSheetState();
}

class _CustomizeSheetState extends State<_CustomizeSheet> {
  late Customization _c = widget.initial;

  void _set(Customization c) {
    HapticFeedback.selectionClick();
    setState(() => _c = c);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    var delay = 120;
    Widget staggered(Widget child) {
      delay += 70;
      return FadeSlideIn(
        delay: Duration(milliseconds: delay),
        offset: const Offset(0, 0.25),
        child: child,
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Customize', style: serif(28)),
                          Text(
                            item.name,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _c.isDefault
                          ? null
                          : () => _set(const Customization()),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.isCold)
                        staggered(_group(
                          'Ice level',
                          null,
                          [
                            for (final v in IceLevel.values)
                              _Choice(
                                label: v.label,
                                selected: _c.ice == v,
                                onTap: () => _set(_c.copyWith(ice: v)),
                              ),
                          ],
                        )),
                      staggered(_group(
                        'Sugar level',
                        null,
                        [
                          for (final v in Sugar.values)
                            _Choice(
                              label: v.label,
                              selected: _c.sugar == v,
                              onTap: () => _set(_c.copyWith(sugar: v)),
                            ),
                        ],
                      )),
                      if (item.hasMilk)
                        staggered(_group(
                          'Milk',
                          null,
                          [
                            for (final v in MilkType.values)
                              _Choice(
                                label: v.label,
                                extra: v.price,
                                selected: _c.milk == v,
                                onTap: () => _set(_c.copyWith(milk: v)),
                              ),
                          ],
                        )),
                      if (item.isCoffee) staggered(_shots()),
                      staggered(_group(
                        'Syrup',
                        '+${peso(Syrup.vanilla.price)}',
                        [
                          for (final v in Syrup.values)
                            _Choice(
                              label: v.label,
                              selected: _c.syrup == v,
                              onTap: () => _set(_c.copyWith(syrup: v)),
                            ),
                        ],
                      )),
                      staggered(_group(
                        'Toppings',
                        null,
                        [
                          _Choice(
                            label: 'Whipped cream',
                            extra: kWhipPrice,
                            icon: _c.whip ? Icons.check_rounded : Icons.add_rounded,
                            selected: _c.whip,
                            onTap: () => _set(_c.copyWith(whip: !_c.whip)),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PrimaryButton(
                  key: const Key('customize_done'),
                  onTap: () => Navigator.of(context).pop(_c),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _c.price > 0 ? 'Done · +${peso(_c.price)}' : 'Done',
                      key: ValueKey(_c.price),
                      style: const TextStyle(
                        color: AppColors.cream,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(String title, String? note, List<Widget> choices) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.espresso,
                  fontSize: 15,
                ),
              ),
              if (note != null) ...[
                const SizedBox(width: 6),
                Text(note,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: choices),
        ],
      ),
    );
  }

  Widget _shots() {
    Widget button(IconData icon, VoidCallback? onTap, String key) => Pressable(
          key: Key(key),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onTap == null ? AppColors.latte : AppColors.espresso,
            ),
            child: Icon(icon,
                size: 18,
                color: onTap == null ? AppColors.muted : AppColors.cream),
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Extra espresso shot',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.espresso,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '+${peso(kShotPrice)} each · up to $kMaxShots',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          button(
            Icons.remove_rounded,
            _c.shots > 0 ? () => _set(_c.copyWith(shots: _c.shots - 1)) : null,
            'shot_minus',
          ),
          SizedBox(
            width: 34,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: Text(
                  '${_c.shots}',
                  key: ValueKey(_c.shots),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: AppColors.espresso,
                  ),
                ),
              ),
            ),
          ),
          button(
            Icons.add_rounded,
            _c.shots < kMaxShots
                ? () => _set(_c.copyWith(shots: _c.shots + 1))
                : null,
            'shot_plus',
          ),
        ],
      ),
    );
  }
}

/// A selectable pill.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.extra = 0,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int extra;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      key: Key('choice_$label'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.espresso : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.espresso : AppColors.sand,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 16,
                  color: selected ? AppColors.caramel : AppColors.mocha),
              const SizedBox(width: 6),
            ],
            SmoothTextStyle(
              duration: const Duration(milliseconds: 280),
              style: TextStyle(
                color: selected ? AppColors.cream : AppColors.espresso,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              child: Text(label),
            ),
            if (extra > 0) ...[
              const SizedBox(width: 6),
              Text(
                '+${peso(extra)}',
                style: TextStyle(
                  color: selected ? AppColors.caramel : AppColors.muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
