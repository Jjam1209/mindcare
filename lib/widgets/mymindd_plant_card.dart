import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/mymindd_reward_service.dart';
import '../utils/l10n.dart';

/// Tells the Home coin pill to reload after water or fertilizer is bought.
class MyMinddPlantSignals {
  static final ValueNotifier<int> tick = ValueNotifier<int>(0);

  static void ping() => tick.value++;
}

/// The MY-MINDD plant on Home.
/// Water on five different days grows four stages.
/// After that, every three waters grow one fruit, up to three.
class MyMinddPlantCard extends StatefulWidget {
  const MyMinddPlantCard({super.key});

  @override
  State<MyMinddPlantCard> createState() => _MyMinddPlantCardState();
}

class _MyMinddPlantCardState extends State<MyMinddPlantCard> {
  int _waterings = 0;
  int _feedings = 0;
  int _careDays = 0;
  int _fruits = 0;
  int _fruitWaters = 0;
  int _balance = 0;
  String? _plantType;
  bool _ready = false;
  String _action = '';
  int _actionToken = 0;

  int get _stage => MyMinddRewards.stageForCareDays(_careDays);

  String? get _phrase {
    if (_waterings == 0) return 'Your plant need water today!';
    if (_feedings == 0) {
      return 'Your plant is hungry, let’s feed it with fertilizer!';
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) _load();
  }

  Future<void> _load() async {
    final rewards = await MyMinddRewards.load();
    if (!mounted) return;
    _apply(rewards, ready: true);
  }

  void _apply(MyMinddRewards rewards, {bool? ready}) {
    setState(() {
      _waterings = rewards.waterings;
      _feedings = rewards.feedings;
      _careDays = rewards.careDays;
      _fruits = rewards.fruits;
      _fruitWaters = rewards.fruitWaters;
      _balance = rewards.balance;
      _plantType = rewards.plantType;
      if (ready != null) _ready = ready;
    });
  }

  void _tell(String en, String ms) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          L10n.of().t(en, ms),
          style: const TextStyle(fontSize: 18),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _choose(String type) async {
    await MyMinddRewards.choosePlant(type);
    final rewards = await MyMinddRewards.load();
    if (!mounted) return;
    _apply(rewards);
  }

  Future<void> _buy(String kind) async {
    if (_balance < MyMinddRewards.itemCost) {
      _tell(
        'Track a day to earn 5 coins first.',
        'Rekod sehari untuk mendapat 5 syiling dahulu.',
      );
      return;
    }
    final beforeWater = _waterings;
    final beforeFeed = _feedings;
    final rewards = await MyMinddRewards.buyCare(kind);
    if (!mounted || rewards == null) return;
    if (kind == 'water' && rewards.waterings == beforeWater) {
      _tell(
        rewards.isWellGrown
            ? 'Three fruits are waiting. Tap a fruit to harvest it.'
            : 'You already watered today. The plant grows one day at a time.',
        rewards.isWellGrown
            ? 'Tiga buah sedang menunggu. Tekan buah untuk tuai.'
            : 'Anda sudah menyiram hari ini. Pokok tumbuh satu hari pada satu masa.',
      );
      return;
    }
    if (kind == 'fertilizer' && rewards.feedings == beforeFeed) {
      _tell(
        'The plant has already been fed. Fertilizer does not grow fruit.',
        'Pokok sudah dibaja. Baja tidak menumbuhkan buah.',
      );
      return;
    }
    setState(() => _actionToken++);
    _apply(rewards);
    setState(() => _action = kind);
    MyMinddPlantSignals.ping();
  }

