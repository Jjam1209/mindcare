import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mymindd_food_groups.dart';
import '../utils/l10n.dart';
import '../services/mymindd_reward_service.dart';
import '../utils/test_state.dart';
import '../widgets/food_group_icon.dart';
import '../widgets/main_bottom_nav.dart';
import 'goal_setting_page.dart';

/// Seven-day view of saved daily servings, the motivation line, today's score, and tracking coins.
class ProgressPage extends StatefulWidget {
  static const String routeName = '/progress';

  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  static const Map<String, String> _motivationLines = {
    'I want to live with dignity and independence.':
        'Every healthy choice helps you stay independent.',
    'I want to protect my memory for my family.':
        'You are taking steps to protect your memory for the people you love.',
    'I want to stay sharp and make my own decisions.':
        'Keep going—your choices today support a sharper mind.',
    'I want to keep doing the activities I enjoy.':
        'Good progress! Stay healthy so you can keep doing what you enjoy.',
    'I want to stay healthy and enjoy more meaningful time with my loved ones.':
        'Each small step brings you closer to more meaningful time with your loved ones.',
  };

  bool _ready = false;
  String? _motivationLine;
  bool _todayTracked = false;
  int _earned = 0;
  int _spent = 0;
  int _balance = 0;
  int _waterings = 0;
  int _feedings = 0;
  int _careDays = 0;
  int _fruits = 0;
  int _fruitWaters = 0;
  String? _plantType;

