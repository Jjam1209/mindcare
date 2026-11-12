import 'package:flutter/material.dart';
import '../data/mymindd_example_photos.dart';
import '../data/mymindd_food_groups.dart';
import '../utils/l10n.dart';
import '../widgets/explore_unlocks.dart';
import '../widgets/food_group_icon.dart';
import '../widgets/goal_ui.dart';
import 'goal_recipes_page.dart';
import 'meal_reminder_page.dart';

class FoodExamplesPage extends StatefulWidget {
  static const String routeName = '/food-examples';

  const FoodExamplesPage({super.key});

  @override
  State<FoodExamplesPage> createState() => _FoodExamplesPageState();
}

class _FoodExamplesPageState extends State<FoodExamplesPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  List<
      ({
        String name,
        String serving,
        String? photo,
        List<ServingMeasure> measures,
      })> _exampleCards(MyMinddFoodGroup group) {
    const meats = {
      'Beef (lean, raw)',
      'Pork (lean, raw)',
      'Mutton (lean, raw)',
    };
    final cards = <
        ({
          String name,
          String serving,
          String? photo,
          List<ServingMeasure> measures,
        })>[];
    var meatAdded = false;
    for (final example in [
      ...group.examples,
      ...group.additionalExamples,
    ]) {
      if (meats.contains(example.name)) {
        if (meatAdded) continue;
        meatAdded = true;
        const name = 'Beef, pork and mutton';
        cards.add((
          name: name,
          serving: example.serving,
          photo: MyMinddExamplePhotos.forName(example.name),
          measures: MyMinddExamplePhotos.measuresFor(name),
        ));
        continue;
      }
      cards.add((
        name: example.name,
        serving: example.serving,
        photo: MyMinddExamplePhotos.forName(example.name),
        measures: MyMinddExamplePhotos.measuresFor(example.name),
      ));
    }
    return cards;
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final String groupId = args is String
        ? args
        : (args is Map && args['groupId'] is String)
            ? args['groupId'] as String
            : 'green_leafy';
    final group = MyMinddFoodGroup.byId(groupId) ?? MyMinddFoodGroup.all[1];

    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);

    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: const Text(
          'Food Examples',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 23,
            letterSpacing: -0.2,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEF2)),
        ),
      ),
      body: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: GoalUi.accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: GoalUi.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Food Examples & Serving Size',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: GoalUi.ink,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: GoalUi.cardBox(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: GoalUi.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: FoodGroupIcon(group: group, size: 56),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            group.name,
                            style: GoalUi.title.copyWith(fontSize: 23),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      group.shortDescription,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: GoalUi.ink,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Food examples',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: GoalUi.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final card in _exampleCards(group)) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBFD),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE4EEF3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: ColoredBox(
                                color: Colors.white,
                                child: card.photo == null
                                    ? SizedBox(
                                        height: 180,
                                        width: double.infinity,
                                        child: FoodGroupIcon(
                                          group: group,
                                          size: 72,
                                        ),
                                      )
                                    : Image.asset(
                                        card.photo!,
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stack) =>
                                                SizedBox(
                                          height: 180,
                                          child: FoodGroupIcon(
                                            group: group,
                                            size: 72,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              card.name,
                              style: const TextStyle(
                                fontSize: 22,
                                height: 1.25,
                                fontWeight: FontWeight.w800,
                                color: GoalUi.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.serving,
                              style: const TextStyle(
                                fontSize: 20,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: GoalUi.brand,
                              ),
                            ),
                            for (final measure in card.measures) ...[
                              const SizedBox(height: 14),
                              Text(
                                measure.label,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: GoalUi.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: ColoredBox(
                                  color: Colors.white,
                                  child: Image.asset(
                                    measure.path,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F8FB),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.straighten_rounded,
                                color: GoalUi.brand,
                                size: 28,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Serving Size Guide',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: GoalUi.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            group.servingGuide,
                            style: const TextStyle(
                              fontSize: 20,
                              height: 1.35,
                              fontWeight: FontWeight.w700,
                              color: GoalUi.ink,
                            ),
                          ),
                          for (final measure
                              in MyMinddExamplePhotos.guideForGroup(
                            group.id,
                          )) ...[
                            const SizedBox(height: 14),
                            Text(
                              measure.label,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: GoalUi.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: ColoredBox(
                                color: Colors.white,
                                child: Image.asset(
                                  measure.path,
                                  height: 200,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (group.goalType != FoodGoalType.limit) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        GoalRecipesPage.routeName,
                        arguments: group.id,
                      );
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 26),
                    label: Text(
                      L10n.of().t('View Recipes', 'Lihat Resepi'),
                      style: GoalUi.button,
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(58),
                      backgroundColor: GoalUi.brand,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, MealReminderPage.routeName);
                  },
                  icon: const Icon(Icons.alarm_outlined, size: 26),
                  label: Text('Set a meal reminder', style: GoalUi.button),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(58),
                    foregroundColor: GoalUi.brand,
                    side: const BorderSide(color: GoalUi.brand, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const ExploreUnlocks(),
            ],
          ),
        ),
      ),
    );
  }
}
