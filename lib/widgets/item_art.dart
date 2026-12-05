import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';

/// A menu item's cut-out photo sitting on a soft contact shadow.
class ItemArt extends StatelessWidget {
  const ItemArt({super.key, required this.item, required this.size});

  final MenuItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: size * 0.03,
            child: Container(
              width: size * 0.6,
              height: size * 0.06,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.elliptical(size * 0.3, size * 0.03),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: size * 0.06,
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            bottom: size * 0.05,
            child: Image.asset(
              item.photo,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              // Shown only if a photo is missing.
              errorBuilder: (_, _, _) => Icon(
                item.category.icon,
                size: size * 0.5,
                color: AppColors.mocha,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
