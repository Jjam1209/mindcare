import 'package:flutter/material.dart';
import 'eat_more_page.dart';
import 'eat_less_page.dart';
import 'recipe_page.dart';
import 'menuplan_page.dart';
import '../services/wellness_journey_service.dart';

/// Nutrition guidance hub — MY-MINDD-aligned eat more / eat less / recipes.
class RecommendationPage extends StatefulWidget {
  static const String routeName = '/recommendation';

  const RecommendationPage({super.key});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  String? _selectedChoice;

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _bgCream = Color(0xFFF8FBFD);
  static const Color _btnEatMore = Color(0xFFC6EFB6);
  static const Color _btnEatLess = Color(0xFFFFC5C5);
  static const Color _btnRecipes = Color(0xFFCFD8E1);

  @override
  void initState() {
    super.initState();
    _loadSelected();
  }

  Future<void> _loadSelected() async {
    final selected = await WellnessJourneyService.getRecommendationChoice();
    if (!mounted) return;
    setState(() => _selectedChoice = selected);
  }

  Future<void> _selectAndNavigate(String choice, String route) async {
    await WellnessJourneyService.setRecommendationChoice(choice);
    if (!mounted) return;
    setState(() => _selectedChoice = choice);
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _bgCream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Recommendation'),
        backgroundColor: _brand.withValues(alpha: 0.92),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(height: kToolbarHeight + topPad),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: _HeroBanner(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const _SectionHeader(
                  title: 'Core guidance',
                  subtitle: 'Start with lifestyle direction first',
                  icon: Icons.tips_and_updates_outlined,
                ),
                const SizedBox(height: 10),
                _BigChoiceButton(
                  index: 1,
                  icon: Icons.trending_up_rounded,
                  backgroundColor: _btnEatMore,
                  accent: const Color(0xFF2E7D32),
                  label: 'What should I eat\nmore?',
                  selected: _selectedChoice == 'eat_more',
                  tag: 'Nutrition',
                  onTap: () =>
                      _selectAndNavigate('eat_more', EatMorePage.routeName),
                ),
                const SizedBox(height: 16),
                _BigChoiceButton(
                  index: 2,
                  icon: Icons.trending_down_rounded,
                  backgroundColor: _btnEatLess,
                  accent: const Color(0xFFC62828),
                  label: 'What should I eat\nless?',
                  selected: _selectedChoice == 'eat_less',
                  tag: 'Nutrition',
                  onTap: () =>
                      _selectAndNavigate('eat_less', EatLessPage.routeName),
                ),
                const SizedBox(height: 16),
                _BigChoiceButton(
                  index: 3,
                  icon: Icons.menu_book_rounded,
                  backgroundColor: _btnRecipes,
                  accent: _brand,
                  label: 'MY-MINDD recipes\ncollection',
                  selected: _selectedChoice == 'recipes',
                  tag: 'Collection',
                  onTap: () => _selectAndNavigate('recipes', RecipePage.routeName),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _accent.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.psychology_alt_outlined,
                          color: _accent, size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Evidence-informed choices for cognitive wellness — tap a card to explore.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_selectedChoice != null)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(context, MenuPlanPage.routeName);
                    },
                    icon: const Icon(Icons.checklist_rounded),
                    label: const Text(
                      'Generate today\'s personalized menu plan',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                const SizedBox(height: 28),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3A8BB6),
            Color(0xFF2F7EA7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3085B0).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.restaurant_menu,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nutrition hub',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MY-MINDD aligned guidance',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(label: 'Eat more', color: Colors.white.withValues(alpha: 0.22)),
              _Pill(label: 'Eat less', color: Colors.white.withValues(alpha: 0.22)),
              _Pill(label: 'Recipes', color: Colors.white.withValues(alpha: 0.22)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;

  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB7C8D6)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2A6F96), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigChoiceButton extends StatelessWidget {
  final int index;
  final IconData icon;
  final Color backgroundColor;
  final Color accent;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final String tag;

  const _BigChoiceButton({
    required this.index,
    required this.icon,
    required this.backgroundColor,
    required this.accent,
    required this.label,
    required this.onTap,
    required this.selected,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: accent.withValues(alpha: 0.15),
        highlightColor: Colors.black.withValues(alpha: 0.04),
        child: Ink(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? accent.withValues(alpha: 0.15)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: selected ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          backgroundColor,
                          Color.lerp(backgroundColor, Colors.white, 0.12)!,
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$index',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                                height: 1.25,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        icon,
                        color: accent,
                        size: 32,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


