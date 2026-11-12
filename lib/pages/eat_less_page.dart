import 'package:flutter/material.dart';
import '../services/wellness_journey_service.dart';

/// Foods to limit — with daily meal-slot tracking (recommendation-driven list later).
class EatLessPage extends StatefulWidget {
  static const String routeName = '/eat-less';

  const EatLessPage({super.key});

  @override
  State<EatLessPage> createState() => _EatLessPageState();
}

class _EatLessTrackItem {
  final String id;
  final String mealLabel;
  final String title;
  final String hint;
  final IconData icon;
  final Color accent;

  const _EatLessTrackItem({
    required this.id,
    required this.mealLabel,
    required this.title,
    required this.hint,
    required this.icon,
    required this.accent,
  });
}

class _EatLessPageState extends State<EatLessPage> {
  static const Color _brand = Color(0xFF3085B0);
  static const Color _rose = Color(0xFFC62828);
  static const Color _cream = Color(0xFFFDFDEB);

  /// Placeholder rows — replace with recommendation output when the engine is ready.
  static const List<_EatLessTrackItem> _items = [
    _EatLessTrackItem(
      id: 'el_breakfast',
      mealLabel: 'Breakfast',
      title: 'Skip sugary drinks & sweet kuih',
      hint: 'Tea tarik, packet drinks, donuts — keep it lighter.',
      icon: Icons.free_breakfast_outlined,
      accent: _rose,
    ),
    _EatLessTrackItem(
      id: 'el_mid_morning',
      mealLabel: 'Mid-morning',
      title: 'Limit processed snacks',
      hint: 'Chips, sweet biscuits — swap for fruit or nuts when possible.',
      icon: Icons.cookie_outlined,
      accent: Color(0xFFAD1457),
    ),
    _EatLessTrackItem(
      id: 'el_lunch',
      mealLabel: 'Lunch',
      title: 'Smaller fried / oily sides',
      hint: 'Less goreng, santan-heavy dishes; favour steamed or soup.',
      icon: Icons.lunch_dining_outlined,
      accent: Color(0xFF6D4C41),
    ),
    _EatLessTrackItem(
      id: 'el_afternoon',
      mealLabel: 'Afternoon',
      title: 'Cut sugary tea & desserts',
      hint: 'Teh ais, bandung, kuih manis — watch portion or frequency.',
      icon: Icons.local_cafe_outlined,
      accent: Color(0xFF8E24AA),
    ),
    _EatLessTrackItem(
      id: 'el_dinner',
      mealLabel: 'Dinner',
      title: 'Ease off heavy gravies & processed meat',
      hint: 'Instant sauces, sausages, fatty cuts — lighten where you can.',
      icon: Icons.dinner_dining_outlined,
      accent: Color(0xFF37474F),
    ),
    _EatLessTrackItem(
      id: 'el_supper',
      mealLabel: 'Evening / supper',
      title: 'Avoid late heavy or instant meals',
      hint: 'Maggi goreng, fast food late — aim for small, simple options.',
      icon: Icons.nightlight_outlined,
      accent: Color(0xFF5D4037),
    ),
  ];

  Map<String, bool> _tracked = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final map = await WellnessJourneyService.getEatLessTrackForToday();
    if (!mounted) return;
    setState(() {
      _tracked = map;
      _loading = false;
    });
  }

  Future<void> _toggle(String id, bool value) async {
    await WellnessJourneyService.setEatLessTracked(id, value);
    if (!mounted) return;
    setState(() => _tracked[id] = value);
  }

  int get _doneCount => _items.where((e) => _tracked[e.id] == true).length;

  @override
  Widget build(BuildContext context) {
    final progress = _items.isEmpty ? 0.0 : _doneCount / _items.length;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Eat less'),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _rose.withValues(alpha: 0.07),
              _cream,
              _brand.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  _TrackingHero(
                    brand: _brand,
                    rose: _rose,
                    done: _doneCount,
                    total: _items.length,
                    progress: progress,
                  ),
                  const SizedBox(height: 14),
                  const _PersonalizationBanner(accent: _brand),
                  const SizedBox(height: 18),
                  Text(
                    'Today’s eat-less check-in',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1B3A52),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tick each meal moment when you kept it aligned with “eat less” goals. '
                    'Your list will be tailored by the recommendation system later.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TrackTile(
                        item: item,
                        checked: _tracked[item.id] == true,
                        onChanged: (v) => _toggle(item.id, v),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _TrackingHero extends StatelessWidget {
  final Color brand;
  final Color rose;
  final int done;
  final int total;
  final double progress;

  const _TrackingHero({
    required this.brand,
    required this.rose,
    required this.done,
    required this.total,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            rose,
            const Color(0xFFB71C1C),
            brand.withValues(alpha: 0.85),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: rose.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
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
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.fact_check_rounded,
                    color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eat-less tracker',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total moments logged today',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 52,
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 5,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      color: Colors.white,
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.22),
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalizationBanner extends StatelessWidget {
  final Color accent;

  const _PersonalizationBanner({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome_outlined, color: accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Coming next: items here will reflect your personal recommendation results.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  final _EatLessTrackItem item;
  final bool checked;
  final ValueChanged<bool> onChanged;

  const _TrackTile({
    required this.item,
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(!checked),
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: checked
                  ? item.accent.withValues(alpha: 0.55)
                  : item.accent.withValues(alpha: 0.18),
              width: checked ? 1.8 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: checked
                    ? item.accent.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.06),
                blurRadius: checked ? 16 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(item.icon, color: item.accent, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.mealLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: item.accent,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B3A52),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.hint,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        checked ? 'Logged for today' : 'Tap to log this moment',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: checked
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 1.15,
                  child: Checkbox(
                    value: checked,
                    onChanged: (v) => onChanged(v ?? false),
                    activeColor: item.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
