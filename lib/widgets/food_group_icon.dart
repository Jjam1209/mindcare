import 'package:flutter/material.dart';

import '../data/mymindd_food_groups.dart';

/// Food-group photo from assets/mymindd/iconmind.
class FoodGroupIcon extends StatelessWidget {
  final MyMinddFoodGroup group;
  final double size;

  const FoodGroupIcon({
    super.key,
    required this.group,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: ColoredBox(
        color: Colors.white,
        child: Image.asset(
          group.iconAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => Icon(
            group.icon,
            size: size * 0.62,
            color: const Color(0xFF3085B0),
          ),
        ),
      ),
    );
  }
}
