import 'package:flutter/material.dart';

import '../data/mymindd_food_groups.dart';
import '../services/mymindd_notification_service.dart';
import '../services/mymindd_plan_store.dart';
import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';

class MealReminderPage extends StatefulWidget {
  static const String routeName = '/meal-reminder';

  const MealReminderPage({super.key});

  @override
  State<MealReminderPage> createState() => _MealReminderPageState();
}

class _FoodChoice {
  final String groupId;
  final String name;
  final String serving;
  const _FoodChoice(this.groupId, this.name, this.serving);

  String get key => '$groupId::$name';
}

class _MealReminderPageState extends State<MealReminderPage> {
  static const _meals = ['Breakfast', 'Lunch', 'Dinner'];
  static const _days = [
    'Every day',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _times = [
    '7:00 AM',
    '8:00 AM',
    '12:00 PM',
    '1:00 PM',
    '6:00 PM',
    '7:00 PM',
  ];

  late final List<_FoodChoice> _foods;
  String _meal = 'Breakfast';
  String _day = 'Every day';
  String _time = '8:00 AM';
  late String _foodKey;
  late String _serving;

  @override
  void initState() {
    super.initState();
    final seen = <String>{};
    _foods = [
      for (final group in MyMinddFoodGroup.all)
        for (final example in [
          ...group.examples,
          ...group.additionalExamples,
        ])
          if (seen.add('${group.id}::${example.name}'))
            _FoodChoice(group.id, example.name, example.serving),
    ];
    _foodKey = _foods.first.key;
    _serving = _foods.first.serving;
    _load();
  }

  Future<void> _load() async {
    final saved = await MyMinddPlanStore.loadReminder();
    if (!mounted || saved == null) return;
    final match = _foods.where((food) => food.name == saved.food);
    setState(() {
      if (_meals.contains(saved.mealtime)) _meal = saved.mealtime;
      if (_days.contains(saved.day)) _day = saved.day;
      if (_times.contains(saved.time)) _time = saved.time;
      if (match.isNotEmpty) {
        _foodKey = match.first.key;
        _serving = saved.serving.isEmpty ? match.first.serving : saved.serving;
      }
    });
  }

  _FoodChoice get _food =>
      _foods.firstWhere((food) => food.key == _foodKey, orElse: () => _foods.first);

  List<String> get _servings {
    final values = _foods
        .where((food) => food.groupId == _food.groupId)
        .map((food) => food.serving)
        .toSet()
        .toList();
    if (!values.contains(_serving) && _serving.isNotEmpty) {
      values.insert(0, _serving);
    }
    return values;
  }

  Future<void> _save() async {
    await MyMinddPlanStore.saveReminder(
      MealReminder(
        mealtime: _meal,
        serving: _serving,
        food: _food.name,
        day: _day,
        time: _time,
      ),
    );
    final allowed = await MyMinddNotificationService.sync(askExactAlarm: true);
    if (!mounted) return;
    final message = allowed
        ? L10n.of().t(
            'Reminder saved. The phone will ring at this time.',
            'Peringatan disimpan. Telefon akan berbunyi pada waktu ini.',
          )
        : L10n.of().t(
            'Reminder saved. Please allow notifications so the phone can remind you.',
            'Peringatan disimpan. Sila benarkan pemberitahuan supaya telefon boleh mengingatkan anda.',
          );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sentence = MyMinddPhrases.reminder(
      mealtime: _meal,
      serving: _serving,
      food: _food.name,
    );
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: const Text(
          'Meal reminder',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD7E8F0)),
              boxShadow: GoalUi.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F4FA),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.alarm_rounded,
                        color: GoalUi.brand,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '$_day · $_time',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: GoalUi.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(sentence, style: GoalUi.bodyStrong),
                const SizedBox(height: 12),
                Text(
                  L10n.of().t(
                    'The phone will remind you at this time, even if MINDCARE is closed.',
                    'Telefon akan mengingatkan anda pada waktu ini, walaupun MINDCARE ditutup.',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: GoalUi.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  L10n.of().t(
                    'You will also get a reminder at 8:00 PM if you have not tracked your food.',
                    'Anda juga akan mendapat peringatan pada pukul 8:00 malam jika anda belum merekod makanan.',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: GoalUi.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _menu('Mealtime', _meal, _meals, (value) {
            setState(() => _meal = value);
          }),
          _menu('Food', _foodKey, _foods.map((food) => food.key).toList(),
              (value) {
            final next = _foods.firstWhere((food) => food.key == value);
            setState(() {
              _foodKey = value;
              _serving = next.serving;
            });
          }, labelOf: (value) {
            final food = _foods.firstWhere((item) => item.key == value);
            final group = MyMinddFoodGroup.byId(food.groupId);
            return '${food.name} · ${group?.name ?? ''}';
          }),
          _menu('Serving size', _serving, _servings, (value) {
            setState(() => _serving = value);
          }),
          _menu('Day', _day, _days, (value) {
            setState(() => _day = value);
          }),
          _menu('Time', _time, _times, (value) {
            setState(() => _time = value);
          }),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: GoalUi.brand,
              minimumSize: const Size.fromHeight(64),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              L10n.of().t('Save reminder', 'Simpan peringatan'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(
    String label,
    String value,
    List<String> items,
    ValueChanged<String> onChanged, {
    String Function(String value)? labelOf,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$label-${items.contains(value) ? value : items.first}'),
        initialValue: items.contains(value) ? value : items.first,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFD7E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFD7E8F0), width: 1.4),
          ),
        ),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: GoalUi.ink,
        ),
        items: [
          for (final item in items)
            DropdownMenuItem(
              value: item,
              child: Text(labelOf == null ? item : labelOf(item)),
            ),
        ],
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
      ),
    );
  }
}
