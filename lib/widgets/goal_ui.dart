import 'package:flutter/material.dart';

/// Shared look for SMART Goal screens — calm, readable, elderly-friendly.
class GoalUi {
  static const Color brand = Color(0xFF3085B0);
  static const Color accent = Color(0xFF3AA48F);
  static const Color ink = Color(0xFF1A3A4A);
  static const Color muted = Color(0xFF5A6F7C);
  static const Color bg = Color(0xFFF4F8FA);
  static const Color card = Colors.white;

  static TextStyle get title => const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: ink,
        height: 1.25,
        letterSpacing: -0.2,
      );

  static TextStyle get section => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: ink,
        height: 1.3,
      );

  static TextStyle get body => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: muted,
        height: 1.4,
      );

  static TextStyle get bodyStrong => const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: ink,
        height: 1.35,
      );

  static TextStyle get label => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: muted,
        height: 1.3,
      );

  static TextStyle get button => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.1,
      );

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: brand.withValues(alpha: 0.07),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static BoxDecoration cardBox({Color? border}) => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: border ?? const Color(0xFFE6EEF2),
          width: 1,
        ),
        boxShadow: softShadow,
      );

  static Widget stepTransition({
    required Animation<double> animation,
    required Widget child,
    required bool forward,
  }) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final offset = Tween<Offset>(
      begin: Offset(forward ? 0.06 : -0.06, 0),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: offset,
        child: child,
      ),
    );
  }
}
