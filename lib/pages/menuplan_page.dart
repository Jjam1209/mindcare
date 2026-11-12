import 'package:flutter/material.dart';
import 'garden_page.dart';
import '../services/wellness_journey_service.dart';

class MenuPlanPage extends StatefulWidget {
  static const String routeName = '/menuplan';

  const MenuPlanPage({super.key});

  @override
  State<MenuPlanPage> createState() => _MenuPlanPageState();
}

class _MenuPlanPageState extends State<MenuPlanPage> {
  Map<String, bool> _checks = {};
  String? _choice;
  bool _loading = true;

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);

  static final List<_MealSlot> _slots = [
    _MealSlot(
      id: 'breakfast',
      title: 'Breakfast',
      icon: Icons.free_breakfast,
      foods: [
        'Oat porridge with milk or soy milk',
        'Wholemeal bread or chapati',
        'Boiled egg or tauhu (tofu)',
        'Fresh fruit (banana, papaya, or berries)',
        'Unsweetened tea or plain water',
      ],
    ),
    _MealSlot(
      id: 'mid_morning',
      title: 'Mid-morning',
      icon: Icons.cookie_outlined,
      foods: [
        'Handful of almonds or walnuts',
        'Plain yogurt with fruit',
        'Or: fresh fruit only if not hungry',
      ],
    ),
    _MealSlot(
      id: 'lunch',
      title: 'Lunch',
      icon: Icons.lunch_dining,
      foods: [
        'Brown rice, nasi campur (choose more veg & fish)',
        'Grilled or steamed fish (ikan kembung, siakap, salmon)',
        'Two types of vegetables (sayur hijau, taugeh, broccoli)',
        'Clear soup (sup sayur or sup ikan)',
        'Water or lime juice without sugar',
      ],
    ),
    _MealSlot(
      id: 'afternoon_tea',
      title: 'Afternoon tea',
      icon: Icons.local_cafe_outlined,
      foods: [
        'Wholegrain crackers with peanut butter (small portion)',
        'Or: rojak buah without thick sweet sauce',
        'Herbal tea or water',
      ],
    ),
    _MealSlot(
      id: 'dinner',
      title: 'Dinner',
      icon: Icons.dinner_dining,
      foods: [
        'Smaller rice portion or mee sup with more vegetables',
        'Steamed chicken or lean meat (kurang kulit)',
        'Stir-fry mixed vegetables with garlic',
        'Tofu or tempeh as protein side',
        'Warm water; avoid heavy fried dishes at night',
      ],
    ),
    _MealSlot(
      id: 'supper',
      title: 'Supper (optional)',
      icon: Icons.nightlight_outlined,
      foods: [
        'Only if hungry: warm low-fat milk or small banana',
        'Avoid late-night kuih manis or maggi goreng',
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final checks = await WellnessJourneyService.getMealChecksForToday();
    final choice = await WellnessJourneyService.getRecommendationChoice();
    if (!mounted) return;
    setState(() {
      _checks = checks;
      _choice = choice;
      _loading = false;
    });
  }

  Future<void> _toggleMeal(String mealId, bool checked) async {
    await WellnessJourneyService.setMealChecked(mealId, checked);
    if (!mounted) return;
    setState(() => _checks[mealId] = checked);
  }

  List<String> _foodList(_MealSlot slot) {
    final foods = [...slot.foods];
    if (_choice == 'eat_more') {
      if (slot.id == 'breakfast') {
        foods.add('Add extra berries, nuts, or chia seeds.');
      } else if (slot.id == 'lunch' || slot.id == 'dinner') {
        foods.add('Double vegetable portion for this meal.');
      }
    } else if (_choice == 'eat_less') {
      if (slot.id == 'afternoon_tea' || slot.id == 'supper') {
        foods.add('Keep portion light and avoid added sugar.');
      } else if (slot.id == 'dinner') {
        foods.add('Choose steamed/boiled instead of fried options.');
      }
    } else if (_choice == 'recipes') {
      foods.add('Try one MY-MINDD recipe variant for this meal.');
    }
    return foods;
  }

  @override
  Widget build(BuildContext context) {
    final completed = _checks.values.where((v) => v).length;
    final progress = completed / _slots.length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFCFD),
      appBar: AppBar(
        title: const Text('Menu Plan'),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade50,
              Colors.white,
              _accent.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            _MenuHeroHeader(brand: _brand, accent: _accent),
            const SizedBox(height: 18),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accent.withValues(alpha: 0.18)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today progress: $completed/${_slots.length} meals tracked',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: _accent.withValues(alpha: 0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF3AA48F)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            ..._slots.asMap().entries.map((e) {
              final i = e.key;
              final slot = e.value;
              final isLast = i == _slots.length - 1;
              return _TimelineMealCard(
                slot: slot,
                foods: _foodList(slot),
                checked: _checks[slot.id] == true,
                onCheckedChanged: (v) => _toggleMeal(slot.id, v),
                showLineBelow: !isLast,
                accent: _brand,
                brand: _brand,
              );
            }),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, GardenPage.routeName),
              icon: const Icon(Icons.spa_outlined),
              label: const Text(
                'Open Garden and grow your streak',
                style:
                    TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuHeroHeader extends StatelessWidget {
  final Color brand;
  final Color accent;

  const _MenuHeroHeader({required this.brand, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF3C8EB8),
            const Color(0xFF2E7CA5),
            accent.withValues(alpha: 0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3085B0).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.calendar_month_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily menu plan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Sample day · MY-MINDD style',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Structured meals from morning to night. Adjust portions with your clinician.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.eco_outlined,
                  color: Colors.white.withValues(alpha: 0.9), size: 18),
              const SizedBox(width: 6),
              Text(
                'Whole foods · More plants · Less sugar',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MealSlot {
  final String id;
  final String title;
  final IconData icon;
  final List<String> foods;

  _MealSlot({
    required this.id,
    required this.title,
    required this.icon,
    required this.foods,
  });
}

class _TimelineMealCard extends StatelessWidget {
  final _MealSlot slot;
  final List<String> foods;
  final bool checked;
  final ValueChanged<bool> onCheckedChanged;
  final bool showLineBelow;
  final Color accent;
  final Color brand;

  const _TimelineMealCard({
    required this.slot,
    required this.foods,
    required this.checked,
    required this.onCheckedChanged,
    required this.showLineBelow,
    required this.accent,
    required this.brand,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.25),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (showLineBelow)
                  Expanded(
                    child: Container(
                      width: 3,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            accent.withValues(alpha: 0.45),
                            brand.withValues(alpha: 0.2),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _MealPlanCardBody(
                slot: slot,
                foods: foods,
                checked: checked,
                onCheckedChanged: onCheckedChanged,
                accent: accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealPlanCardBody extends StatelessWidget {
  final _MealSlot slot;
  final List<String> foods;
  final bool checked;
  final ValueChanged<bool> onCheckedChanged;
  final Color accent;

  const _MealPlanCardBody({
    required this.slot,
    required this.foods,
    required this.checked,
    required this.onCheckedChanged,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 5,
              constraints: const BoxConstraints(minHeight: 80),
              color: accent,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: accent.withValues(alpha: 0.1),
                          child: Icon(slot.icon, color: accent, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            slot.title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.grey.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...foods.map(
                      (food) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                food,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.45,
                                  color: Colors.grey.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => onCheckedChanged(!checked),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: checked
                              ? accent.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: checked
                                ? accent.withValues(alpha: 0.25)
                                : Colors.grey.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              checked
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: checked ? accent : Colors.grey,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                checked
                                    ? 'Completed for today'
                                    : 'Mark as completed',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      checked ? accent : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
