import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class WellnessJourneyService {
  static const String _choiceKey = 'wellness_recommendation_choice';
  static const String _challengeStartKey = 'wellness_challenge_start';
  static const String _mealDateKey = 'wellness_meal_date';
  static const String _mealChecksKey = 'wellness_meal_checks';
  static const String _gardenStreakKey = 'wellness_garden_streak';
  static const String _gardenLastWateredKey = 'wellness_garden_last_watered';
  static const String _eatLessTrackDateKey = 'wellness_eat_less_track_date';
  static const String _eatLessTrackChecksKey = 'wellness_eat_less_track_checks';

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static Future<void> startChallengeIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_challengeStartKey) == null) {
      await prefs.setString(_challengeStartKey, DateTime.now().toIso8601String());
    }
  }

  static Future<int> challengeDay() async {
    final prefs = await SharedPreferences.getInstance();
    final startRaw = prefs.getString(_challengeStartKey);
    if (startRaw == null) return 1;
    final start = DateTime.tryParse(startRaw);
    if (start == null) return 1;
    return DateTime.now().difference(start).inDays + 1;
  }

  static Future<void> setRecommendationChoice(String choice) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_choiceKey, choice);
  }

  static Future<String?> getRecommendationChoice() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_choiceKey);
  }

  static Future<Map<String, bool>> getMealChecksForToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDate = prefs.getString(_mealDateKey);

    if (storedDate != today) {
      await prefs.setString(_mealDateKey, today);
      await prefs.setString(_mealChecksKey, jsonEncode(<String, bool>{}));
      return <String, bool>{};
    }

    final raw = prefs.getString(_mealChecksKey);
    if (raw == null || raw.isEmpty) return <String, bool>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, bool>{};
    return decoded.map((key, value) => MapEntry(key.toString(), value == true));
  }

  static Future<void> setMealChecked(String mealId, bool checked) async {
    final prefs = await SharedPreferences.getInstance();
    final todayMap = await getMealChecksForToday();
    todayMap[mealId] = checked;
    await prefs.setString(_mealChecksKey, jsonEncode(todayMap));
  }

  static Future<int> completedMealsCount() async {
    final map = await getMealChecksForToday();
    return map.values.where((v) => v).length;
  }

  /// Daily "eat less" meal-slot tracking (UI placeholder until recommendation API).
  static Future<Map<String, bool>> getEatLessTrackForToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDate = prefs.getString(_eatLessTrackDateKey);

    if (storedDate != today) {
      await prefs.setString(_eatLessTrackDateKey, today);
      await prefs.setString(_eatLessTrackChecksKey, jsonEncode(<String, bool>{}));
      return <String, bool>{};
    }

    final raw = prefs.getString(_eatLessTrackChecksKey);
    if (raw == null || raw.isEmpty) return <String, bool>{};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, bool>{};
    return decoded.map((key, value) => MapEntry(key.toString(), value == true));
  }

  static Future<void> setEatLessTracked(String itemId, bool tracked) async {
    final prefs = await SharedPreferences.getInstance();
    final map = await getEatLessTrackForToday();
    map[itemId] = tracked;
    await prefs.setString(_eatLessTrackChecksKey, jsonEncode(map));
  }

  static Future<int> eatLessTrackedCount() async {
    final map = await getEatLessTrackForToday();
    return map.values.where((v) => v).length;
  }

  static Future<int> getGardenStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_gardenStreakKey) ?? 3;
  }

  static Future<String?> getLastWateredDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_gardenLastWateredKey);
  }

  static Future<bool> canWaterToday() async {
    final last = await getLastWateredDate();
    return last != _todayKey();
  }

  static Future<int> waterPlantToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final last = prefs.getString(_gardenLastWateredKey);
    var streak = prefs.getInt(_gardenStreakKey) ?? 3;

    if (last == today) {
      return streak;
    }

    if (last != null) {
      final lastDate = DateTime.tryParse(last);
      final now = DateTime.now();
      if (lastDate != null) {
        final days = DateTime(now.year, now.month, now.day)
            .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
            .inDays;
        if (days > 1) {
          streak = 1;
        } else {
          streak += 1;
        }
      } else {
        streak += 1;
      }
    } else {
      streak += 1;
    }

    await prefs.setInt(_gardenStreakKey, streak);
    await prefs.setString(_gardenLastWateredKey, today);
    return streak;
  }
}
