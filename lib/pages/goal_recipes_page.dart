import 'package:flutter/material.dart';
import '../data/mymindd_example_photos.dart';
import '../data/mymindd_food_groups.dart';
import '../data/mymindd_recipe_cuisine.dart';
import '../data/mymindd_recipe_photos.dart';
import '../data/mymindd_sheet_recipe_text.dart';
import '../data/mymindd_sheet_recipes.dart';
import '../services/mymindd_plan_store.dart';
import '../utils/l10n.dart';
import '../widgets/food_group_icon.dart';
import '../widgets/goal_ui.dart';
import 'meal_reminder_page.dart';
import 'recipe_detail_page.dart';
import 'saved_recipes_page.dart';
import 'shopping_list_page.dart';

class GoalRecipesPage extends StatefulWidget {
  static const String routeName = '/goal-recipes';

  const GoalRecipesPage({super.key});

  @override
  State<GoalRecipesPage> createState() => _GoalRecipesPageState();
}

class _GoalRecipesPageState extends State<GoalRecipesPage>
    with SingleTickerProviderStateMixin {
  String _filter = 'All';
  String _cuisine = 'all';
  Set<String> _favs = {};
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final keys = await MyMinddPlanStore.savedKeys();
    if (!mounted) return;
    setState(() => _favs = keys);
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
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
    if (group.goalType == FoodGoalType.limit) {
      return _LimitServingPage(group: group);
    }

    final recipes = MyMinddSheetRecipes.forGroup(groupId).where((recipe) {
      final mealOk = _filter == 'All' || recipe.meals.contains(_filter);
      final cuisineOk =
          _cuisine == 'all' || MyMinddRecipeCuisine.of(recipe.id) == _cuisine;
      return mealOk && cuisineOk;
    }).toList();

    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);

    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: Text(
          L10n.of().t('Recipes', 'Resepi'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 23,
            letterSpacing: -0.2,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            tooltip: 'Saved recipes',
            onPressed: () async {
              await Navigator.pushNamed(context, SavedRecipesPage.routeName);
              _loadSaved();
            },
            icon: const Icon(Icons.favorite_border, size: 28),
          ),
          IconButton(
            tooltip: 'Shopping list',
            onPressed: () {
              Navigator.pushNamed(context, ShoppingListPage.routeName);
            },
            icon: const Icon(Icons.shopping_cart_outlined, size: 28),
          ),
          IconButton(
            tooltip: 'Meal reminder',
            onPressed: () {
              Navigator.pushNamed(context, MealReminderPage.routeName);
            },
            icon: const Icon(Icons.alarm_outlined, size: 28),
          ),
        ],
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
                      Icons.menu_book_rounded,
                      color: GoalUi.accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Recipes for ${group.name}',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: GoalUi.ink,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: const [
                    'All',
                    'breakfast',
                    'morning_tea',
                    'lunch',
                    'afternoon_tea',
                    'dinner',
                    'extra',
                  ].map((f) {
                    final on = _filter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: ChoiceChip(
                          label: Text(
                            f == 'All'
                                ? L10n.of().t('All', 'Semua')
                                : sheetMealLabel(f),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: on ? Colors.white : GoalUi.ink,
                            ),
                          ),
                          selected: on,
                          selectedColor: GoalUi.brand,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: on
                                ? GoalUi.brand
                                : const Color(0xFFD5DEE5),
                          ),
                          onSelected: (_) => setState(() => _filter = f),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                L10n.of().t('Cuisine', 'Jenis masakan'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: GoalUi.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ('all', L10n.of().t('All', 'Semua')),
                  (MyMinddRecipeCuisine.malay, L10n.of().t('Malay', 'Melayu')),
                  (
                    MyMinddRecipeCuisine.chinese,
                    L10n.of().t('Chinese', 'Cina')
                  ),
                  (MyMinddRecipeCuisine.indian, L10n.of().t('Indian', 'India')),
                ].map((choice) {
                  final on = _cuisine == choice.$1;
                  return ChoiceChip(
                    label: Text(
                      choice.$2,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: on ? Colors.white : GoalUi.ink,
                      ),
                    ),
                    selected: on,
                    selectedColor: GoalUi.accent,
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: on ? GoalUi.accent : const Color(0xFFD5DEE5),
                    ),
                    onSelected: (_) => setState(() => _cuisine = choice.$1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) {
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.03),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  key: ValueKey('$_filter-$_cuisine'),
                  children: [
                    if (recipes.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: GoalUi.cardBox(),
                        child: Text(
                          L10n.of().t(
                            'No recipes in this filter yet. Try All.',
                            'Tiada resepi dalam penapis ini. Cuba Semua.',
                          ),
                          style: GoalUi.bodyStrong,
                        ),
                      )
                    else
                      ...recipes.asMap().entries.map((e) {
                        final i = e.key;
                        final r = e.value;
                        final liked = _favs.contains(
                          MyMinddPlanStore.ref('sheet', r.id),
                        );
                        final weekly = MyMinddRecipePhotos.of(r.id)?.hero;
                        final hero =
                            weekly ?? MyMinddExamplePhotos.forRecipe(r.id);
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration:
                              Duration(milliseconds: 280 + (i % 5) * 45),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, child) {
                            return Opacity(
                              opacity: v,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - v)),
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: GoalUi.cardBox(),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  RecipeDetailPage.routeName,
                                  arguments: {'id': r.id},
                                );
                                _loadSaved();
                              },
                              child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hero != null)
                                  ColoredBox(
                                    color: Colors.white,
                                    child: Image.asset(
                                      hero,
                                      height: 220,
                                      width: double.infinity,
                                      fit: weekly == null
                                          ? BoxFit.contain
                                          : BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                          _recipeBanner(group),
                                    ),
                                  )
                                else
                                  _recipeBanner(group),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 16, 12, 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.title,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: GoalUi.ink,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 8,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE8F4FA),
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              child: Text(
                                                r.mealLabel,
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w800,
                                                  color: GoalUi.brand,
                                                ),
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () async {
                                              final now = await MyMinddPlanStore
                                                  .toggleSaved('sheet', r.id);
                                              if (!mounted) return;
                                              setState(() {
                                                final id = MyMinddPlanStore.ref(
                                                  'sheet',
                                                  r.id,
                                                );
                                                if (now) {
                                                  _favs.add(id);
                                                } else {
                                                  _favs.remove(id);
                                                }
                                              });
                                            },
                                            icon: Icon(
                                              liked
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              color: const Color(0xFFE2556A),
                                              size: 32,
                                            ),
                                            style: IconButton.styleFrom(
                                              minimumSize: const Size(56, 56),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (r.serving.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 7,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GoalUi.brand
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            r.serving,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: GoalUi.brand,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recipeBanner(MyMinddFoodGroup group) {
    return Container(
      height: 132,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GoalUi.brand.withValues(alpha: 0.78),
            GoalUi.accent.withValues(alpha: 0.88),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: FoodGroupIcon(group: group, size: 72),
    );
  }
}

/// Eat-less groups have no recipes. This page shows the approved serving bands
/// and the example amounts already stored for the group.
class _LimitServingPage extends StatelessWidget {
  final MyMinddFoodGroup group;

  const _LimitServingPage({required this.group});

  @override
  Widget build(BuildContext context) {
    final aim = group.tierForScore(1);
    final examples = [...group.examples, ...group.additionalExamples];
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F8),
      appBar: AppBar(
        title: Text(
          L10n.of().t('Serving Size Guide', 'Panduan Saiz Hidangan'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD7E8F0)),
            ),
            child: Row(
              children: [
                FoodGroupIcon(group: group, size: 72),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    group.name,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F6EF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.of().t('Aim For This', 'Sasarkan Ini'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F6B5A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  aim.servingLabel,
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  group.servingGuide,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: GoalUi.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            L10n.of().t('Serving Bands', 'Julat Hidangan'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 10),
          for (final tier in group.tiers)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: tier.score == 1
                      ? const Color(0xFF3AA48F)
                      : const Color(0xFFD7E8F0),
                  width: tier.score == 1 ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: tier.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tier.servingLabel,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: GoalUi.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            L10n.of().t(
              'What Counts As 1 Serving',
              'Apa Yang Dikira 1 Hidangan',
            ),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD7E8F0)),
            ),
            child: Column(
              children: [
                for (var i = 0; i < examples.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: Color(0xFFE4EEF2)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            examples[i].name,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              color: GoalUi.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            examples[i].serving,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: GoalUi.brand,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
