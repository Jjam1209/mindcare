import 'package:flutter/material.dart';
import '../services/wellness_journey_service.dart';

class GardenPage extends StatefulWidget {
  static const String routeName = '/garden';

  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage>
    with SingleTickerProviderStateMixin {
  static const int _goalStreak = 14;
  int _streakDays = 3;
  int _completedMealsToday = 0;
  bool _canWaterToday = true;
  bool _loadingData = true;
  bool _showSparkle = false;
  late final AnimationController _plantBobController;

  @override
  void initState() {
    super.initState();
    _plantBobController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _loadProgress();
  }

  @override
  void dispose() {
    _plantBobController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final streak = await WellnessJourneyService.getGardenStreak();
    final completed = await WellnessJourneyService.completedMealsCount();
    final canWater = await WellnessJourneyService.canWaterToday();
    if (!mounted) return;
    setState(() {
      _streakDays = streak;
      _completedMealsToday = completed;
      _canWaterToday = canWater;
      _loadingData = false;
    });
  }

  Future<void> _waterToday() async {
    if (!_canWaterToday || _completedMealsToday < 3) return;
    final streak = await WellnessJourneyService.waterPlantToday();
    if (!mounted) return;
    setState(() {
      _streakDays = streak;
      _canWaterToday = false;
      _showSparkle = true;
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _showSparkle = false);
    });
  }

  int get _plantStage {
    if (_streakDays <= 3) return 1;
    if (_streakDays <= 7) return 2;
    if (_streakDays <= 11) return 3;
    return 4;
  }

  double get _progress => (_streakDays / _goalStreak).clamp(0.0, 1.0);

  static const Color _brandTeal = Color(0xFF3AA48F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FBF8),
      appBar: AppBar(
        title: const Text('Garden'),
        backgroundColor: const Color(0xFF2E7D32),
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
              const Color(0xFF2E7D32).withValues(alpha: 0.08),
              Colors.white,
              _brandTeal.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              const _GardenHeroBanner(),
              const SizedBox(height: 16),
              _PlantStreakCard(
                streakDays: _streakDays,
                goalStreak: _goalStreak,
                stage: _plantStage,
                progress: _progress,
                completedMealsToday: _completedMealsToday,
                canWaterToday: _canWaterToday,
                loadingData: _loadingData,
                plantBobController: _plantBobController,
                showSparkle: _showSparkle,
                onWaterToday: _waterToday,
              ),
              const SizedBox(height: 12),
              const _GardenTipCard(
                icon: Icons.spa,
                title: 'Plant of the Week',
                description: 'Spinach is rich in nutrients and easy to grow.',
                color: Colors.green,
              ),
              const SizedBox(height: 12),
              const _GardenTipCard(
                icon: Icons.water_drop_outlined,
                title: 'Watering Reminder',
                description: 'Water in the early morning for best absorption.',
                color: Colors.teal,
              ),
              const SizedBox(height: 12),
              const _GardenTipCard(
                icon: Icons.wb_sunny_outlined,
                title: 'Sunlight Tip',
                description:
                    'Place herbs where they can receive 4-6 hours of sunlight.',
                color: Colors.orange,
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _GardenHeroBanner extends StatelessWidget {
  const _GardenHeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E7D32),
            Color(0xFF388E3C),
            Color(0xFF3AA48F),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child:
                const Icon(Icons.park_rounded, color: Colors.white, size: 36),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wellness Garden',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Grow a habit streak — daily care keeps your plant thriving.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GardenTipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _GardenTipCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantStreakCard extends StatelessWidget {
  final int streakDays;
  final int goalStreak;
  final int stage;
  final double progress;
  final int completedMealsToday;
  final bool canWaterToday;
  final bool loadingData;
  final AnimationController plantBobController;
  final bool showSparkle;
  final Future<void> Function() onWaterToday;

  const _PlantStreakCard({
    required this.streakDays,
    required this.goalStreak,
    required this.stage,
    required this.progress,
    required this.completedMealsToday,
    required this.canWaterToday,
    required this.loadingData,
    required this.plantBobController,
    required this.showSparkle,
    required this.onWaterToday,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF3AA48F).withValues(alpha: 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.local_florist, color: Colors.green),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Plant Streak',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              '$streakDays days',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: SizedBox(
            width: 210,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: plantBobController,
                    curve: Curves.easeInOut,
                  ),
                  child: AnimatedOpacity(
                    opacity: showSparkle ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.amber,
                      size: 38,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: plantBobController,
                  builder: (context, child) {
                    final y = (plantBobController.value - 0.5) * 6;
                    return Transform.translate(
                      offset: Offset(0, y),
                      child: child,
                    );
                  },
                  child: _PlantGraphic(stage: stage),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Growth',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 12,
                    backgroundColor: Colors.green.shade50,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF43A047),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Meal check-ins today: $completedMealsToday/6',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Complete at least 3 meal check-ins in Menu Plan to unlock watering.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Text(
          'Grow your plant to $goalStreak days. Water daily to keep your streak alive.',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed:
                (!loadingData && canWaterToday && completedMealsToday >= 3)
                    ? onWaterToday
                    : null,
            icon: const Icon(Icons.water_drop),
            label: Text(
              canWaterToday ? 'Water Today' : 'Already watered today',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, letterSpacing: 0.1),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _PlantGraphic extends StatelessWidget {
  final int stage;

  const _PlantGraphic({required this.stage});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: 120,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFA56A43),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        Positioned(
          bottom: 54,
          child: Container(
            width: 8,
            height: 50 + stage * 12,
            decoration: BoxDecoration(
              color: Colors.green.shade700,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        if (stage >= 1)
          Positioned(
            bottom: 78,
            left: 60,
            child: _leaf(angle: -0.9, size: 32),
          ),
        if (stage >= 2)
          Positioned(
            bottom: 88,
            right: 60,
            child: _leaf(angle: 0.9, size: 34),
          ),
        if (stage >= 3)
          Positioned(
            bottom: 114,
            left: 68,
            child: _leaf(angle: -0.7, size: 28),
          ),
        if (stage >= 4)
          Positioned(
            bottom: 132,
            child: Icon(Icons.local_florist,
                color: Colors.pink.shade300, size: 30),
          ),
      ],
    );
  }

  Widget _leaf({required double angle, required double size}) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: size,
        height: size * 0.6,
        decoration: BoxDecoration(
          color: Colors.green.shade400,
          borderRadius: BorderRadius.circular(size),
        ),
      ),
    );
  }
}
