import 'package:flutter/material.dart';

import 'goal_ui.dart';

/// Empty slot for material that is added later.
class FillLaterBox extends StatelessWidget {
  final String label;
  final double height;
  final IconData icon;

  const FillLaterBox({
    super.key,
    required this.label,
    this.height = 120,
    this.icon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB7C9D4),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: GoalUi.brand, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: GoalUi.ink,
            ),
          ),
        ],
      ),
    );
  }
}
