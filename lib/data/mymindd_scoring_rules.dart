import '../models/mymindd_recommendation.dart';

/// Approved MY-MINDD serving bands.
///
/// Each band is copied from the MY-MINDD scoring tables supplied for this
/// project (score 0, 0.5, and 1, with the matching serving text).
/// Do not add bands or change these labels without a new approved table.
class MyMinddScoringRules {
  static const List<MyMinddFoodGroupRule> groups = [
    MyMinddFoodGroupRule(
      id: 'wholegrain',
      name: 'Wholegrain',
      period: MyMinddPeriod.daily,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 1 serving/day'),
        MyMinddServingBand(score: 0.5, servingLabel: '1–2 servings/day'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 3 servings/day'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'green_leafy',
      name: 'Green leafy vegetables',
      period: MyMinddPeriod.daily,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 0.5 serving/day'),
        MyMinddServingBand(score: 0.5, servingLabel: '0.5 to < 1 serving/day'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 1 serving/day'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'other_veg',
      name: 'Other vegetables',
      period: MyMinddPeriod.daily,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 1 serving/day'),
        MyMinddServingBand(score: 0.5, servingLabel: '1 to < 3 servings/day'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 3 servings/day'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'butter',
      name: 'Butter and margarine',
      period: MyMinddPeriod.daily,
      direction: MyMinddDirection.limit,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '> 2 tbsp/day'),
        MyMinddServingBand(score: 0.5, servingLabel: '1–2 tbsp/day'),
        MyMinddServingBand(score: 1, servingLabel: '< 1 tbsp/day'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'fruits',
      name: 'Flavonoid-rich fruits',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 1 serving/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '1 serving/week'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 2 servings/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'legumes',
      name: 'Legumes and soy products',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 1 serving/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '1 to < 3 servings/week'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 3 servings/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'fish',
      name: 'Deep sea fish (not fried)',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 0.5 serving/week'),
        MyMinddServingBand(
            score: 0.5, servingLabel: '0.5 to < 1 serving/week'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 1 serving/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'poultry',
      name: 'Poultry (not fried)',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.eatMore,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '< 1 serving/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '1 serving/week'),
        MyMinddServingBand(score: 1, servingLabel: '≥ 2 servings/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'desserts',
      name: 'Desserts, sweetened kuih and beverages',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.limit,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '≥ 7 servings/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '5–6 servings/week'),
        MyMinddServingBand(score: 1, servingLabel: '< 5 servings/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'red_meat',
      name: 'Red meat',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.limit,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '≥ 7 servings/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '4–6 servings/week'),
        MyMinddServingBand(score: 1, servingLabel: '< 4 servings/week'),
      ],
    ),
    MyMinddFoodGroupRule(
      id: 'fried',
      name: 'Fried and fast food',
      period: MyMinddPeriod.weekly,
      direction: MyMinddDirection.limit,
      bands: [
        MyMinddServingBand(score: 0, servingLabel: '≥ 4 servings/week'),
        MyMinddServingBand(score: 0.5, servingLabel: '1–3 servings/week'),
        MyMinddServingBand(score: 1, servingLabel: '< 1 serving/week'),
      ],
    ),
  ];

  static MyMinddFoodGroupRule? byId(String id) {
    for (final group in groups) {
      if (group.id == id) return group;
    }
    return null;
  }
}