  Future<void> _harvest() async {
    final rewards = await MyMinddRewards.harvestFruit();
    if (!mounted || rewards == null) return;
    _apply(rewards);
    MyMinddPlantSignals.ping();
    _tell(
      'You harvested a fruit and earned 5 coins.',
      'Anda menuai buah dan mendapat 5 syiling.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    const stagesEn = ['Seed', 'Sprout', 'Young Plant', 'Well Grown'];
    const stagesMs = ['Benih', 'Tunas', 'Pokok Muda', 'Pokok Subur'];
    final stageName = (malay ? stagesMs : stagesEn)[_stage];
    final dayCount = _careDays > MyMinddRewards.daysToGrow
        ? MyMinddRewards.daysToGrow
        : _careDays;
    final fruitColor = switch (_plantType) {
      'banana' => const Color(0xFFFFE14A),
      'papaya' => const Color(0xFFFF8A3D),
      _ => const Color(0xFFF5A623),
    };
    final plantName = switch (_plantType) {
      'banana' => malay ? 'Pisang' : 'Banana',
      'papaya' => malay ? 'Betik' : 'Papaya',
      'orange' => malay ? 'Oren' : 'Orange',
      _ => '',
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD7EBE4)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3AA48F).withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            malay ? 'Pokok Anda' : 'Your Plant',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF14384F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            !_ready
                ? (malay ? 'Memuatkan...' : 'Loading...')
                : plantName.isEmpty
                    ? stageName
                    : '$plantName · $stageName',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF3AA48F),
            ),
          ),
          const SizedBox(height: 12),
          if (_ready && (_plantType == null || _plantType!.isEmpty))
            _plantChoices(malay)
          else
            _PlantScene(
              careDays: _ready ? _careDays : 0,
              plantType: _plantType ?? 'orange',
              action: _action,
              actionToken: _actionToken,
              fruitCount: _fruits,
              fruitColor: fruitColor,
            ),
          if (_plantType != null && _plantType!.isNotEmpty && _phrase != null) ...[
            const SizedBox(height: 12),
            Text(
              _phrase!,
              style: const TextStyle(
                fontSize: 18,
                height: 1.35,
                fontWeight: FontWeight.w800,
                color: Color(0xFF14384F),
              ),
            ),
          ],
          if (_plantType != null && _plantType!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            _careDays >= MyMinddRewards.daysToGrow
                ? (malay
                    ? 'Air untuk buah seterusnya: $_fruitWaters daripada 3 · Buah $_fruits daripada 3'
                    : 'Waters toward the next fruit: $_fruitWaters of 3 · Fruits $_fruits of 3')
                : (malay
                    ? 'Hari $dayCount daripada ${MyMinddRewards.daysToGrow} · $_balance syiling tinggal'
                    : 'Day $dayCount of ${MyMinddRewards.daysToGrow} · $_balance coins left'),
            style: const TextStyle(
              fontSize: 17,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: Color(0xFF14384F),
            ),
          ),
          if (_careDays >= MyMinddRewards.daysToGrow) ...[
            const SizedBox(height: 4),
            Text(
              malay
                  ? '$_balance syiling tinggal'
                  : '$_balance coins left',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF14384F),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            malay
                ? 'Air menumbuhkan pokok dan buah. Baja memberi makan pokok sekali dan tidak menumbuhkan buah.'
                : 'Water grows the plant and the fruit. Fertilizer feeds the plant once and does not grow fruit.',
            style: const TextStyle(
              fontSize: 17,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: Color(0xFF14384F),
            ),
          ),
          if (_fruits > 0) ...[
            const SizedBox(height: 12),
            Text(
              malay
                  ? 'Tekan buah untuk menuai. Satu buah menjadi 5 syiling.'
                  : 'Tap a fruit to harvest it. One fruit becomes 5 coins.',
              style: const TextStyle(
                fontSize: 18,
                height: 1.3,
                fontWeight: FontWeight.w800,
                color: Color(0xFF14384F),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < _fruits; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  _fruitButton(fruitColor),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _careButton(
                  label: malay ? 'Air\n5 syiling' : 'Water\n5 coins',
                  icon: Icons.water_drop_rounded,
                  color: const Color(0xFF3085B0),
                  onPressed: () => _buy('water'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _careButton(
                  label: _feedings > 0
                      ? (malay ? 'Sudah\ndibaja' : 'Already\nfed')
                      : (malay ? 'Baja\n5 syiling' : 'Fertilizer\n5 coins'),
                  icon: Icons.spa_rounded,
                  color: const Color(0xFF3AA48F),
                  onPressed: _feedings > 0 ? null : () => _buy('fertilizer'),
                ),
              ),
            ],
          ),
          ],
        ],
      ),
    );
  }

  Widget _plantChoices(bool malay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          malay
              ? 'Pilih pokok buah yang anda mahu tanam.'
              : 'Choose the fruit plant you want to grow.',
          style: const TextStyle(
            fontSize: 20,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: Color(0xFF14384F),
          ),
        ),
        const SizedBox(height: 12),
        _choiceButton('orange', malay ? 'Oren' : 'Orange', const Color(0xFFF5A623)),
        const SizedBox(height: 10),
        _choiceButton('banana', malay ? 'Pisang' : 'Banana', const Color(0xFFFFE14A)),
        const SizedBox(height: 10),
        _choiceButton('papaya', malay ? 'Betik' : 'Papaya', const Color(0xFFFF8A3D)),
      ],
    );
  }

  Widget _choiceButton(String type, String name, Color color) {
    return FilledButton(
      onPressed: () => _choose(type),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF14384F),
        minimumSize: const Size.fromHeight(72),
        side: const BorderSide(color: Color(0xFFD7EBE4), width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 14),
          Text(
            name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _fruitButton(Color color) {
    return Expanded(
      child: FilledButton(
        onPressed: _harvest,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: const Color(0xFF14384F),
          minimumSize: const Size.fromHeight(72),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: const Text(
          '5',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _careButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return FilledButton.icon(
      onPressed: _ready ? onPressed : null,
      icon: Icon(icon, size: 26),
      label: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size.fromHeight(68),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _PlantScene extends StatefulWidget {
  final int careDays;
  final String plantType;
  final String action;
  final int actionToken;
  final int fruitCount;
  final Color fruitColor;

  const _PlantScene({
    required this.careDays,
    required this.plantType,
    required this.action,
    required this.actionToken,
    required this.fruitCount,
    required this.fruitColor,
  });

  @override
  State<_PlantScene> createState() => _PlantSceneState();
}

class _PlantSceneState extends State<_PlantScene>
    with TickerProviderStateMixin {
  late final AnimationController _sway;
  late final AnimationController _care;
  late final AnimationController _grow;
  late final AnimationController _fruit;
  double _fromDays = 0;
  double _toDays = 0;

  @override
  void initState() {
    super.initState();
    _fromDays = widget.careDays.toDouble();
    _toDays = widget.careDays.toDouble();
    _sway = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
    _care = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _grow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _fruit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    )..value = 1;
  }

  @override
  void didUpdateWidget(_PlantScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.actionToken != oldWidget.actionToken && widget.action.isNotEmpty) {
      _care.forward(from: 0);
    }
    if (widget.careDays != oldWidget.careDays) {
      final shown = _fromDays +
          (_toDays - _fromDays) * Curves.easeOutCubic.transform(_grow.value);
      _fromDays = shown;
      _toDays = widget.careDays.toDouble();
      _grow.forward(from: 0);
    }
    if (widget.fruitCount > oldWidget.fruitCount) {
      _fruit.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    _care.dispose();
    _grow.dispose();
    _fruit.dispose();
    super.dispose();
  }

  double get _shownDays {
    final t = Curves.easeOutCubic.transform(_grow.value);
    return _fromDays + (_toDays - _fromDays) * t;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sceneHeight = (constraints.maxWidth * 0.92).clamp(260.0, 420.0);
        return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: sceneHeight,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: Listenable.merge([_sway, _care, _grow, _fruit]),
          builder: (context, _) {
            final sway = math.sin(_sway.value * math.pi * 2);
            final watering = widget.action == 'water' &&
                _care.value > 0 &&
                _care.value < 1;
            final drink = watering
                ? 1 + math.sin(_care.value * math.pi) * 0.04
                : 1.0;
            final gloss = _care.value > 0 && _care.value < 1
                ? math.sin(_care.value * math.pi)
                : 0.0;
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFD9F3FB), Color(0xFFF3FBF7)],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                const Positioned(
                  right: 18,
                  top: 14,
                  child: _Sun(),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 96,
                  child: CustomPaint(painter: _GroundPainter()),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  top: 8,
                  bottom: 10,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: Transform.scale(
                      scale: drink,
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: 280,
                        height: 308,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned(
                              bottom: 48,
                              child: CustomPaint(
                                size: const Size(280, 236),
                                painter: _PlantPainter(
                                  type: widget.plantType,
                                  days: _shownDays,
                                  fruits: widget.fruitCount,
                                  fruitColor: widget.fruitColor,
                                  sway: sway,
                                  fruitPop: Curves.elasticOut
                                      .transform(_fruit.value)
                                      .clamp(0.0, 1.0),
                                  gloss: gloss,
                                ),
                              ),
                            ),
                            const Positioned(
                              bottom: 0,
                              child: CustomPaint(
                                size: Size(196, 96),
                                painter: _PotPainter(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (watering) _drops(),
                if (_care.value > 0 &&
                    _care.value < 1 &&
                    widget.action == 'fertilizer')
                  _feedSparkles(),
              ],
            );
          },
        ),
      ),
    );
      },
    );
  }

  Widget _drops() {
    final t = _care.value;
    return Positioned.fill(
      child: Stack(
        children: [
          for (var i = 0; i < 5; i++)
            _drop(i, t),
          if (t > 0.62)
            Align(
              alignment: const Alignment(0, 0.62),
              child: Opacity(
                opacity: ((1 - t) * 2.2).clamp(0.0, 0.7),
                child: Container(
                  width: 18 + ((t - 0.62) * 90),
                  height: 8 + ((t - 0.62) * 16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF3085B0),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _drop(int index, double t) {
    final start = index * 0.08;
    final local = ((t - start) / 0.72).clamp(0.0, 1.0);
    final fall = local * local;
    final fade = local <= 0 ? 0.0 : (1 - local).clamp(0.0, 1.0);
    return Align(
      alignment: Alignment(-0.42 + (index * 0.21), -0.92 + fall * 1.35),
      child: Opacity(
        opacity: fade,
        child: Icon(
          Icons.water_drop_rounded,
          color: const Color(0xFF3085B0),
          size: 18.0 + (index % 2) * 8,
        ),
      ),
    );
  }

  Widget _feedSparkles() {
    final t = _care.value;
    return Positioned.fill(
      child: Stack(
        children: [
          for (var i = 0; i < 6; i++)
            Align(
              alignment: Alignment(
                -0.36 + (i * 0.14),
                0.55 - (t * (0.35 + (i % 3) * 0.12)),
              ),
              child: Opacity(
                opacity: (1 - t).clamp(0.0, 1.0),
                child: Container(
                  width: 10 + (i % 3) * 4,
                  height: 10 + (i % 3) * 4,
                  decoration: BoxDecoration(
                    color: i.isEven
                        ? const Color(0xFF8BC34A)
                        : const Color(0xFFFFE082),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Sun extends StatelessWidget {
  const _Sun();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFE7A3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFE7A3).withValues(alpha: 0.85),
            blurRadius: 18,
          ),
        ],
      ),
    );
  }
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final hill = Path()
      ..moveTo(0, size.height * 0.42)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.02,
        size.width,
        size.height * 0.42,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFFE7C79A));
    final front = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.4,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFFD7B07A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PotPainter extends CustomPainter {
  const _PotPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, 18), width: w * 0.82, height: 26),
      Paint()..color = const Color(0xFF6E4B32),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, 16), width: w * 0.62, height: 14),
      Paint()..color = const Color(0xFF8A6244),
    );
    final body = Path()
      ..moveTo(w * 0.16, 24)
      ..lineTo(w * 0.84, 24)
      ..lineTo(w * 0.74, h - 4)
      ..quadraticBezierTo(w / 2, h + 4, w * 0.26, h - 4)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFD3924E));
    final shine = Path()
      ..moveTo(w * 0.24, 30)
      ..lineTo(w * 0.34, 30)
      ..lineTo(w * 0.32, h - 16)
      ..lineTo(w * 0.27, h - 16)
      ..close();
    canvas.drawPath(
      shine,
      Paint()..color = const Color(0xFFE8B56E).withValues(alpha: 0.75),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.1, 10, w * 0.8, 18),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFC47D3A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, 14, w * 0.68, 5),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE7B275).withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlantPainter extends CustomPainter {
  final String type;
  final double days;
  final int fruits;
  final Color fruitColor;
  final double sway;
  final double fruitPop;
  final double gloss;

  const _PlantPainter({
    required this.type,
    required this.days,
    required this.fruits,
    required this.fruitColor,
    required this.sway,
    required this.fruitPop,
    required this.gloss,
  });

  static const _leafMid = Color(0xFF43A047);
  static const _leafDark = Color(0xFF2E7D32);
  static const _leafLight = Color(0xFF66BB6A);
  static const _stem = Color(0xFF3E7D45);

  @override
  void paint(Canvas canvas, Size size) {
    final base = Offset(size.width / 2, size.height - 4);
    switch (type) {
      case 'banana':
        _banana(canvas, base);
      case 'papaya':
        _papaya(canvas, base);
      default:
        _orange(canvas, base);
    }
  }

  double _appear(double at) {
    final t = ((days - at) / 0.85).clamp(0.0, 1.0);
    if (t <= 0) return 0;
    return Curves.easeOutBack.transform(t).clamp(0.0, 1.12);
  }

  void _seed(Canvas canvas, Offset base) {
    final fade = (1.15 - days).clamp(0.0, 1.0);
    if (fade <= 0.02) return;
    canvas.save();
    canvas.translate(base.dx, base.dy - 4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 18),
      Paint()..color = const Color(0xFF8D6A43).withValues(alpha: fade),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-5, -2), width: 10, height: 6),
      Paint()..color = const Color(0xFFC4A574).withValues(alpha: fade * 0.85),
    );
    canvas.drawCircle(
      const Offset(9, -7),
      3.5,
      Paint()..color = fruitColor.withValues(alpha: fade),
    );
    canvas.restore();
  }

  void _leaf(Canvas canvas, Offset origin, double length, double angle, Color color) {
    if (length < 2) return;
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle + sway * 0.1);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.42, -length * 0.28, length, 0)
      ..quadraticBezierTo(length * 0.42, length * 0.28, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF1B5E20).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawLine(
      const Offset(2, 0),
      Offset(length * 0.8, 0),
      Paint()
        ..color = const Color(0xFF1B5E20).withValues(alpha: 0.35)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _glossAt(Canvas canvas, Offset crown) {
    if (gloss <= 0.02) return;
    canvas.drawCircle(
      crown,
      34,
      Paint()..color = Colors.white.withValues(alpha: 0.16 * gloss),
    );
  }

  void _orange(Canvas canvas, Offset base) {
    _seed(canvas, base);
    if (days < 0.2) return;
    final g = (days / 5).clamp(0.0, 1.0);
    final stemH = 22 + 112 * Curves.easeOut.transform(g);
    final top = Offset(base.dx + sway * 4, base.dy - stemH);
    final stem = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + 12,
        base.dy - stemH * 0.55,
        top.dx,
        top.dy,
      );
    canvas.drawPath(
      stem,
      Paint()
        ..color = _stem
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 + 4 * g
        ..strokeCap = StrokeCap.round,
    );
    const spots = <(double, double, double, Color)>[
      (0.32, -0.95, 36, _leafMid),
      (0.32, 0.9, 34, _leafDark),
      (0.52, -1.2, 44, _leafLight),
      (0.52, 1.1, 42, _leafMid),
      (0.72, -0.7, 38, _leafDark),
      (0.72, 0.72, 36, _leafLight),
    ];
    const appearAt = [0.35, 0.35, 1.7, 1.7, 3.15, 3.15];
    for (var i = 0; i < spots.length; i++) {
      final scale = _appear(appearAt[i]);
      if (scale < 0.04) continue;
      final spec = spots[i];
      _leaf(
        canvas,
        Offset(base.dx + sway * 3, base.dy - stemH * spec.$1),
        spec.$3 * (0.7 + 0.3 * g) * scale,
        spec.$2,
        spec.$4,
      );
    }
    final crown = _appear(4.15);
    if (crown > 0.04) {
      for (var i = 0; i < 7; i++) {
        _leaf(
          canvas,
          top,
          (26 + 14 * g) * crown,
          -2.55 + i * 0.74,
          i.isEven ? _leafMid : _leafLight,
        );
      }
    }
    _fruits(canvas, top, kind: 'orange');
    _glossAt(canvas, top);
  }

  void _banana(Canvas canvas, Offset base) {
    _seed(canvas, base);
    if (days < 0.25) return;
    final g = (days / 5).clamp(0.0, 1.0);
    final stemH = 30 + 86 * Curves.easeOut.transform(g);
    final stemW = 14 + 12 * g;
    final top = Offset(base.dx + sway * 3, base.dy - stemH);
    final trunk = Path()
      ..moveTo(base.dx - stemW * 0.55, base.dy)
      ..lineTo(top.dx - stemW * 0.32, top.dy)
      ..quadraticBezierTo(top.dx, top.dy - 8, top.dx + stemW * 0.32, top.dy)
      ..lineTo(base.dx + stemW * 0.55, base.dy)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFF7CB342));
    canvas.drawPath(
      trunk,
      Paint()
        ..color = const Color(0xFF558B2F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    const angles = [-1.05, 1.0, -0.5, 0.55, -1.45, 1.4];
    const appearAt = [0.3, 1.15, 1.15, 2.7, 4.1, 4.1];
    for (var i = 0; i < angles.length; i++) {
      final scale = _appear(appearAt[i]);
      if (scale < 0.04) continue;
      _bananaLeaf(canvas, top, (62 + 28 * g) * scale, angles[i]);
    }
    _fruits(canvas, top, kind: 'banana');
    _glossAt(canvas, top);
  }

  void _bananaLeaf(Canvas canvas, Offset origin, double length, double angle) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle + sway * 0.07);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.38, -24, length, -2)
      ..quadraticBezierTo(length * 0.5, 16, 0, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF43A047));
    final rib = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.4, -6, length * 0.9, -2);
    canvas.drawPath(
      rib,
      Paint()
        ..color = const Color(0xFF2E7D32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _papaya(Canvas canvas, Offset base) {
    _seed(canvas, base);
    if (days < 0.25) return;
    final g = (days / 5).clamp(0.0, 1.0);
    final stemH = 36 + 118 * Curves.easeOut.transform(g);
    final top = Offset(base.dx + sway * 2, base.dy - stemH);
    final trunk = Path()
      ..moveTo(base.dx - 11, base.dy)
      ..lineTo(top.dx - 6, top.dy)
      ..lineTo(top.dx + 6, top.dy)
      ..lineTo(base.dx + 11, base.dy)
      ..close();
    canvas.drawPath(trunk, Paint()..color = const Color(0xFF8D6E63));
    canvas.drawPath(
      trunk,
      Paint()
        ..color = const Color(0xFF5D4037)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    for (var i = 1; i <= 4; i++) {
      if (days < i * 0.8) continue;
      final y = base.dy - stemH * (i / 5.4);
      canvas.drawLine(
        Offset(base.dx - 5, y),
        Offset(base.dx + 5, y),
        Paint()
          ..color = const Color(0xFF4E342E).withValues(alpha: 0.45)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
    final crown = _appear(0.4);
    if (crown > 0.04) {
      for (var i = 0; i < 7; i++) {
        final extra = i.isEven ? _appear(2.4) : 1.0;
        _leaf(
          canvas,
          top,
          (30 + 20 * g) * crown * (i.isEven ? (0.65 + 0.35 * extra) : 1),
          -2.7 + i * 0.78,
          i.isEven ? _leafDark : _leafLight,
        );
      }
    }
    _fruits(canvas, Offset(top.dx, top.dy + 28), kind: 'papaya');
    _glossAt(canvas, top);
  }

  void _fruits(Canvas canvas, Offset anchor, {required String kind}) {
    if (fruits <= 0 || days < 4.85) return;
    final spots = [
      Offset(anchor.dx - 26, anchor.dy + 34),
      Offset(anchor.dx + 2, anchor.dy + 46),
      Offset(anchor.dx + 30, anchor.dy + 30),
    ];
    for (var i = 0; i < fruits && i < 3; i++) {
      final pop = i == fruits - 1 ? fruitPop.clamp(0.05, 1.08) : 1.0;
      if (kind == 'banana') {
        _bananaFruit(canvas, Offset(anchor.dx + 16 + i * 9, anchor.dy + 16), pop, i);
      } else if (kind == 'papaya') {
        _papayaFruit(canvas, Offset(anchor.dx, anchor.dy + i * 28), pop);
      } else {
        _roundFruit(canvas, spots[i], pop);
      }
    }
  }

  void _roundFruit(Canvas canvas, Offset center, double pop) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(pop);
    canvas.drawCircle(Offset.zero, 15, Paint()..color = fruitColor);
    canvas.drawCircle(
      const Offset(-4, -5),
      4.2,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
    final calyx = Paint()
      ..color = const Color(0xFF2E7D32)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = -1; i <= 1; i++) {
      canvas.drawLine(Offset.zero, Offset(i * 4.0, -13), calyx);
    }
    canvas.restore();
  }

  void _papayaFruit(Canvas canvas, Offset center, double pop) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(pop);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 24, height: 34),
      Paint()..color = fruitColor,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-3, -6), width: 8, height: 10),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -16), width: 14, height: 9),
      Paint()..color = const Color(0xFF2E7D32),
    );
    canvas.restore();
  }

  void _bananaFruit(Canvas canvas, Offset origin, double pop, int index) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(-0.55 + index * 0.2);
    canvas.scale(pop);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(18, 16, 6, 40);
    canvas.drawPath(
      path,
      Paint()
        ..color = fruitColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      const Offset(6, 40),
      3.2,
      Paint()..color = const Color(0xFF6D4C41),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) {
    return oldDelegate.days != days ||
        oldDelegate.fruits != fruits ||
        oldDelegate.type != type ||
        oldDelegate.sway != sway ||
        oldDelegate.fruitPop != fruitPop ||
        oldDelegate.gloss != gloss ||
        oldDelegate.fruitColor != fruitColor;
  }
}
