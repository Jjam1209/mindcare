import 'package:flutter/material.dart';
import '../services/mymindd_recommendation_service.dart';
import '../models/mymindd_recommendation.dart';

enum FoodPeriod { daily, weekly }

enum FoodGoalType { eatMore, limit }

class ServingTier {
  final double score;
  final String servingLabel;
  final String goalAmount;
  final Color color;

  const ServingTier({
    required this.score,
    required this.servingLabel,
    required this.goalAmount,
    required this.color,
  });

  /// Approved serving text without the /day or /week ending.
  String get servingAmount =>
      servingLabel.replaceAll('/day', '').replaceAll('/week', '').trim();
}

class FoodExample {
  final String name;
  final String serving;
  const FoodExample({required this.name, required this.serving});
}

class GoalRecipe {
  final String title;
  final String meal; // Breakfast | Lunch | Dinner | Any
  final String duration;
  final String difficulty;

  const GoalRecipe({
    required this.title,
    this.meal = 'Any',
    this.duration = '20 min',
    this.difficulty = 'Easy',
  });
}

class MyMinddFoodGroup {
  final String id;
  final String name;
  final String shortDescription;
  final IconData icon;
  final String iconAsset;
  final FoodPeriod period;
  final FoodGoalType goalType;
  final String servingGuide;
  final List<ServingTier> tiers; // ordered: score 0, 0.5, 1
  final List<FoodExample> examples;
  final List<FoodExample> additionalExamples;
  final List<GoalRecipe> recipes;

  const MyMinddFoodGroup({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.icon,
    required this.iconAsset,
    required this.period,
    required this.goalType,
    required this.servingGuide,
    required this.tiers,
    required this.examples,
    this.additionalExamples = const [],
    required this.recipes,
  });

  /// Maps a Track slider stop (0, 1, 2, or 3) onto the approved score bands.
  /// A half serving, or a band above 3, cannot be entered on this slider.
  double scoreForServings(int servings) {
    final n = servings.clamp(0, 3);
    switch (id) {
      case 'wholegrain':
      case 'other_veg':
      case 'legumes':
        if (n == 0) return 0;
        if (n < 3) return 0.5;
        return 1;
      case 'green_leafy':
      case 'fish':
        return n == 0 ? 0 : 1;
      case 'fruits':
      case 'poultry':
        if (n == 0) return 0;
        if (n == 1) return 0.5;
        return 1;
      case 'butter':
        if (n == 0) return 1;
        if (n <= 2) return 0.5;
        return 0;
      case 'fried':
        return n == 0 ? 1 : 0.5;
      case 'desserts':
      case 'red_meat':
        return 1;
      default:
        return 0;
    }
  }

  String get periodWord => period == FoodPeriod.daily ? 'day' : 'week';

  ServingTier tierForScore(double score) {
    if (score >= 1.0) return tiers.last;
    if (score >= 0.5) return tiers[1];
    return tiers.first;
  }

  /// Serving choices from [MyMinddRecommendationService].
  /// Returns an empty list when [currentScore] is not 0, 0.5, or 1.
  List<ServingTier> recommendationsFor(double currentScore) {
    final result = const MyMinddRecommendationService().recommend(
      groupId: id,
      score: currentScore,
    );
    if (result.status != MyMinddRecommendationStatus.ok) return const [];
    return [
      for (final band in result.recommended)
        tiers.firstWhere((tier) => (tier.score - band.score).abs() < 0.001),
    ];
  }

  /// Approved sentence: I will eat (serving) of (food group) in a day/week.
  String goalSentence(ServingTier target) {
    return 'I will eat ${target.servingAmount} of $name in a $periodWord.';
  }

