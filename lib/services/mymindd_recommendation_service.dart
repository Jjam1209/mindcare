import '../data/mymindd_scoring_rules.dart';
import '../models/mymindd_recommendation.dart';

/// Turns a per-food-group MY-MINDD score into the approved serving bands.
///
/// Input score is the item score for one food group: 0, 0.5, or 1.
/// The total MY-MINDD score (0–11) is not used here. The reference sheet
/// does not map that total onto a serving recommendation.
class MyMinddRecommendationService {
  final List<MyMinddFoodGroupRule> rules;
  final MyMinddRecommendationPolicy policy;

  const MyMinddRecommendationService({
    this.rules = MyMinddScoringRules.groups,
    this.policy = MyMinddRecommendationPolicy.standard,
  });

  MyMinddRecommendation recommend({
    required String groupId,
    required double? score,
  }) {
    final rule = _rule(groupId);
    if (rule == null) {
      return MyMinddRecommendation(
        groupId: groupId,
        status: MyMinddRecommendationStatus.unsupportedGroup,
        message: 'Food group "$groupId" is not in the MY-MINDD reference list.',
      );
    }

    if (score == null) {
      return MyMinddRecommendation(
        groupId: groupId,
        status: MyMinddRecommendationStatus.missingScore,
        message: 'No MY-MINDD score was provided for ${rule.name}.',
        period: rule.period,
        direction: rule.direction,
      );
    }

    final scoreRule = policy.ruleFor(score);
    if (score.isNaN || score.isInfinite || scoreRule == null) {
      return MyMinddRecommendation(
        groupId: groupId,
        status: MyMinddRecommendationStatus.invalidScore,
        message:
            'Score $score is not an approved MY-MINDD item score. Use 0, 0.5, or 1.',
        period: rule.period,
        direction: rule.direction,
      );
    }

    final current = rule.bandForScore(score);
    final targetScores = scoreRule.targets;
    if (current == null) {
      return MyMinddRecommendation(
        groupId: groupId,
        status: MyMinddRecommendationStatus.invalidScore,
        message: 'Score $score has no approved serving band for ${rule.name}.',
        period: rule.period,
        direction: rule.direction,
      );
    }

    final recommended = <MyMinddServingBand>[];
    for (final target in targetScores) {
      final band = rule.bandForScore(target);
      if (band == null) {
        return MyMinddRecommendation(
          groupId: groupId,
          status: MyMinddRecommendationStatus.invalidScore,
          message:
              'Approved target score $target has no serving band for ${rule.name}.',
          period: rule.period,
          direction: rule.direction,
          current: current,
        );
      }
      recommended.add(band);
    }

    return MyMinddRecommendation(
      groupId: groupId,
      status: MyMinddRecommendationStatus.ok,
      period: rule.period,
      direction: rule.direction,
      current: current,
      recommended: recommended,
      maintainCurrent: scoreRule.maintainCurrent,
    );
  }

  /// One result per known food group.
  /// [scores] may omit a group; that group is returned as missing.
  List<MyMinddRecommendation> recommendAll(Map<String, double?> scores) {
    return [
      for (final rule in rules)
        recommend(groupId: rule.id, score: scores[rule.id]),
    ];
  }

  MyMinddFoodGroupRule? _rule(String id) {
    for (final rule in rules) {
      if (rule.id == id) return rule;
    }
    return null;
  }
}
