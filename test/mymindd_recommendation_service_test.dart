import 'package:flutter_test/flutter_test.dart';
import 'package:mci_app/data/mymindd_food_groups.dart';
import 'package:mci_app/data/mymindd_scoring_rules.dart';
import 'package:mci_app/models/mymindd_recommendation.dart';
import 'package:mci_app/services/mymindd_recommendation_service.dart';

void main() {
  const service = MyMinddRecommendationService();

  test('reference list has the 11 approved food groups', () {
    expect(MyMinddScoringRules.groups, hasLength(11));
    expect(
      MyMinddScoringRules.groups.map((g) => g.id),
      [
        'wholegrain',
        'green_leafy',
        'other_veg',
        'butter',
        'fruits',
        'legumes',
        'fish',
        'poultry',
        'desserts',
        'red_meat',
        'fried',
      ],
    );
  });

  test('serving labels match the existing food-group catalogue', () {
    for (final group in MyMinddFoodGroup.all) {
      final rule = MyMinddScoringRules.byId(group.id);
      expect(rule, isNotNull, reason: group.id);
      expect(
        rule!.bands.map((b) => b.servingLabel).toList(),
        group.tiers.map((t) => t.servingLabel).toList(),
        reason: group.id,
      );
      expect(
        rule.bands.map((b) => b.score).toList(),
        [0, 0.5, 1],
        reason: group.id,
      );
    }
  });

  test('score 0 offers the 0.5 and 1 serving bands', () {
    final result = service.recommend(groupId: 'wholegrain', score: 0);
    expect(result.isOk, isTrue);
    expect(result.current!.servingLabel, '< 1 serving/day');
    expect(result.period, MyMinddPeriod.daily);
    expect(result.direction, MyMinddDirection.eatMore);
    expect(result.maintainCurrent, isFalse);
    expect(
      result.recommended.map((b) => b.servingLabel),
      ['1–2 servings/day', '≥ 3 servings/day'],
    );
  });

  test('score 0.5 offers only the score 1 serving band', () {
    final result = service.recommend(groupId: 'wholegrain', score: 0.5);
    expect(result.isOk, isTrue);
    expect(result.current!.servingLabel, '1–2 servings/day');
    expect(
      result.recommended.map((b) => b.score),
      [1],
    );
    expect(result.recommended.single.servingLabel, '≥ 3 servings/day');
  });

  test('score 1 keeps the approved best band and does not invent a higher target', () {
    final result = service.recommend(groupId: 'green_leafy', score: 1);
    expect(result.isOk, isTrue);
    expect(result.maintainCurrent, isTrue);
    expect(result.current!.servingLabel, '≥ 1 serving/day');
    expect(result.recommended, hasLength(1));
    expect(result.recommended.single.servingLabel, '≥ 1 serving/day');
  });

  test('limit foods use the same score rule and their own serving text', () {
    final low = service.recommend(groupId: 'butter', score: 0);
    expect(low.direction, MyMinddDirection.limit);
    expect(low.current!.servingLabel, '> 2 tbsp/day');
    expect(
      low.recommended.map((b) => b.servingLabel),
      ['1–2 tbsp/day', '< 1 tbsp/day'],
    );

    final mid = service.recommend(groupId: 'fried', score: 0.5);
    expect(mid.period, MyMinddPeriod.weekly);
    expect(mid.current!.servingLabel, '1–3 servings/week');
    expect(mid.recommended.single.servingLabel, '< 1 serving/week');
  });

  test('every group returns current intake and a recommendation for scores 0 and 0.5', () {
    for (final rule in MyMinddScoringRules.groups) {
      for (final score in [0.0, 0.5]) {
        final result = service.recommend(groupId: rule.id, score: score);
        expect(result.isOk, isTrue, reason: '${rule.id} $score');
        expect(result.current, isNotNull);
        expect(result.recommended, isNotEmpty);
        expect(
          result.recommended.every((b) => b.score > score),
          isTrue,
          reason: '${rule.id} $score',
        );
      }
    }
  });

  test('missing, invalid, and unknown groups are rejected', () {
    final missing = service.recommend(groupId: 'fish', score: null);
    expect(missing.status, MyMinddRecommendationStatus.missingScore);
    expect(missing.current, isNull);
    expect(missing.recommended, isEmpty);

    final invalid = service.recommend(groupId: 'fish', score: 0.25);
    expect(invalid.status, MyMinddRecommendationStatus.invalidScore);

    final totalScore = service.recommend(groupId: 'fish', score: 8);
    expect(totalScore.status, MyMinddRecommendationStatus.invalidScore);

    final nan = service.recommend(groupId: 'fish', score: double.nan);
    expect(nan.status, MyMinddRecommendationStatus.invalidScore);

    final unknown = service.recommend(groupId: 'nuts', score: 0);
    expect(unknown.status, MyMinddRecommendationStatus.unsupportedGroup);
  });

  test('recommendAll marks groups that were not supplied as missing', () {
    final results = service.recommendAll({'wholegrain': 0, 'butter': 1});
    expect(results, hasLength(11));
    final wholegrain = results.firstWhere((r) => r.groupId == 'wholegrain');
    final butter = results.firstWhere((r) => r.groupId == 'butter');
    final fish = results.firstWhere((r) => r.groupId == 'fish');
    expect(wholegrain.isOk, isTrue);
    expect(butter.maintainCurrent, isTrue);
    expect(fish.status, MyMinddRecommendationStatus.missingScore);
  });

  test('UI catalogue uses the same recommendation targets', () {
    final group = MyMinddFoodGroup.byId('other_veg')!;
    final labels = group
        .recommendationsFor(0)
        .map((tier) => tier.servingLabel)
        .toList();
    expect(labels, ['1 to < 3 servings/day', '≥ 3 servings/day']);
    expect(group.recommendationsFor(2), isEmpty);
  });
}
