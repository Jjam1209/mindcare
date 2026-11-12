/// Health Tips Service
/// Generates personalized health tips based on user data
/// Follows the format from the provided images

import 'package:flutter/material.dart';
import '../data/local/db.dart';
import '../utils/l10n.dart';

class HealthTip {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  HealthTip({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class HealthTipsService {
  /// Get personalized health tips based on user data
  static Future<List<HealthTip>> getPersonalizedTips({
    required LifestyleDataData? lifestyle,
    required HistoryDataData? history,
    required AntropometriDataData? antropometri,
    required List<AssessmentWithBreakdown> assessments,
  }) async {
    final List<HealthTip> tips = [];

    final l10n = L10n.of();

    // 1. Smoking
    final smokingStatus = lifestyle?.smokingStatus ?? 'Tidak';
    if (smokingStatus == 'Smoker' || smokingStatus == 'Ya') {
      tips.add(HealthTip(
        title: l10n.stopSmoking,
        description: l10n.stopSmokingDesc,
        icon: Icons.smoke_free,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainSmoking,
        description: l10n.maintainSmokingDesc,
        icon: Icons.smoke_free,
        color: Colors.green,
      ));
    }

    // 2. Alcohol consumption
    final alcoholConsumption = lifestyle?.alcoholConsumption ?? 'Tidak';
    if (alcoholConsumption == 'Yes' || alcoholConsumption == 'Ya') {
      tips.add(HealthTip(
        title: l10n.stopAlcohol,
        description: l10n.stopAlcoholDesc,
        icon: Icons.wine_bar,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainAlcohol,
        description: l10n.maintainAlcoholDesc,
        icon: Icons.wine_bar,
        color: Colors.green,
      ));
    }

    // 3. Social Activity
    final socialActivity = lifestyle?.socialActivity;
    if (socialActivity == 'Not Regular' ||
        socialActivity == 'Never' ||
        socialActivity == 'Tidak pernah') {
      tips.add(HealthTip(
        title: l10n.improveSocialActivity,
        description: l10n.improveSocialActivityDesc,
        icon: Icons.group,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainSocialActivity,
        description: l10n.maintainSocialActivityDesc,
        icon: Icons.group,
        color: Colors.green,
      ));
    }

    // 4. Physical Activity
    final physicalActivity = lifestyle?.physicalActivity;
    if (physicalActivity == 'Not Regular' ||
        physicalActivity == 'Never' ||
        physicalActivity == 'Tidak pernah') {
      tips.add(HealthTip(
        title: l10n.improvePhysicalActivity,
        description: l10n.improvePhysicalActivityDesc,
        icon: Icons.fitness_center,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainPhysicalActivity,
        description: l10n.maintainPhysicalActivityDesc,
        icon: Icons.fitness_center,
        color: Colors.green,
      ));
    }

    // 5. Hypertension
    final hypertension = history?.hypertension;
    if (hypertension == 'Yes' || hypertension == 'Ya') {
      tips.add(HealthTip(
        title: l10n.improveHypertension,
        description: l10n.improveHypertensionDesc,
        icon: Icons.bloodtype,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainHypertension,
        description: l10n.maintainHypertensionDesc,
        icon: Icons.bloodtype,
        color: Colors.green,
      ));
    }

    // 6. Hyperlipidemia
    final hyperlipidemia = history?.hyperlipidemia;
    if (hyperlipidemia == 'Yes' || hyperlipidemia == 'Ya') {
      tips.add(HealthTip(
        title: l10n.improveHyperlipidemia,
        description: l10n.improveHyperlipidemiaDesc,
        icon: Icons.local_hospital,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainHyperlipidemia,
        description: l10n.maintainHyperlipidemiaDesc,
        icon: Icons.local_hospital,
        color: Colors.green,
      ));
    }

    // 7. Diabetes
    final diabetes = history?.diabetes;
    if (diabetes == 'Yes' || diabetes == 'Ya') {
      tips.add(HealthTip(
        title: l10n.improveDiabetes,
        description: l10n.improveDiabetesDesc,
        icon: Icons.bolt,
        color: Colors.red,
      ));
    } else {
      tips.add(HealthTip(
        title: l10n.maintainDiabetes,
        description: l10n.maintainDiabetesDesc,
        icon: Icons.bolt,
        color: Colors.green,
      ));
    }

    // 8. BMI - Based on Malaysian BMI Range Guide
    // Underweight: < 22, Normal: 22-27, Overweight: > 27
    final bmi = antropometri?.bmi;
    if (bmi != null) {
      if (bmi < 22 || bmi > 27) {
        // Underweight or Overweight - show improve tip
        tips.add(HealthTip(
          title: l10n.improveBmi,
          description: l10n.improveBmiDesc,
          icon: Icons.monitor_weight,
          color: Colors.red,
        ));
      } else {
        // Normal BMI (22-27) - show maintain tip
        tips.add(HealthTip(
          title: l10n.maintainBmi,
          description: l10n.maintainBmiDesc,
          icon: Icons.monitor_weight,
          color: Colors.green,
        ));
      }
    }

    // 9. GDS (Depression Score)
    try {
      final gdsAssessment =
          assessments.firstWhere((a) => a.assessment.kind == 'GDS');
      final gdsScore = gdsAssessment.assessment.score.toInt();
      if (gdsScore > 5) {
        tips.add(HealthTip(
          title: l10n.improveGds,
          description: l10n.improveGdsDesc,
          icon: Icons.psychology,
          color: Colors.red,
        ));
      } else {
        tips.add(HealthTip(
          title: l10n.maintainGds,
          description: l10n.maintainGdsDesc,
          icon: Icons.psychology,
          color: Colors.green,
        ));
      }
    } catch (e) {
      // GDS assessment not found
    }

    // 10. IADL/ADL
    try {
      final iadlAssessment =
          assessments.firstWhere((a) => a.assessment.kind == 'IADL');
      final adlAssessment =
          assessments.firstWhere((a) => a.assessment.kind == 'ADL');
      final iadlScore = iadlAssessment.assessment.score.toInt();
      final iadlMax = iadlAssessment.assessment.maxScore.toInt();
      final adlScore = adlAssessment.assessment.score.toInt();
      final adlMax = adlAssessment.assessment.maxScore.toInt();

      if (iadlScore < iadlMax || adlScore < adlMax) {
        tips.add(HealthTip(
          title: l10n.improveIadlAdl,
          description: l10n.improveIadlAdlDesc,
          icon: Icons.accessibility_new,
          color: Colors.red,
        ));
      } else {
        tips.add(HealthTip(
          title: l10n.maintainIadlAdl,
          description: l10n.maintainIadlAdlDesc,
          icon: Icons.accessibility_new,
          color: Colors.green,
        ));
      }
    } catch (e) {
      // IADL/ADL assessment not found
    }

    // 11. MY-MINDD Diet Score
    try {
      final myMinddAssessment =
          assessments.firstWhere((a) => a.assessment.kind == 'MYMINDD');
      final dietScore = myMinddAssessment.assessment.score;
      if (dietScore < 7.0) {
        tips.add(HealthTip(
          title: l10n.improveMyMinddScore,
          description: l10n.improveMyMinddScoreDesc,
          icon: Icons.restaurant,
          color: Colors.red,
        ));
      } else {
        tips.add(HealthTip(
          title: l10n.maintainMyMinddScore,
          description: l10n.maintainMyMinddScoreDesc,
          icon: Icons.restaurant,
          color: Colors.green,
        ));
      }
    } catch (e) {
      // MYMINDD assessment not found
    }

    return tips;
  }
}
