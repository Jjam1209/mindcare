import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/test_state.dart';

/// Lines from the feature note. Wording stays as written.
class MyMinddPhrases {
  static const String recipeShare =
      'I found a recipe that good for brain health! Let’s try!';
  static const String shoppingShare =
      'Hi son/ daughter, can you help dad/mum to buy these brain-healthy food?';

  static String reminder({
    required String mealtime,
    required String serving,
    required String food,
  }) {
    return 'During $mealtime, I will have $serving of $food.';
  }
}

class MealReminder {
  final String mealtime;
  final String serving;
  final String food;
  final String day;
  final String time;

  const MealReminder({
    required this.mealtime,
    required this.serving,
    required this.food,
    required this.day,
    required this.time,
  });

  String get sentence => MyMinddPhrases.reminder(
        mealtime: mealtime,
        serving: serving,
        food: food,
      );

  static const List<String> weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Hour and minute on a 24-hour clock, read from the saved time label.
  ({int hour, int minute})? get clock {
    final match = RegExp(r'^(\d{1,2}):(\d{2}) (AM|PM)$').firstMatch(time);
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour < 1 || hour > 12 || minute < 0 || minute > 59) return null;
    final pm = match.group(3) == 'PM';
    if (pm && hour < 12) hour += 12;
    if (!pm && hour == 12) hour = 0;
    return (hour: hour, minute: minute);
  }

  /// True when today is the chosen day and the clock has reached the set time.
  bool isDue(DateTime now) {
    if (day != 'Every day') {
      if (day != weekdays[now.weekday - 1]) return false;
    }
    final parts = clock;
    if (parts == null) return true;
    final when = DateTime(now.year, now.month, now.day, parts.hour, parts.minute);
    return !now.isBefore(when);
  }

  /// The next clock time this reminder should ring. Null when the time cannot be read.
  DateTime? nextOccurrence(DateTime now) {
    final parts = clock;
    if (parts == null) return null;
    var when = DateTime(now.year, now.month, now.day, parts.hour, parts.minute);
    if (!when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    if (day == 'Every day') return when;
    final index = weekdays.indexOf(day);
    if (index < 0) return null;
    final weekday = index + 1;
    while (when.weekday != weekday) {
      when = when.add(const Duration(days: 1));
    }
    return when;
  }

  Map<String, String> toJson() => {
        'mealtime': mealtime,
        'serving': serving,
        'food': food,
        'day': day,
        'time': time,
      };

  factory MealReminder.fromJson(Map<String, dynamic> json) {
    return MealReminder(
      mealtime: json['mealtime'] as String? ?? 'Breakfast',
      serving: json['serving'] as String? ?? '',
      food: json['food'] as String? ?? '',
      day: json['day'] as String? ?? 'Every day',
      time: json['time'] as String? ?? '8:00 AM',
    );
  }
}

/// Saved recipes, shopping items, and the optional meal reminder.
class MyMinddPlanStore {
  static String get _ic => ProgressState.icNumber ?? 'device';

  static String ref(String groupId, String title) => '$groupId::$title';

  static Future<Set<String>> savedKeys() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('mymindd_saved_recipes_$_ic') ?? const [])
        .toSet();
  }

  static Future<bool> isSaved(String groupId, String title) async {
    final keys = await savedKeys();
    return keys.contains(ref(groupId, title));
  }

  /// Returns true when the recipe is saved after the tap.
  static Future<bool> toggleSaved(String groupId, String title) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'mymindd_saved_recipes_$_ic';
    final list = prefs.getStringList(key) ?? <String>[];
    final id = ref(groupId, title);
    if (list.contains(id)) {
      list.remove(id);
      await prefs.setStringList(key, list);
      return false;
    }
    list.add(id);
    await prefs.setStringList(key, list);
    return true;
  }

  static Future<List<String>> shoppingItems() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('mymindd_shopping_$_ic') ?? <String>[];
  }

  static Future<void> addShoppingItem(String item) async {
    final text = item.trim();
    if (text.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'mymindd_shopping_$_ic';
    final list = prefs.getStringList(key) ?? <String>[];
    if (list.contains(text)) return;
    list.add(text);
    await prefs.setStringList(key, list);
  }

  static Future<void> removeShoppingItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'mymindd_shopping_$_ic';
    final list = prefs.getStringList(key) ?? <String>[];
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    await prefs.setStringList(key, list);
  }

  static Future<MealReminder?> loadReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mymindd_reminder_$_ic');
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    return MealReminder.fromJson(decoded.cast<String, dynamic>());
  }

  static Future<void> saveReminder(MealReminder reminder) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'mymindd_reminder_$_ic',
      jsonEncode(reminder.toJson()),
    );
  }
}
