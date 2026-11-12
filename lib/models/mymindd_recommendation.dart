/// Pure data for MY-MINDD serving recommendations.
/// Serving labels come from the approved MY-MINDD reference tables.
/// This file does not depend on Flutter.

enum MyMinddPeriod { daily, weekly }

enum MyMinddDirection { eatMore, limit }

enum MyMinddRecommendationStatus {
  ok,
  missingScore,
  invalidScore,
  unsupportedGroup,
}

class MyMinddServingBand {
  final double score;
  final String servingLabel;

  const MyMinddServingBand({
    required this.score,
    required this.servingLabel,
  });
}

class MyMinddFoodGroupRule {
  final String id;
  final String name;
  final MyMinddPeriod period;
  final MyMinddDirection direction;

  /// Ordered bands for scores 0, 0.5, and 1.
  final List<MyMinddServingBand> bands;

  const MyMinddFoodGroupRule({
    required this.id,
    required this.name,
    required this.period,
    required this.direction,
    required this.bands,
  });

  MyMinddServingBand? bandForScore(double score) {
    for (final band in bands) {
      if ((band.score - score).abs() < 0.001) return band;
    }
    return null;
  }
}

/// One approved current score and the target scores to offer for it.
class MyMinddScoreRule {
  final double score;
  final List<double> targets;

  /// True when the reference sheet has no higher band than [score].
  final bool maintainCurrent;

  const MyMinddScoreRule({
    required this.score,
    required this.targets,
    this.maintainCurrent = false,
  });
}

/// Which target scores to offer for a known current score.
///
/// Approved rule from the MY-MINDD goal sheet:
/// - score 0 → offer the servings for score 0.5 and score 1
/// - score 0.5 → offer the serving for score 1
///
/// Score 1 has no higher approved band, so the recommendation is to
/// keep that same serving.
class MyMinddRecommendationPolicy {
  final List<MyMinddScoreRule> rules;

  const MyMinddRecommendationPolicy({required this.rules});

  static const MyMinddRecommendationPolicy standard =
      MyMinddRecommendationPolicy(
    rules: [
      MyMinddScoreRule(score: 0, targets: [0.5, 1]),
      MyMinddScoreRule(score: 0.5, targets: [1]),
      MyMinddScoreRule(score: 1, targets: [1], maintainCurrent: true),
    ],
  );

  MyMinddScoreRule? ruleFor(double score) {
    for (final rule in rules) {
      if ((rule.score - score).abs() < 0.001) return rule;
    }
    return null;
  }
}

class MyMinddRecommendation {
  final String groupId;
  final MyMinddRecommendationStatus status;
  final String? message;
  final MyMinddPeriod? period;
  final MyMinddDirection? direction;
  final MyMinddServingBand? current;
  final List<MyMinddServingBand> recommended;
  final bool maintainCurrent;

  const MyMinddRecommendation({
    required this.groupId,
    required this.status,
    this.message,
    this.period,
    this.direction,
    this.current,
    this.recommended = const [],
    this.maintainCurrent = false,
  });

  bool get isOk => status == MyMinddRecommendationStatus.ok;
}