  /// Seven dates, oldest first. A null cell means that day was not logged.
  final List<DateTime> _days = [];
  final Map<String, List<int?>> _week = {
    for (final group in MyMinddFoodGroup.all) group.id: List<int?>.filled(7, null),
  };

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    for (var i = 6; i >= 0; i--) {
      _days.add(start.subtract(Duration(days: i)));
    }
    _load();
  }

  String _ic() => ProgressState.icNumber ?? 'device';

  String _keyFor(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return 'mymindd_track_${_ic()}_${day.year}-$month-$date';
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final motivation = prefs.getString('smart_goal_motivation');
    _motivationLine = _motivationLines[motivation];

    for (var i = 0; i < _days.length; i++) {
      final raw = prefs.getString(_keyFor(_days[i]));
      if (raw == null) continue;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) continue;
      for (final group in MyMinddFoodGroup.all) {
        final value = decoded[group.id];
        if (value is num) {
          _week[group.id]![i] = value.round().clamp(0, 3);
        }
      }
    }
    _todayTracked = prefs.getString(_keyFor(_days.last)) != null;
    final rewards = await MyMinddRewards.load();
    _earned = rewards.earned;
    _spent = rewards.spent;
    _balance = rewards.balance;
    _waterings = rewards.waterings;
    _feedings = rewards.feedings;
    _careDays = rewards.careDays;
    _fruits = rewards.fruits;
    _fruitWaters = rewards.fruitWaters;
    _plantType = rewards.plantType;

    if (!mounted) return;
    setState(() => _ready = true);
  }

  int get _plantStage => MyMinddRewards.stageForCareDays(_careDays);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FA),
      appBar: AppBar(
        title: const Text(
          'Progress',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 23),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              if (!_ready)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                _motivationCard(),
                const SizedBox(height: 12),
                _coinCard(),
                const SizedBox(height: 12),
                _plantCard(),
                if (!_todayTracked) ...[
                  const SizedBox(height: 12),
                  _trackReminder(),
                ],
                const SizedBox(height: 12),
                _scoreCard(),
                const SizedBox(height: 18),
                const Text(
                  'Last 7 days',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  L10n.of().t(
                    'Each number is the servings you logged. A dash means that day was not saved.',
                    'Setiap nombor ialah hidangan yang direkod. Tanda sempang bermaksud hari itu belum disimpan.',
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                _dayHeader(),
                const SizedBox(height: 8),
                ...MyMinddFoodGroup.all.map(_groupRow),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      GoalSettingPage.routeName,
                      arguments: true,
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: _brand,
                    minimumSize: const Size.fromHeight(58),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Set a new goal',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
            ),
          ),
          const MainBottomNav(currentIndex: 3),
        ],
      ),
    );
  }

  Widget _motivationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: Text(
        _motivationLine ??
            'Choose a reason in Smart Goal to see your progress message.',
        style: const TextStyle(
          fontSize: 20,
          height: 1.35,
          fontWeight: FontWeight.w800,
          color: _ink,
        ),
      ),
    );
  }

  Widget _coinCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of().t(
              '$_balance coins left',
              '$_balance syiling tinggal',
            ),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: _ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            L10n.of().t(
              '$_earned earned · $_spent spent',
              '$_earned diperoleh · $_spent digunakan',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            L10n.of().t(
              'You earn 5 coins for each day you record food on Track. The same day is counted once. A day earns 20 more coins when a food-group score is higher than the last day you tracked. A harvested fruit also earns 5 coins.',
              'Anda dapat 5 syiling untuk setiap hari anda merekod makanan di Jejak. Hari yang sama dikira sekali. Satu hari dapat 20 syiling lagi apabila skor kumpulan makanan naik berbanding hari jejak yang lepas. Buah yang dituai juga memberi 5 syiling.',
            ),
            style: const TextStyle(
              fontSize: 18,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _plantCard() {
    final malay = Language.code == 'ms';
    const stagesEn = ['Seed', 'Sprout', 'Young Plant', 'Well Grown'];
    const stagesMs = ['Benih', 'Tunas', 'Pokok Muda', 'Pokok Subur'];
    const icons = [
      Icons.spa_outlined,
      Icons.eco_outlined,
      Icons.park_rounded,
      Icons.yard_rounded,
    ];
    final stageName = (malay ? stagesMs : stagesEn)[_plantStage];
    final chosen = _plantType != null && _plantType!.isNotEmpty;
    final plantName = switch (_plantType) {
      'banana' => malay ? 'Pisang' : 'Banana',
      'papaya' => malay ? 'Betik' : 'Papaya',
      'orange' => malay ? 'Oren' : 'Orange',
      _ => '',
    };
    final dayCount = _careDays > MyMinddRewards.daysToGrow
        ? MyMinddRewards.daysToGrow
        : _careDays;
    final title = chosen ? '$plantName · $stageName' : stageName;
    final detail = !chosen
        ? L10n.of().t(
            'Choose an orange, banana, or papaya on Home.',
            'Pilih oren, pisang, atau betik di Home.',
          )
        : _careDays >= MyMinddRewards.daysToGrow
            ? L10n.of().t(
                'Waters toward the next fruit: $_fruitWaters of 3 · Fruits $_fruits of 3',
                'Air untuk buah seterusnya: $_fruitWaters daripada 3 · Buah $_fruits daripada 3',
              )
            : L10n.of().t(
                'Day $dayCount of ${MyMinddRewards.daysToGrow}',
                'Hari $dayCount daripada ${MyMinddRewards.daysToGrow}',
              );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icons[_plantStage], color: _accent, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (chosen && _plantPhrase != null) ...[
            const SizedBox(height: 10),
            Text(
              _plantPhrase!,
              style: const TextStyle(
                fontSize: 18,
                height: 1.35,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            L10n.of().t(
              'Water, feed, and harvest this plant on Home.',
              'Siram, baja, dan tuai pokok ini di Home.',
            ),
            style: const TextStyle(
              fontSize: 18,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/home');
            },
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              minimumSize: const Size.fromHeight(58),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              L10n.of().t('Open Home', 'Buka Home'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  String? get _plantPhrase {
    if (_waterings == 0) return 'Your plant need water today!';
    if (_feedings == 0) {
      return 'Your plant is hungry, let’s feed it with fertilizer!';
    }
    return null;
  }

  Widget _trackReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'You have not tracked your food today.',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            L10n.of().t(
              'The phone will remind you at 8:00 PM.',
              'Telefon akan mengingatkan anda pada pukul 8:00 malam.',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreCard() {
    final logged = <({MyMinddFoodGroup group, double score})>[];
    double total = 0;
    for (final group in MyMinddFoodGroup.all) {
      final servings = _week[group.id]!.last;
      if (servings == null) continue;
      final score = group.scoreForServings(servings);
      total += score;
      logged.add((group: group, score: score));
    }
    final totalText = total == total.roundToDouble()
        ? total.round().toString()
        : total.toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFD7E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of().t('Today’s MY-MINDD Score', 'Skor MY-MINDD Hari Ini'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F4FA),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(
                  logged.isEmpty ? '–' : totalText,
                  style: const TextStyle(
                    fontSize: 40,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: _brand,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  logged.isEmpty
                      ? L10n.of().t(
                          'Track today, then the score for each logged food group appears here.',
                          'Rekod hari ini, kemudian skor setiap kumpulan makanan dipaparkan di sini.',
                        )
                      : L10n.of().t(
                          'Score from the food you logged today',
                          'Skor daripada makanan yang direkod hari ini',
                        ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
          if (logged.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final item in logged) ...[
              _scoreRow(item.group, item.score),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }

  Widget _scoreRow(MyMinddFoodGroup group, double score) {
    final tier = group.tierForScore(score);
    final label = score == score.roundToDouble()
        ? score.round().toString()
        : score.toString();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FBFD),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FoodGroupIcon(group: group, size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tier.servingLabel,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3E5A68),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tier.color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: tier.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayHeader() {
    const english = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const malay = ['Isn', 'Sel', 'Rab', 'Kha', 'Jum', 'Sab', 'Ahd'];
    final names = Language.code == 'ms' ? malay : english;
    final today = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          for (final day in _days)
            Expanded(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      names[day.weekday - 1],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: day.day == today.day && day.month == today.month
                            ? _brand
                            : _ink,
                      ),
                    ),
                  ),
                  Text(
                    '${day.day}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: day.day == today.day && day.month == today.month
                          ? _brand
                          : _ink,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _groupRow(MyMinddFoodGroup group) {
    final values = _week[group.id] ?? List<int?>.filled(7, null);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE4EEF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final value in values)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: value == null
                          ? const Color(0xFFF3F6F8)
                          : _brand.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      value == null ? '–' : '$value',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: value == null ? const Color(0xFF8AA0AB) : _brand,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
