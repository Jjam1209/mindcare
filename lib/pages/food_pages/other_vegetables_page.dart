import 'package:flutter/material.dart';
import '../../utils/l10n.dart';

class OtherVegetablesPage extends StatefulWidget {
  static const String routeName = '/other_vegetables';

  const OtherVegetablesPage({super.key});

  @override
  State<OtherVegetablesPage> createState() => _OtherVegetablesPageState();
}

class OtherVegetableItem {
  final String name;
  final String image;
  final String servingUnit;
  final String? examples;

  OtherVegetableItem({
    required this.name,
    required this.image,
    required this.servingUnit,
    this.examples,
  });
}

class _OtherVegetablesPageState extends State<OtherVegetablesPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bgController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _bgAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollDown = true;

  // Track consumption for each item
  final Map<String, bool> _consumed = {};
  final Map<String, String> _frequency = {};
  final Map<String, String> _servingSize = {};
  final Map<String, String> _times = {};

  List<OtherVegetableItem> get _otherVegetableItems {
    final l10n = L10n.of();
    return [
    OtherVegetableItem(
        name: l10n.broccoli,
      image: 'brokoli.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.cauliflower,
      image: 'bunga_kobis.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.chineseCabbage,
      image: 'kobis_cina.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.cabbage,
      image: 'kobis_bulat.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.okra,
      image: 'bendi.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.greenBean,
      image: 'kacang_botor.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.spongeGourd,
      image: 'petola.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.bambooShoots,
      image: 'rebung.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.lotusRoot,
      image: 'akar_teratai.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.bottleGourd,
      image: 'labu_air.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.cucumber,
      image: 'timun.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.petai,
      image: 'petai.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.jering,
      image: 'jering.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.potato,
      image: 'ubi_kentang.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.sweetPotato,
      image: 'ubi_keledek.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.tomato,
      image: 'tomato.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.brinjal,
      image: 'terung.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.pumpkin,
      image: 'labu.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.bitterGourd,
      image: 'peria.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.jantungPisang,
      image: 'jantung_pisang.png',
      servingUnit: 'cup',
    ),
    OtherVegetableItem(
        name: l10n.carrot,
      image: 'carrot.png',
      servingUnit: 'cup',
    ),
  ];
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _bgAnimation = CurvedAnimation(
      parent: _bgController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();
    _scrollController.addListener(_onScroll);
  }
  
  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    final shouldShow = currentScroll < maxScroll - 200;
    if (shouldShow != _showScrollDown) {
      setState(() => _showScrollDown = shouldShow);
    }
  }
  
  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _bgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // UI helper: check if item name should be italic (only in English for specific items)
  bool _shouldBeItalic(String itemName) {
    if (Language.code == 'ms') return false; // Not italic in Malay
    final l10n = L10n.of();
    final italicItems = [
      l10n.jering,
      l10n.jantungPisang,
      l10n.petai,
    ];
    return italicItems.contains(itemName);
  }

  // UI helper: color coding for category score (0.0, 0.5, 1.0)
  Color _scoreColor(double score) {
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5) return Colors.amber;
    return Colors.red;
  }

  double _calculateScore() {
    // Compute TOTAL servings per day across other vegetables category
    double totalServingsPerDay = 0.0;

    for (var item in _otherVegetableItems) {
      if (!(_consumed.containsKey(item.name) && _consumed[item.name] == true)) {
        continue;
      }

      final int servingSize = int.tryParse(_servingSize[item.name] ?? '') ?? 0;
      final int times = int.tryParse(_times[item.name] ?? '') ?? 0;
      final String frequency = _frequency[item.name] ?? '';

      double perDayFactor;
      switch (frequency) {
        case 'Daily':
          perDayFactor = 1.0;
          break;
        case 'Weekly':
          perDayFactor = 1.0 / 7.0;
          break;
        case 'Monthly':
          perDayFactor = 1.0 / 30.0;
          break;
        default:
          perDayFactor = 0.0;
      }

      double servingsPerDay = servingSize * times * perDayFactor;
      totalServingsPerDay += servingsPerDay;
    }

    // Map to MY-MINDD category score based on other vegetables thresholds
    // Other vegetables has different thresholds than green leafy vegetables
    if (totalServingsPerDay < 1.0) return 0.0;
    if (totalServingsPerDay < 3.0) return 0.5;
    return 1.0;
  }

  void _calculateAndReturn() {
    double score = _calculateScore();
    Navigator.of(context).pop(score);
  }

  String _formatConsumptionDisplay(
      String servingSize, String frequency, String times) {
    final l10n = L10n.of();
    if (frequency.isEmpty) return l10n.notConsumed;

    final int servingCount =
        int.tryParse(servingSize.isEmpty ? '1' : servingSize) ?? 1;
    final String servingText =
        '${servingSize.isEmpty ? '1' : servingSize} ${l10n.servingOrServings(servingCount)}';

    String periodText;
    switch (frequency) {
      case 'Daily':
        periodText = l10n.daily.toLowerCase();
        break;
      case 'Weekly':
        periodText = l10n.weekly.toLowerCase();
        break;
      case 'Monthly':
        periodText = l10n.monthly.toLowerCase();
        break;
      default:
        periodText = l10n.weekly.toLowerCase();
    }

    final int timesCount = int.tryParse(times.isEmpty ? '1' : times) ?? 1;
    final String timesText = Language.code == 'ms'
        ? '${times.isEmpty ? '1' : times} ${l10n.timeOrTimes(timesCount)} setiap $periodText'
        : '${times.isEmpty ? '1' : times} ${l10n.timeOrTimes(timesCount)} $periodText';

    return '$servingText\n$timesText';
  }

  Widget _buildServingSizeGuide(OtherVegetableItem item) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.withOpacity(0.1),
            Colors.blue.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.blue.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildServingCard(
            iconPath: 'rawothericon.png',
            description: L10n.of().greenLeafyServingRaw,
            color: Colors.blue,
          ),
          const SizedBox(height: 12),
          _buildServingCard(
            iconPath: 'cookothericon.png',
            description: L10n.of().otherVegetablesServing,
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildServingCard({
    required String iconPath,
    required String description,
    required Color color,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive image height: scale based on screen width (40% of screen width, with min/max limits)
        final screenWidth = MediaQuery.of(context).size.width;
        final imageHeight = (screenWidth * 0.4).clamp(150.0, 300.0);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Full-width image that fills card edge-to-edge
              Container(
                width: double.infinity,
                height: imageHeight,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/picture/$iconPath',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: color.withOpacity(0.1),
                        child: Icon(
                          Icons.restaurant,
                          color: color,
                          size: 50,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Description text with proper sizing - readable single line
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: color.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return true; // Always allow navigation since unanswered items are treated as 0.0
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(L10n.of().otherVegetablesIntake),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        floatingActionButton: _showScrollDown
            ? FloatingActionButton(
                onPressed: _scrollToBottom,
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                tooltip: L10n.of().scrollToSubmit,
                child: const Icon(Icons.keyboard_arrow_down, size: 32),
              )
            : null,
        body: Stack(
          children: [
            // Animated background
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bgAnimation,
                builder: (context, _) {
                  final t = _bgAnimation.value;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(const Color(0xFFE8F5E9),
                              const Color(0xFFC8E6C9), t)!,
                          Color.lerp(const Color(0xFFC8E6C9),
                              const Color(0xFFA5D6A7), t)!,
                          Color.lerp(const Color(0xFFA5D6A7),
                              const Color(0xFF81C784), t)!,
                        ],
                      ),
                    ),
                    child: Stack(children: [
                      Opacity(
                        opacity: 0.18,
                        child: SizedBox.expand(
                          child: Image.asset(
                            'assets/picture/othervege_wp.jpg',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            errorBuilder: (c, e, s) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      // Fallback to category icon if wallpaper missing
                      Opacity(
                        opacity: 0.10,
                        child: SizedBox.expand(
                          child: Image.asset(
                            'assets/picture/otherveg.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                            errorBuilder: (c, e, s) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ]),
                  );
                },
              ),
            ),
            FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Section
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.1),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.green.withOpacity(0.05),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.green.withOpacity(0.4),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.1),
                                  blurRadius: 35,
                                  offset: const Offset(0, 15),
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/picture/otherveg.png',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[200],
                                    child: const Icon(
                                      Icons.restaurant,
                                      color: Colors.grey,
                                      size: 50,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            L10n.of().otherVegetablesIntake,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 28,
                                ),
                            textAlign: TextAlign.center,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              L10n.of().reportOtherVegetablesConsumption,
                              style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2-Column Grid of Food Items
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: _otherVegetableItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodItemCard(
                            _otherVegetableItems[index], index);
                      },
                    ),

                    const SizedBox(height: 24),

                    // Progress and Score Section
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.green.withOpacity(0.15),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.08),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.green.withOpacity(0.04),
                            blurRadius: 40,
                            offset: const Offset(0, 20),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ...[
                            const SizedBox(height: 20),
                            Builder(builder: (context) {
                              final double score = _calculateScore();
                              final Color tone = _scoreColor(score);
                              final Color soft = tone.withOpacity(0.12);
                              final Color border = tone.withOpacity(0.35);

                              return Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: soft,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(color: border, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: tone.withOpacity(0.16),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      L10n.of().yourMyMinddScore,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.black87,
                                        letterSpacing: 0.2,
                                      ),
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      L10n.of().otherVegetables,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 28, vertical: 20),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                            color: border, width: 2.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: tone.withOpacity(0.18),
                                            blurRadius: 18,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        score.toStringAsFixed(1),
                                        style: TextStyle(
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                          color: tone.withOpacity(0.95),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],

                          const SizedBox(height: 20),

                          // Calculate Score Button
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _calculateAndReturn,
                              icon: const Icon(Icons.calculate, size: 26),
                              label: Text(
                                L10n.of().continueToNextAssessment,
                                style: TextStyle(
                                    fontSize: 19, fontWeight: FontWeight.bold),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.green[600],
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 22),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                elevation: 8,
                                shadowColor: Colors.green.withOpacity(0.3),
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildFoodItemCard(OtherVegetableItem item, int index) {
    final isCompleted = _consumed.containsKey(item.name);
    final isConsumed = _consumed[item.name] ?? false;
    final currentFrequency = _frequency[item.name] ?? '';
    final currentServingSize = _servingSize[item.name] ?? '';
    final currentTimes = _times[item.name] ?? '';

    return GestureDetector(
      onTap: () => _showFoodQuestionnaire(item, index),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isCompleted
                ? (isConsumed
                    ? Colors.green.withOpacity(0.4)
                    : Colors.red.withOpacity(0.4))
                : Colors.grey.withOpacity(0.2),
            width: isCompleted ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? (isConsumed
                      ? Colors.green.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15))
                  : Colors.black.withOpacity(0.08),
              blurRadius: isCompleted ? 15 : 10,
              offset: const Offset(0, 6),
              spreadRadius: 1,
            ),
            BoxShadow(
              color: isCompleted
                  ? (isConsumed
                      ? Colors.green.withOpacity(0.08)
                      : Colors.red.withOpacity(0.08))
                  : Colors.black.withOpacity(0.04),
              blurRadius: isCompleted ? 25 : 20,
              offset: const Offset(0, 12),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Food Image
              Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: isCompleted
                        ? (isConsumed
                            ? Colors.green.withOpacity(0.5)
                            : Colors.red.withOpacity(0.5))
                        : Colors.grey.withOpacity(0.3),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isCompleted
                          ? (isConsumed
                              ? Colors.green.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2))
                          : Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: isCompleted
                          ? (isConsumed
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1))
                          : Colors.black.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Icon(
                          Icons.restaurant,
                          color: Colors.grey[400],
                          size: 40,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Food Name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontStyle: Language.code == 'ms'
                        ? FontStyle.normal
                        : (_shouldBeItalic(item.name)
                        ? FontStyle.italic
                            : FontStyle.normal),
                    color: isCompleted
                        ? (isConsumed ? Colors.green[700] : Colors.red[700])
                        : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.visible,
                ),
              ),

              const SizedBox(height: 4),

              // Status Indicator
              if (isCompleted) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: isConsumed
                        ? Colors.green.withOpacity(0.12)
                        : Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isConsumed
                          ? Colors.green.withOpacity(0.4)
                          : Colors.red.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isConsumed
                            ? Colors.green.withOpacity(0.15)
                            : Colors.red.withOpacity(0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: isConsumed
                            ? Colors.green.withOpacity(0.08)
                            : Colors.red.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Text(
                    isConsumed
                        ? _formatConsumptionDisplay(
                            currentServingSize, currentFrequency, currentTimes)
                        : L10n.of().notConsumed,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isConsumed ? Colors.green[700] : Colors.red[700],
                      letterSpacing: 0.2,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.visible,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFoodQuestionnaire(OtherVegetableItem item, int index) {
    _showFrequencyQuestion(item, index);
  }

  void _showFrequencyQuestion(OtherVegetableItem item, int index) {
    String frequency = _frequency[item.name] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.green.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant,
                          color: Colors.green, size: 30);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${index + 1}. ${item.name}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L10n.of().howOftenConsume,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: 16),

              // Frequency Radio Buttons
              ...[
                {'display': L10n.of().daily, 'value': 'Daily'},
                {'display': L10n.of().weekly, 'value': 'Weekly'},
                {'display': L10n.of().monthly, 'value': 'Monthly'},
              ].map((freqMap) {
                final freqDisplay = freqMap['display'] as String;
                final freqValue = freqMap['value'] as String;
                final isSelected = frequency == freqValue;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () {
                      setDialogState(() {
                        frequency = freqValue;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.green
                              : Colors.grey.withOpacity(0.3),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Radio<String>(
                            value: freqValue,
                            groupValue: frequency,
                            onChanged: (value) {
                              setDialogState(() {
                                frequency = value ?? '';
                              });
                            },
                            activeColor: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              freqDisplay,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                                color: isSelected
                                  ? Colors.green[700]
                                  : Colors.black87,
                              ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Skip means not consumed (0.0 score)
                setState(() {
                  _consumed[item.name] = false;
                  _frequency[item.name] = '';
                  _servingSize[item.name] = '';
                  _times[item.name] = '';
                });
                Navigator.of(ctx).pop();
              },
              child: Text(L10n.of().skip, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: frequency.isNotEmpty
                  ? () {
                      Navigator.of(ctx).pop();
                      _showTimesQuestion(item, index, frequency);
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(L10n.of().next,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showTimesQuestion(
      OtherVegetableItem item, int index, String frequency) {
    String times = '1'; // Default value

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.green.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant,
                          color: Colors.green, size: 30);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${index + 1}. ${item.name}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder: (context) {
                  final l10n = L10n.of();
                  String period = frequency == 'Daily'
                      ? l10n.daily.toLowerCase()
                      : frequency == 'Weekly'
                          ? l10n.weekly.toLowerCase()
                          : l10n.monthly.toLowerCase();
                  return Text(
                    l10n.howManyTimesPer(period),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  );
                },
              ),
              const SizedBox(height: 16),

              // Dropdown for times (1-10)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: times,
                    isExpanded: true,
                    items: List.generate(10, (i) => (i + 1).toString())
                        .map((value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          '$value ${L10n.of().timeOrTimes(int.parse(value))}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        times = value ?? '1';
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(L10n.of().back, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _showServingSizeQuestion(item, index, frequency, times);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(L10n.of().next,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showServingSizeQuestion(
      OtherVegetableItem item, int index, String frequency, String times) {
    String servingSize = _servingSize[item.name] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.green.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant,
                          color: Colors.green, size: 30);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${index + 1}. ${item.name}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    L10n.of().howMuchConsume,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                    softWrap: true,
                    overflow: TextOverflow.visible,
                  ),
                  const SizedBox(height: 16),

                  // Serving Size Guide
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blue.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.blue[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                L10n.of().servingSizeGuide,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildServingSizeGuide(item),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Serving Size Radio Buttons (1-5)
                  ...List.generate(5, (i) {
                    final size = (i + 1).toString();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            servingSize = size;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: servingSize == size
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: servingSize == size
                                  ? Colors.blue
                                  : Colors.grey.withOpacity(0.3),
                              width: servingSize == size ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio<String>(
                                value: size,
                                groupValue: servingSize,
                                onChanged: (value) {
                                  setDialogState(() {
                                    servingSize = value ?? '';
                                  });
                                },
                                activeColor: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$size ${L10n.of().servingOrServings(int.parse(size))}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: servingSize == size
                                      ? Colors.blue[700]
                                      : Colors.black87,
                                  ),
                                  softWrap: true,
                                  overflow: TextOverflow.visible,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(L10n.of().back, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: servingSize.isNotEmpty
                  ? () {
                      // Save all data
                      setState(() {
                        _consumed[item.name] = true;
                        _frequency[item.name] = frequency;
                        _servingSize[item.name] = servingSize;
                        _times[item.name] = times;
                      });
                      Navigator.of(ctx).pop();
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(L10n.of().save,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
