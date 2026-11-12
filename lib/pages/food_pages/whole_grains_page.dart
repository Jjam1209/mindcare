import 'package:flutter/material.dart';
import '../../utils/l10n.dart';

class WholeGrainsPage extends StatefulWidget {
  static const String routeName = '/whole_grains';

  const WholeGrainsPage({super.key});

  @override
  State<WholeGrainsPage> createState() => _WholeGrainsPageState();
}

class _WholeGrainsPageState extends State<WholeGrainsPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bgController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _bgAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollDown = true;

  // Track consumption for each food item
  final Map<String, bool> _consumed = {};
  final Map<String, String> _frequency = {};
  final Map<String, String> _servingSize = {};
  final Map<String, String> _times = {};

  List<WholeGrainItem> get _wholeGrainItems {
    final l10n = L10n.of();
    return [
    WholeGrainItem(
      name: 'Brown Rice',
        malayName: l10n.brownRice,
      image: 'brownrice.png',
      servingUnit: 'cup',
    ),
    WholeGrainItem(
      name: 'Chapati',
        malayName: l10n.chapati,
      image: 'chapati.png',
      servingUnit: 'ladle',
    ),
    WholeGrainItem(
      name: 'Corn',
        malayName: l10n.corn,
      image: 'tosai.png',
      servingUnit: 'piece',
    ),
    WholeGrainItem(
      name: 'Breakfast Cereal',
        malayName: l10n.breakfastCereal,
      image: 'cereal.png',
      servingUnit: 'cup',
      examples: 'Cornflakes, Nestum, Coco Crunch',
    ),
    WholeGrainItem(
      name: 'Instant Oats',
        malayName: l10n.instantOats,
      image: 'oat.png',
      servingUnit: 'cup',
    ),
    WholeGrainItem(
      name: 'Whole Grain Bread',
        malayName: l10n.wholeGrainBread,
      image: 'wgbread.png',
      servingUnit: 'piece',
    ),
    WholeGrainItem(
      name: 'Whole Meal Bread',
        malayName: l10n.wholeMealBread,
      image: 'wmbread.png',
      servingUnit: 'piece',
    ),
    WholeGrainItem(
      name: 'Wholemeal Cracker',
        malayName: l10n.wholemealCracker,
      image: 'wmcracker.png',
      servingUnit: 'piece',
    ),
      WholeGrainItem(
        name: 'Millet',
        malayName: l10n.millet,
        image: 'millet.png',
        servingUnit: 'cup',
      ),
      WholeGrainItem(
        name: 'Rolled Oats',
        malayName: l10n.rolledOats,
        image: 'rolledoats.png',
        servingUnit: 'cup',
      ),
      WholeGrainItem(
        name: 'Cornflakes',
        malayName: l10n.cornflakesEmpingJagung,
        image: 'cornflakes.png',
        servingUnit: 'cup',
      ),
      WholeGrainItem(
        name: 'Nestum',
        malayName: l10n.nestum,
        image: 'nestum.png',
        servingUnit: 'tablespoon',
      ),
      WholeGrainItem(
        name: 'Oat Crackers',
        malayName: l10n.oatCrackers,
        image: 'oat_crackers.png',
        servingUnit: 'piece',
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
    
    // Listen to scroll position to hide/show the scroll down button
    _scrollController.addListener(_onScroll);
  }
  
  void _onScroll() {
    // Hide button when user is near the bottom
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

  // UI helper: color coding for category score (0.0, 0.5, 1.0)
  Color _scoreColor(double score) {
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5) return Colors.amber;
    return Colors.red;
  }

  double _calculateScore() {
    // Compute TOTAL servings per day across whole grains category
    double totalServingsPerDay = 0.0;

    for (var item in _wholeGrainItems) {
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

      // Snap around 1 and 3 as per guide
      if (servingsPerDay >= 0.8 && servingsPerDay < 1.2) {
        servingsPerDay = 1.0;
      } else if (servingsPerDay >= 2.8 && servingsPerDay < 3.2) {
        servingsPerDay = 3.0;
      }

      totalServingsPerDay += servingsPerDay;
    }

    // Map to MY-MINDD category score (only 0.0, 0.5, 1.0)
    if (totalServingsPerDay < 1.0) return 0.0;
    if (totalServingsPerDay < 3.0) return 0.5;
    return 1.0;
  }

  void _calculateAndReturn() {
    double score = _calculateScore();
    Navigator.of(context).pop(score);
  }

  String _displayName(WholeGrainItem item) {
    return Language.code == 'ms' ? item.malayName : item.name;
  }

  bool _shouldBeItalic(WholeGrainItem item) {
    // Rolled Oats italic in Malay
    if (item.name == 'Rolled Oats') {
      return Language.code == 'ms';
    }
    // Nestum italic in Malay only; Oat Crackers non-italic in Malay
    if (Language.code == 'ms' && item.name == 'Nestum') {
      return true;
    }
    // Cornflakes and Oat Crackers should not be italic
    return false;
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

  Widget _buildServingSizeGuide(WholeGrainItem item) {
    final l10n = L10n.of();
    // Define serving size guides for each food item
    final Map<String, Map<String, dynamic>> servingGuides = {
      'Brown Rice': {
        'icon': 'brownriceicon.png',
        'description': l10n.brownRiceServing1,
        'alternative': l10n.brownRiceServing2,
      },
      'Chapati': {
        'icon': 'chapatiicon.png',
        'description': l10n.chapatiServing,
        'alternative': '',
      },
      'Corn': {
        'icon': 'cornicon.png',
        'description': l10n.cornServing,
        'alternative': '',
      },
      'Breakfast Cereal': {
        'icon': 'cerealicon.png',
        'description': l10n.breakfastCerealServing,
        'alternative': '',
      },
      'Instant Oats': {
        'icon': 'oaticon.png',
        'description': l10n.instantOatsServing,
        'alternative': '',
      },
      'Whole Grain Bread': {
        'icon': 'wgbreadicon.png',
        'description': l10n.wholeGrainBreadServing,
        'alternative': '',
      },
      'Whole Meal Bread': {
        'icon': 'wmbreadicon.png',
        'description': l10n.wholeMealBreadServing,
        'alternative': '',
      },
      'Wholemeal Cracker': {
        'icon': 'wmcrackericon.png',
        'description': l10n.wholemealCrackerServing,
        'alternative': '',
      },
      'Millet': {
        'icon': 'milleticon.png',
        'description': l10n.milletServing,
        'alternative': '',
      },
      'Rolled Oats': {
        'icon': 'rolledoatsicon.png',
        'description': l10n.rolledOatsServing,
        'alternative': '',
      },
      'Cornflakes': {
        'icon': 'cornflakes_icon.png',
        'description': l10n.cornflakesServing,
        'alternative': '',
      },
      'Nestum': {
        'icon': 'nestum_icon.png',
        'description': l10n.nestumServing,
        'alternative': '',
      },
      'Oat Crackers': {
        'icon': 'oat_crackers_icon.png',
        'description': l10n.oatCrackersServing,
        'alternative': '',
      },
    };

    final guide = servingGuides[item.name] ??
        {
          'icon': 'defaulticon.png',
          'description': '1 serving = 1 ${item.servingUnit}',
          'alternative': '',
        };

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
          // Main serving guide with icon above text
          if (guide['alternative'].toString().isNotEmpty) ...[
            // Two serving styles in two rows for cooler layout
            Column(
              children: [
                // First row - Standard serving
                _buildServingCard(
                  iconPath: '${guide['icon']}',
                  description: guide['description'].toString(),
                  color: Colors.blue,
                ),
                const SizedBox(height: 12),
                // Second row - Alternative serving
                _buildServingCard(
                  iconPath: item.name == 'Brown Rice'
                      ? 'brownriceicon2.jpg'
                      : '${guide['icon']}'.replaceAll('.png', '2.png'),
                  description: guide['alternative'].toString(),
                  color: Colors.green,
                ),
              ],
            ),
          ] else ...[
            // Single serving style
            _buildServingCard(
              iconPath: '${guide['icon']}',
              description: guide['description'].toString(),
              color: Colors.blue,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServingCard({
    required String iconPath,
    required String description,
    required Color color,
    double imageHeight = 160,
    BoxFit imageFit = BoxFit.contain,
    EdgeInsets imagePadding = const EdgeInsets.all(10),
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive image height: scale based on screen width (40% of screen width, with min/max limits)
        final screenWidth = MediaQuery.of(context).size.width;
        final responsiveHeight = (screenWidth * 0.4).clamp(150.0, 300.0);
        // Use provided imageHeight if it's not the default, otherwise use responsive height
        final finalHeight = imageHeight == 160 ? responsiveHeight : imageHeight;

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
                height: finalHeight,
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
                  padding: imagePadding,
                  child: Image.asset(
                    'assets/picture/$iconPath',
                    fit: imageFit,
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
          title: Text(L10n.of().wholeGrainsIntake),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        floatingActionButton: _showScrollDown
            ? FloatingActionButton(
                onPressed: _scrollToBottom,
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                mini: false,
                tooltip: L10n.of().scrollToSubmit,
                child: const Icon(Icons.keyboard_arrow_down, size: 32),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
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
                    child: Opacity(
                      opacity: 0.18,
                      child: Image.asset(
                        'assets/picture/wholegrain_wp.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const SizedBox.shrink(),
                      ),
                    ),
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
                                'assets/picture/wgrain.png',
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
                            L10n.of().wholeGrainsIntake,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 28,
                                ),
                            textAlign: TextAlign.center,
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
                              L10n.of().reportConsumption,
                              style: TextStyle(
                                color: Colors.green[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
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
                      itemCount: _wholeGrainItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodItemCard(
                            _wholeGrainItems[index], index);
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
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      L10n.of().wholeGrain,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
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
                                style: const TextStyle(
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

  Widget _buildFoodItemCard(WholeGrainItem item, int index) {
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
                  _displayName(item),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontStyle: _shouldBeItalic(item)
                        ? FontStyle.italic
                        : FontStyle.normal,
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

  void _showFoodQuestionnaire(WholeGrainItem item, int index) {
    _showFrequencyQuestion(item, index);
  }

  void _showFrequencyQuestion(WholeGrainItem item, int index) {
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
                  '${index + 1}. ${_displayName(item)}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: _shouldBeItalic(item)
                          ? FontStyle.italic
                          : FontStyle.normal),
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
                        color: frequency == freqValue
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: frequency == freqValue
                              ? Colors.green
                              : Colors.grey.withOpacity(0.3),
                          width: frequency == freqValue ? 2 : 1,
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
                                color: frequency == freqValue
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

  void _showTimesQuestion(WholeGrainItem item, int index, String frequency) {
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
                  '${index + 1}. ${_displayName(item)}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: _shouldBeItalic(item)
                          ? FontStyle.italic
                          : FontStyle.normal),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L10n.of().howManyTimesPer(frequency == 'Daily'
                    ? L10n.of().daily.toLowerCase()
                    : frequency == 'Weekly'
                        ? L10n.of().weekly.toLowerCase()
                        : L10n.of().monthly.toLowerCase()),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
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
      WholeGrainItem item, int index, String frequency, String times) {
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
                  '${index + 1}. ${_displayName(item)}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontStyle: _shouldBeItalic(item)
                          ? FontStyle.italic
                          : FontStyle.normal),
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
                            Text(
                              L10n.of().servingSizeGuide,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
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
                              Text(
                                '$size ${L10n.of().servingOrServings(int.parse(size))}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: servingSize == size
                                      ? Colors.blue[700]
                                      : Colors.black87,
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

// Data class for whole grain items
class WholeGrainItem {
  final String name;
  final String malayName;
  final String image;
  final String servingUnit;
  final String? examples;

  const WholeGrainItem({
    required this.name,
    required this.malayName,
    required this.image,
    required this.servingUnit,
    this.examples,
  });
}
