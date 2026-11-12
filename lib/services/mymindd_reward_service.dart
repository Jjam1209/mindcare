import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/mymindd_food_groups.dart';
import '../utils/test_state.dart';

/// Coins earned by daily MY-MINDD tracking, spent on the plant or Explore unlocks.
///
/// The feature note sets 5 coins for each tracked day. A day also earns 20
/// coins when at least one food-group score is higher than on the previous
/// tracked day. Each purchase costs 5 coins.
class MyMinddRewards {
  static const int coinsPerTrackedDay = 5;
  static const int coinsForPositiveChange = 20;
  static const int itemCost = 5;

  /// Watering on five different days grows the plant through four stages.
  static const int daysToGrow = 5;
  static const int watersPerFruit = 3;
  static const int maxFruits = 3;

  static const String menuPlan = 'menu_plan';
  static const String storageTips = 'storage_tips';
  static const String minddVideo = 'mymindd_video';

  final int trackedDays;
  final int positiveDays;
  final int waterings;
  final int feedings;
  final int careDays;
  final int fruits;
  final int fruitWaters;
  final int harvests;
  final String? plantType;
  final Set<String> unlocks;

  const MyMinddRewards({
    required this.trackedDays,
    required this.positiveDays,
    required this.waterings,
    required this.feedings,
    required this.careDays,
    required this.fruits,
    required this.fruitWaters,
    required this.harvests,
    required this.plantType,
    required this.unlocks,
  });

  /// Four stages across five watering days: seed, sprout, young, well grown.
  static int stageForCareDays(int days) {
    if (days <= 0) return 0;
    if (days < 3) return 1;
    if (days < 5) return 2;
    return 3;
  }

  bool get isWellGrown => careDays >= daysToGrow;

  int get earned =>
      trackedDays * coinsPerTrackedDay +
      positiveDays * coinsForPositiveChange +
      harvests * itemCost;

  int get spent => (waterings + feedings + unlocks.length) * itemCost;

  int get balance => earned - spent;

  bool isUnlocked(String id) => unlocks.contains(id);

  static String get _ic => ProgressState.icNumber ?? 'device';

  static Future<MyMinddRewards> load() async {
    final prefs = await SharedPreferences.getInstance();
    final prefix = 'mymindd_track_${_ic}_';
    final trackedDays =
        prefs.getKeys().where((key) => key.startsWith(prefix)).length;
    final waterings = prefs.getInt('mymindd_plant_water_$_ic') ?? 0;
    final feedings = prefs.getInt('mymindd_plant_fertilizer_$_ic') ?? 0;
    return MyMinddRewards(
      trackedDays: trackedDays,
      positiveDays: _positiveDays(prefs, prefix),
      waterings: waterings,
      feedings: feedings,
      careDays: await _careDays(prefs, waterings > 0),
      fruits: prefs.getInt('mymindd_plant_fruits_$_ic') ?? 0,
      fruitWaters: prefs.getInt('mymindd_plant_fruit_waters_$_ic') ?? 0,
      harvests: prefs.getInt('mymindd_plant_harvests_$_ic') ?? 0,
      plantType: prefs.getString('mymindd_plant_type_$_ic'),
      unlocks: (prefs.getStringList('mymindd_unlocks_$_ic') ?? const [])
          .toSet(),
    );
  }

  static Future<void> choosePlant(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymindd_plant_type_$_ic', type);
  }

  static String _dayStamp(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  /// One growth day per calendar day of watering.
  static Future<int> _careDays(SharedPreferences prefs, bool alreadyCared) async {
    final key = 'mymindd_plant_days_$_ic';
    final saved = prefs.getStringList(key);
    if (saved != null) return saved.length;
    if (!alreadyCared) return 0;
    final today = [_dayStamp(DateTime.now())];
    await prefs.setStringList(key, today);
    return today.length;
  }

  static Future<void> _rememberCareDay(SharedPreferences prefs) async {
    final key = 'mymindd_plant_days_$_ic';
    final days = prefs.getStringList(key) ?? <String>[];
    final stamp = _dayStamp(DateTime.now());
    if (days.contains(stamp)) return;
    days.add(stamp);
    await prefs.setStringList(key, days);
  }

  static Map<String, int> _servingsOf(String? raw) {
    if (raw == null) return const {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const {};
    final servings = <String, int>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is num) {
        servings[entry.key.toString()] = value.round().clamp(0, 3);
      }
    }
    return servings;
  }

  /// One award per day when any shared food group scores higher than last time.
  static int _positiveDays(SharedPreferences prefs, String prefix) {
    final keys = prefs
        .getKeys()
        .where((key) => key.startsWith(prefix))
        .toList()
      ..sort();
    var count = 0;
    Map<String, int>? previous;
    for (final key in keys) {
      final today = _servingsOf(prefs.getString(key));
      if (previous != null) {
        var improved = false;
        for (final id in today.keys) {
          final before = previous[id];
          if (before == null) continue;
          final group = MyMinddFoodGroup.byId(id);
          if (group == null) continue;
          if (group.scoreForServings(today[id]!) >
              group.scoreForServings(before)) {
            improved = true;
          }
        }
        if (improved) count++;
      }
      previous = today;
    }
    return count;
  }

  static Future<MyMinddRewards?> buyCare(String kind) async {
    final current = await load();
    final prefs = await SharedPreferences.getInstance();
    if (kind == 'fertilizer') {
      if (current.feedings > 0) return current;
    } else if (current.isWellGrown && current.fruits >= maxFruits) {
      return current;
    } else if (!current.isWellGrown && _listHasToday(prefs)) {
      return current;
    }
    if (current.balance < itemCost) return null;
    if (kind == 'water') {
      await prefs.setInt('mymindd_plant_water_$_ic', current.waterings + 1);
      if (current.isWellGrown) {
        var towardFruit = current.fruitWaters + 1;
        var fruits = current.fruits;
        if (towardFruit >= watersPerFruit && fruits < maxFruits) {
          fruits += 1;
          towardFruit = 0;
        }
        await prefs.setInt('mymindd_plant_fruit_waters_$_ic', towardFruit);
        await prefs.setInt('mymindd_plant_fruits_$_ic', fruits);
      } else {
        await _rememberCareDay(prefs);
      }
    } else {
      await prefs.setInt(
        'mymindd_plant_fertilizer_$_ic',
        current.feedings + 1,
      );
    }
    return load();
  }

  static bool _listHasToday(SharedPreferences prefs) {
    final saved = prefs.getStringList('mymindd_plant_days_$_ic') ?? const [];
    return saved.contains(_dayStamp(DateTime.now()));
  }

  static Future<MyMinddRewards?> harvestFruit() async {
    final current = await load();
    if (current.fruits <= 0) return null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mymindd_plant_fruits_$_ic', current.fruits - 1);
    await prefs.setInt('mymindd_plant_harvests_$_ic', current.harvests + 1);
    return load();
  }

  static Future<MyMinddRewards?> unlock(String id) async {
    final current = await load();
    if (current.isUnlocked(id)) return current;
    if (current.balance < itemCost) return null;
    final prefs = await SharedPreferences.getInstance();
    final next = {...current.unlocks, id}.toList();
    await prefs.setStringList('mymindd_unlocks_$_ic', next);
    return load();
  }
}
