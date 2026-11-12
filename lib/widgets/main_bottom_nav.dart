import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bottom nav indices: 0 Home · 1 Smart Goal · 2 Track (center) · 3 Progress · 4 Profile
class MainBottomNav extends StatelessWidget {
  final int currentIndex;

  const MainBottomNav({super.key, required this.currentIndex});

  /// Height of the bar itself, taller on a narrow phone or a large text size
  /// so the five labels do not collide.
  static double barHeight(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final text = MediaQuery.textScalerOf(context).scale(1);
    final base = width < 360 ? 86.0 : 76.0;
    return (base + (text - 1) * 16).clamp(72.0, 112.0);
  }

  /// How much empty space a scrolling page needs so the bar does not cover it.
  static double clearance(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    return barHeight(context) + 16 + inset + 20;
  }

  static const Color _brand = Color(0xFF3085B0);

  static const List<String> _routes = [
    '/home',
    '/goal-setting',
    '/track',
    '/progress',
    '/profile',
  ];

  void _onSelect(BuildContext context, int index) {
    if (index == currentIndex) return;
    final target = _routes[index];
    final current = ModalRoute.of(context)?.settings.name;
    if (current == target) return;
    HapticFeedback.selectionClick();
    Navigator.pushReplacementNamed(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final barHeight = MainBottomNav.barHeight(context);
    final side = width < 360 ? 8.0 : 12.0;
    final radius = barHeight / 2;

    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 8 + bottomInset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: _brand.withValues(alpha: 0.2),
              blurRadius: 28,
              offset: const Offset(0, 12),
              spreadRadius: -6,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final segment = w / 5;
              const pad = 4.0;

              return SizedBox(
                height: barHeight,
                width: w,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    const Positioned.fill(child: _NavBarBase()),
                    _SlidingPill(
                      index: currentIndex,
                      segment: segment,
                      pad: pad,
                      barHeight: barHeight,
                    ),
                    Row(
                      children: [
                        _NavItem(
                          icon: Icons.home_rounded,
                          label: 'Home',
                          selected: currentIndex == 0,
                          onTap: () => _onSelect(context, 0),
                        ),
                        _NavItem(
                          icon: Icons.flag_rounded,
                          label: 'Smart Goal',
                          selected: currentIndex == 1,
                          onTap: () => _onSelect(context, 1),
                        ),
                        _NavItem(
                          icon: Icons.track_changes_rounded,
                          label: 'Track',
                          selected: currentIndex == 2,
                          onTap: () => _onSelect(context, 2),
                        ),
                        _NavItem(
                          icon: Icons.bar_chart_rounded,
                          label: 'Progress',
                          selected: currentIndex == 3,
                          onTap: () => _onSelect(context, 3),
                        ),
                        _NavItem(
                          icon: Icons.person_rounded,
                          label: 'Profile',
                          selected: currentIndex == 4,
                          onTap: () => _onSelect(context, 4),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SlidingPill extends StatefulWidget {
  final int index;
  final double segment;
  final double pad;
  final double barHeight;

  const _SlidingPill({
    required this.index,
    required this.segment,
    required this.pad,
    required this.barHeight,
  });

  @override
  State<_SlidingPill> createState() => _SlidingPillState();
}

class _SlidingPillState extends State<_SlidingPill>
    with SingleTickerProviderStateMixin {
  static int _fromIndex = 0;
  late final AnimationController _controller;
  late Animation<double> _travel;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _travel = Tween<double>(
      begin: _fromIndex.toDouble(),
      end: widget.index.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fromIndex = widget.index;
    _controller.forward();
  }

  @override
  void didUpdateWidget(_SlidingPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    final current = _travel.value;
    _travel = Tween<double>(
      begin: current,
      end: widget.index.toDouble(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fromIndex = widget.index;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final capsuleHeight = widget.barHeight - 2 * widget.pad;
    return AnimatedBuilder(
      animation: _travel,
      builder: (context, child) {
        return Positioned(
          left: widget.pad + _travel.value * widget.segment,
          top: widget.pad,
          width: widget.segment - 2 * widget.pad,
          height: capsuleHeight,
          child: child!,
        );
      },
      child: const _NavSelectionCapsule(),
    );
  }
}

class _NavBarBase extends StatelessWidget {
  const _NavBarBase();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            const Color(0xFFF0F6FC),
            Colors.white.withValues(alpha: 0.98),
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.95),
          width: 1.2,
        ),
      ),
    );
  }
}

class _NavSelectionCapsule extends StatelessWidget {
  const _NavSelectionCapsule();

  @override
  Widget build(BuildContext context) {
    const brand = MainBottomNav._brand;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE5F3FB),
            Color(0xFFEFF9F6),
          ],
        ),
        border: Border.all(color: Colors.white, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: brand.withValues(alpha: 0.16),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? MainBottomNav._brand : const Color(0xFF7A90A0);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: MainBottomNav._brand.withValues(alpha: 0.14),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      child: Icon(icon, size: 26, color: color),
                    ),
                    const SizedBox(height: 3),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.05,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                        color: color,
                        letterSpacing: -0.15,
                      ),
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