  static MyMinddFoodGroup? byId(String id) {
    try {
      return all.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }

  static const List<MyMinddFoodGroup> all = [
    // —— Daily ——
    MyMinddFoodGroup(
      id: 'wholegrain',
      name: 'Wholegrain',
      shortDescription:
          'Wholegrains are rich in fiber, Vitamin B and antioxidants that support brain functions by lowering risk of diseases that lead to mild cognitive impairment.',
      icon: Icons.grain_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/1. Wholegrains.png',
      period: FoodPeriod.daily,
      goalType: FoodGoalType.eatMore,
      servingGuide: 'Aim for enough wholegrain servings every day.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 1 serving/day',
            goalAmount: 'less than 1 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1–2 servings/day',
            goalAmount: '1 to 2 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 3 servings/day',
            goalAmount: 'at least 3 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Wholemeal bread', serving: '2 slices'),
        FoodExample(name: 'Rolled oat', serving: '6 dessertspoons'),
        FoodExample(name: 'Brown rice', serving: '1 cup / 2 rice scoops'),
        FoodExample(name: 'Corn', serving: '1/3 medium ear'),
        FoodExample(name: 'Wholemeal cream crackers', serving: '5 pieces'),
        FoodExample(name: 'Wholemeal wrap', serving: '1 piece'),
        FoodExample(
            name: 'Brown rice mee hoon', serving: '1.5 cup / 3 rice scoops'),
        FoodExample(name: 'Chapati (D=20cm)', serving: '1/2 piece'),
        FoodExample(name: 'Barley', serving: '12 dessertspoons or 3/4 cup'),
      ],
      recipes: [
        GoalRecipe(title: 'Sardine sandwiches', meal: 'Lunch'),
        GoalRecipe(title: 'Egg sandwiches', meal: 'Breakfast'),
        GoalRecipe(title: 'Chicken oat porridge', meal: 'Breakfast'),
        GoalRecipe(title: 'Overnight oat', meal: 'Breakfast'),
        GoalRecipe(title: 'Kerabu fried rice', meal: 'Lunch'),
        GoalRecipe(title: 'Nasi lemak with brown rice', meal: 'Lunch'),
        GoalRecipe(title: 'Chicken soup with corn', meal: 'Dinner'),
        GoalRecipe(title: 'Corn salad', meal: 'Lunch'),
        GoalRecipe(
            title: 'Wholemeal wrap with lemon chicken', meal: 'Lunch'),
        GoalRecipe(
            title: 'Wholemeal wrap with turmeric chicken', meal: 'Dinner'),
        GoalRecipe(title: 'Fried brown rice vermicelli', meal: 'Dinner'),
        GoalRecipe(
            title: 'Seafood Tomyam with brown rice vermicelli',
            meal: 'Dinner'),
        GoalRecipe(title: 'Barley drink', meal: 'Any'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'green_leafy',
      name: 'Green leafy vegetables',
      shortDescription:
          'Green leafy vegetables are rich in nutrients that are beneficial for brain health, such as folate, kaempferol, beta-carotene, and lutein.',
      icon: Icons.eco_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/2. Green leafy vege.png',
      period: FoodPeriod.daily,
      goalType: FoodGoalType.eatMore,
      servingGuide: '1 serving = Raw 1 cup, or Cooked 1/2 cup / 4 tablespoons.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 0.5 serving/day',
            goalAmount: 'less than 0.5 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '0.5 to < 1 serving/day',
            goalAmount: '0.5 to 1 serving',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 1 serving/day',
            goalAmount: 'at least 1 serving',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Lettuce', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Mustard green', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(
            name: 'Vietnamese coriander', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Ulam raja', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Chives', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Bok choy', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Water spinach', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Pegaga', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Napa cabbage', serving: '1 cup raw / ½ cup cooked'),
      ],
      additionalExamples: [
        FoodExample(name: 'Cabbage', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Spinach', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Chinese kale', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Tapioca leaves', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Watercress', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Choysum', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(
            name: 'Brazilian spinach', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Daun selom', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Cekur manis', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Pucuk gajus', serving: '1 cup raw / ½ cup cooked'),
        FoodExample(name: 'Pucuk betik', serving: '1 cup raw / ½ cup cooked'),
      ],
      recipes: [
        GoalRecipe(title: 'Sardine sandwiches', meal: 'Lunch'),
        GoalRecipe(
            title: 'Wholemeal wrap with lemon chicken', meal: 'Lunch'),
        GoalRecipe(
            title: 'Wholemeal wrap with turmeric chicken', meal: 'Dinner'),
        GoalRecipe(title: 'Egg sandwiches', meal: 'Breakfast'),
        GoalRecipe(title: 'Chicken oat porridge', meal: 'Breakfast'),
        GoalRecipe(title: 'Kerabu fried rice', meal: 'Lunch'),
        GoalRecipe(title: 'Fried brown rice vermicelli', meal: 'Dinner'),
        GoalRecipe(title: 'Stir-fried bok choy with mushroom', meal: 'Dinner'),
        GoalRecipe(title: 'Stir-fried water spinach', meal: 'Dinner'),
        GoalRecipe(title: 'Pegaga juice', meal: 'Any'),
        GoalRecipe(
            title: 'Seafood Tomyam with brown rice vermicelli',
            meal: 'Dinner'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'other_veg',
      name: 'Other vegetables',
      shortDescription:
          'Other vegetables are rich in Vitamins C and E, as well as polyphenols. These nutrients are powerful antioxidants that fight oxidative stress which can cause brain damage.',
      icon: Icons.spa_rounded,
      iconAsset: 'assets/mymindd/iconmind/Food group icons/3. Other vege.png',
      period: FoodPeriod.daily,
      goalType: FoodGoalType.eatMore,
      servingGuide: '1 serving = Cooked 1/2 cup or 4 tablespoons.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 1 serving/day',
            goalAmount: 'less than 1 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1 to < 3 servings/day',
            goalAmount: '1 to 3 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 3 servings/day',
            goalAmount: 'at least 3 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Tomato', serving: '½ cup cooked'),
        FoodExample(name: 'Carrot', serving: '½ cup cooked'),
        FoodExample(name: 'Egg plant', serving: '½ cup cooked'),
        FoodExample(name: 'Mushroom', serving: '½ cup cooked'),
        FoodExample(name: 'Lady finger', serving: '½ cup cooked'),
        FoodExample(name: 'French bean', serving: '½ cup cooked'),
        FoodExample(name: 'Broccoli', serving: '½ cup cooked'),
        FoodExample(name: 'Cauliflower', serving: '½ cup cooked'),
        FoodExample(name: 'Long bean', serving: '½ cup cooked'),
        FoodExample(name: 'Cucumber', serving: '½ cup'),
        FoodExample(name: 'Bean sprout', serving: '½ cup cooked'),
        FoodExample(name: 'Baby corn', serving: '½ cup cooked'),
        FoodExample(name: 'Capsicum', serving: '½ cup cooked'),
        FoodExample(name: 'Luffa', serving: '½ cup cooked'),
      ],
      additionalExamples: [
        FoodExample(name: 'Winged bean', serving: '½ cup cooked'),
        FoodExample(name: 'Bamboo shoots', serving: '½ cup cooked'),
        FoodExample(name: 'Bottle gourd', serving: '½ cup cooked'),
        FoodExample(name: 'Bitter gourd', serving: '½ cup cooked'),
      ],
      recipes: [
        GoalRecipe(title: 'Sardines sandwiches', meal: 'Lunch'),
        GoalRecipe(title: 'Fish curry', meal: 'Dinner'),
        GoalRecipe(title: 'Portuguese grilled fish', meal: 'Dinner'),
        GoalRecipe(title: 'Stir-fried tomato with egg', meal: 'Lunch'),
        GoalRecipe(title: 'Ikan kembong singgang', meal: 'Dinner'),
        GoalRecipe(title: 'Egg sandwiches', meal: 'Breakfast'),
        GoalRecipe(
            title: 'Seafood Tomyam with brown rice vermicelli',
            meal: 'Dinner'),
        GoalRecipe(title: 'Chicken soup', meal: 'Dinner'),
        GoalRecipe(title: 'Chicken oat porridge', meal: 'Breakfast'),
        GoalRecipe(title: 'Kerabu fried rice', meal: 'Lunch'),
        GoalRecipe(title: 'Mixed vegetables with tempeh', meal: 'Lunch'),
        GoalRecipe(title: 'Stir-fried water spinach', meal: 'Dinner'),
        GoalRecipe(title: 'Wrap with dhal curry', meal: 'Lunch'),
        GoalRecipe(title: 'Stir-fried bok choy with mushroom', meal: 'Dinner'),
        GoalRecipe(
            title: 'Wholemeal wrap with turmeric chicken', meal: 'Dinner'),
        GoalRecipe(
            title: 'Luffa cooked with egg and beancurd skin', meal: 'Dinner'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'butter',
      name: 'Butter and margarine',
      shortDescription:
          'Frequent intake of butter and margarine which is high in saturated fat will trigger brain inflammation and increase risk of mild cognitive impairment.',
      icon: Icons.opacity_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/9. Butter and margarine.png',
      period: FoodPeriod.daily,
      goalType: FoodGoalType.limit,
      servingGuide: '1 serving = 1 tablespoon of butter or margarine.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '> 2 tbsp/day',
            goalAmount: 'more than 2 tablespoons',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1–2 tbsp/day',
            goalAmount: '1 to 2 tablespoons',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '< 1 tbsp/day',
            goalAmount: 'less than 1 tablespoon',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Butter', serving: '1 tablespoon'),
        FoodExample(name: 'Margarine', serving: '1 tablespoon'),
      ],
      recipes: [
        GoalRecipe(
            title: 'Use olive oil instead of butter', meal: 'Any'),
        GoalRecipe(
            title: 'Steam or grill meals without margarine', meal: 'Any'),
      ],
    ),

    // —— Weekly ——
    MyMinddFoodGroup(
      id: 'fruits',
      name: 'Flavonoid-rich fruits',
      shortDescription:
          'Flavonoid-rich fruits help keep our memory sharp by boosting healthy blood flow to the brain and fighting brain inflammation and oxidative damage as we age.',
      icon: Icons.apple_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/4. Flavonoid rich fruits.png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.eatMore,
      servingGuide: 'Track servings across the week.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 1 serving/week',
            goalAmount: 'less than 1 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1 serving/week',
            goalAmount: '1 serving',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 2 servings/week',
            goalAmount: 'at least 2 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Orange', serving: '1 whole, medium'),
        FoodExample(name: 'Plum', serving: '2 whole, small'),
        FoodExample(name: 'Green pear (with skin)', serving: '½ whole, medium'),
        FoodExample(name: 'Black grapes', serving: '8 pieces'),
        FoodExample(name: 'Banana', serving: '1 medium'),
        FoodExample(name: 'Red dragonfruit', serving: '1 slice'),
      ],
      additionalExamples: [
        FoodExample(name: 'Pomegranate', serving: '½ piece'),
        FoodExample(name: 'Peach (with skin)', serving: '1 whole, medium'),
        FoodExample(name: 'Apple', serving: '1 whole, medium'),
        FoodExample(name: 'Roselle', serving: '1 cup'),
        FoodExample(name: 'Blueberry', serving: '1 cupped hand (~100g)'),
        FoodExample(name: 'Dried prune', serving: '4 small pieces'),
        FoodExample(name: 'Dried fig', serving: '3 small pieces'),
        FoodExample(name: 'Date', serving: '3 small pieces'),
        FoodExample(name: 'Raisin', serving: '1 tablespoon'),
        FoodExample(name: 'Pink guava', serving: '1 slice'),
      ],
      recipes: [
        GoalRecipe(title: 'Fresh fruit platter', meal: 'Breakfast'),
        GoalRecipe(title: 'Banana with overnight oat', meal: 'Breakfast'),
        GoalRecipe(title: 'Orange as snack', meal: 'Any'),
        GoalRecipe(title: 'Fruit salad with grapes', meal: 'Lunch'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'legumes',
      name: 'Legumes and soy products',
      shortDescription:
          'Legumes are an excellent source of plant-based protein, B-vitamins, and essential minerals. They are also rich in isoflavones which are good for blood pressure, cholesterol and blood sugar control.',
      icon: Icons.bubble_chart_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/5. Legumes and soy product.png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.eatMore,
      servingGuide: 'Build legumes into your weekly meals.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 1 serving/week',
            goalAmount: 'less than 1 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1 to < 3 servings/week',
            goalAmount: '1 to 3 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 3 servings/week',
            goalAmount: 'at least 3 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(
            name: 'Calcium fortified soy milk / soy milk', serving: '1 glass'),
        FoodExample(name: 'Tempeh', serving: '2 rectangular pc (90g)'),
        FoodExample(name: 'Dhal', serving: '1 cup'),
        FoodExample(name: 'Soft tofu', serving: '1 box (240g)'),
        FoodExample(name: 'Beancurd skin', serving: '1 sheet (30g)'),
      ],
      additionalExamples: [
        FoodExample(name: 'Chickpea', serving: '1 cup'),
        FoodExample(name: 'Baked beans', serving: '1½ cups'),
        FoodExample(name: 'Mung bean soup', serving: '1½ cups'),
        FoodExample(name: 'Red bean soup', serving: '1½ cups'),
        FoodExample(name: 'Hard tofu', serving: '1½ pieces (150g)'),
      ],
      recipes: [
        GoalRecipe(title: 'Mixed vegetables with tempeh', meal: 'Lunch'),
        GoalRecipe(title: 'Wholemeal wrap with dhal gravy', meal: 'Lunch'),
        GoalRecipe(title: 'Steamed tofu with minced chicken', meal: 'Dinner'),
        GoalRecipe(
            title: 'Luffa cooked with egg and beancurd skin', meal: 'Dinner'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'fish',
      name: 'Deep sea fish (not fried)',
      shortDescription:
          'Deep-sea fish is high in omega-3 fatty acids (EPA and DHA) that help maintain brain structure and signaling. Prefer non-frying methods — deep-frying reduces healthy fats.',
      icon: Icons.set_meal_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/7. Deep sea fish (not fried).png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.eatMore,
      servingGuide: 'Choose grilled, steamed, or curry — not fried.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 0.5 serving/week',
            goalAmount: 'less than 0.5 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '0.5 to < 1 serving/week',
            goalAmount: '0.5 to 1 serving',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 1 serving/week',
            goalAmount: 'at least 1 serving',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Sardines', serving: '3 small pieces (90g)'),
        FoodExample(name: 'Ikan tenggiri (Mackerel)', serving: '1 piece (70g)'),
        FoodExample(
            name: 'Ikan kembong (Indian Mackerel)', serving: '1 piece (70g)'),
        FoodExample(
            name: 'Ikan cencaru (Torpedo Scad)', serving: '1 piece (70g)'),
      ],
      additionalExamples: [
        FoodExample(
            name: 'Ikan selar (Yellowstripe Scad)', serving: '1 piece (70g)'),
        FoodExample(
            name: 'Ikan senangin (Fourfinger Threadfin)',
            serving: '1 piece (70g)'),
        FoodExample(name: 'Salmon', serving: '1 piece (70g)'),
      ],
      recipes: [
        GoalRecipe(title: 'Sardines sandwiches', meal: 'Lunch'),
        GoalRecipe(title: 'Fish curry', meal: 'Dinner'),
        GoalRecipe(title: 'Portuguese grilled fish', meal: 'Dinner'),
        GoalRecipe(title: 'Ikan kembong singgang', meal: 'Dinner'),
        GoalRecipe(title: 'Ikan cencaru bakar', meal: 'Dinner'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'poultry',
      name: 'Poultry (not fried)',
      shortDescription:
          'A non-frying cooking method is recommended as deep-frying diminishes omega-3 and omega-6 fatty acids. Frequent deep-fried food also exposes you to harmful contaminants linked to brain inflammation.',
      icon: Icons.kebab_dining_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/6. Poultry (not fried).png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.eatMore,
      servingGuide: '1 serving = 1 drumstick / 1 palm size / 70g.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '< 1 serving/week',
            goalAmount: 'less than 1 serving',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1 serving/week',
            goalAmount: '1 serving',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '≥ 2 servings/week',
            goalAmount: 'at least 2 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(
            name: 'Chicken', serving: '1 drumstick / 1 palm size / 70g'),
      ],
      recipes: [
        GoalRecipe(title: 'Chicken soup', meal: 'Dinner'),
        GoalRecipe(title: 'Chicken oat porridge', meal: 'Breakfast'),
        GoalRecipe(
            title: 'Wholemeal wrap with lemon chicken', meal: 'Lunch'),
        GoalRecipe(title: 'Kerabu fried rice', meal: 'Lunch'),
        GoalRecipe(title: 'Stir-fried chicken with ginger', meal: 'Dinner'),
        GoalRecipe(title: 'Steamed tofu with minced chicken', meal: 'Dinner'),
        GoalRecipe(
            title: 'Wholemeal wrap with turmeric chicken', meal: 'Dinner'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'desserts',
      name: 'Desserts, sweetened kuih and beverages',
      shortDescription:
          'Desserts, sweetened kuih and beverages can harm your brain over time by disrupting blood sugar, causing brain inflammation and cell damage.',
      icon: Icons.icecream_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/8. Dessert, sweetened kuih and beverages.png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.limit,
      servingGuide: 'Lower sweet treats across the week for a healthier brain.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '≥ 7 servings/week',
            goalAmount: '7 or more servings',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '5–6 servings/week',
            goalAmount: '5 to 6 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '< 5 servings/week',
            goalAmount: 'fewer than 5 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Kuih apam', serving: '3 small pieces'),
        FoodExample(name: 'Pau kaya / kacang merah / kelapa', serving: '½ piece'),
        FoodExample(
            name: 'Kuih talam / kasui / lapis / seri muka / bingka',
            serving: '½ piece'),
        FoodExample(name: 'Carbonated drinks', serving: '½ glass'),
        FoodExample(name: 'Fruit juice (added sugar)', serving: '1 glass'),
        FoodExample(name: 'Ice-cream', serving: '1 cup'),
        FoodExample(name: 'Teh susu / Kopi susu', serving: '1 glass'),
        FoodExample(name: '3 in 1 beverage', serving: '1 sachet'),
        FoodExample(name: 'Cendol', serving: '1 small bowl'),
        FoodExample(name: 'Cake', serving: '1 piece'),
        FoodExample(name: 'Kopi O / Teh O', serving: '1 glass'),
      ],
      recipes: [
        GoalRecipe(title: 'Swap to unsweetened drinks', meal: 'Any'),
        GoalRecipe(title: 'Fresh fruit instead of kuih', meal: 'Any'),
        GoalRecipe(title: 'Plain tea or kopi O without sugar', meal: 'Any'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'red_meat',
      name: 'Red meat',
      shortDescription:
          'Frequent intake of red meat which is high in saturated fat will trigger brain inflammation and increase risk of mild cognitive impairment.',
      icon: Icons.lunch_dining_rounded,
      iconAsset: 'assets/mymindd/iconmind/Food group icons/10. Red meat.png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.limit,
      servingGuide: '1 serving = 1 palm size, 60g (lean, raw).',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '≥ 7 servings/week',
            goalAmount: '7 or more servings',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '4–6 servings/week',
            goalAmount: '4 to 6 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '< 4 servings/week',
            goalAmount: 'fewer than 4 servings',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Beef (lean, raw)', serving: '1 palm size, 60g'),
        FoodExample(name: 'Pork (lean, raw)', serving: '1 palm size, 60g'),
        FoodExample(name: 'Mutton (lean, raw)', serving: '1 palm size, 60g'),
      ],
      recipes: [
        GoalRecipe(title: 'Replace with fish or poultry', meal: 'Dinner'),
        GoalRecipe(title: 'Tempeh or tofu stir-fry', meal: 'Lunch'),
        GoalRecipe(title: 'Mixed vegetables with tempeh', meal: 'Lunch'),
      ],
    ),
    MyMinddFoodGroup(
      id: 'fried',
      name: 'Fried and fast food',
      shortDescription:
          'Fried and fast food increases risk of inflammation-related disease such as high blood pressure and atherosclerosis that are linked to cognitive impairment.',
      icon: Icons.fastfood_rounded,
      iconAsset:
          'assets/mymindd/iconmind/Food group icons/11. Fried and fast food.png',
      period: FoodPeriod.weekly,
      goalType: FoodGoalType.limit,
      servingGuide: 'Reduce fried snacks and fast food each week.',
      tiers: [
        ServingTier(
            score: 0,
            servingLabel: '≥ 4 servings/week',
            goalAmount: '4 or more servings',
            color: Color(0xFFE53935)),
        ServingTier(
            score: 0.5,
            servingLabel: '1–3 servings/week',
            goalAmount: '1 to 3 servings',
            color: Color(0xFFFB8C00)),
        ServingTier(
            score: 1,
            servingLabel: '< 1 serving/week',
            goalAmount: 'less than 1 serving',
            color: Color(0xFF43A047)),
      ],
      examples: [
        FoodExample(name: 'Keropok ikan', serving: '3 pieces'),
        FoodExample(name: 'Pisang goreng', serving: '3 pieces'),
        FoodExample(name: 'Keropok lekor', serving: '3 pieces'),
        FoodExample(name: 'Karipap', serving: '1 piece'),
        FoodExample(name: 'French fries', serving: '½ cup'),
        FoodExample(name: 'Nugget', serving: '3 pieces'),
        FoodExample(name: 'Burger', serving: '1 piece'),
        FoodExample(name: 'Fried chicken', serving: '1 piece'),
        FoodExample(name: 'Pizza', serving: '1 regular slice'),
        FoodExample(name: 'Cucur udang', serving: '1 plate'),
        FoodExample(name: 'Samosa', serving: '1 piece'),
        FoodExample(name: 'Roti goreng', serving: '1 piece'),
      ],
      recipes: [
        GoalRecipe(title: 'Bake or air-fry instead of deep-fry', meal: 'Any'),
        GoalRecipe(title: 'Grilled chicken instead of fried', meal: 'Dinner'),
        GoalRecipe(title: 'Home salad with grilled fish', meal: 'Lunch'),
      ],
    ),
  ];

  static List<MyMinddFoodGroup> get daily =>
      all.where((g) => g.period == FoodPeriod.daily).toList();

  static List<MyMinddFoodGroup> get weekly =>
      all.where((g) => g.period == FoodPeriod.weekly).toList();
}
