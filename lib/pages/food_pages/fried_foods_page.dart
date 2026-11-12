import 'package:flutter/material.dart';
import '../../utils/l10n.dart';

class FriedFoodsPage extends StatefulWidget {
  static const String routeName = '/fried_foods';

  const FriedFoodsPage({super.key});

  @override
  State<FriedFoodsPage> createState() => _FriedFoodsPageState();
}

class FriedFoodItem {
  final String name;
  final String displayName;
  final String image;
  final String servingText;

  FriedFoodItem({
    required this.name,
    required this.displayName,
    required this.image,
    this.servingText = '1 serving = 1 piece',
  });
}

class _FriedFoodsPageState extends State<FriedFoodsPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bgController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _bgAnimation;

  // Track consumption for each food item
  final Map<String, bool> _consumed = {};
  final Map<String, String> _frequency = {};
  final Map<String, String> _servingSize = {};
  final Map<String, String> _times = {}; // number of times per period

  List<FriedFoodItem> get _friedFoodItems {
    final l10n = L10n.of();
    return [
    FriedFoodItem(
      name: 'Keropok ikan',
        displayName: l10n.keropokIkan,
      image: 'keropok_ikan.png',
        servingText: l10n.serving3Pieces,
    ),
    FriedFoodItem(
      name: 'Pisang goreng',
        displayName: l10n.pisangGoreng,
      image: 'pisang_goreng.png',
        servingText: l10n.serving3Pieces,
    ),
    FriedFoodItem(
      name: 'Keropok lekor',
        displayName: l10n.keropokLekor,
      image: 'keropok_lekor.png',
        servingText: l10n.serving3Pieces,
    ),
    FriedFoodItem(
      name: 'Kerepek ubi kayu/ubi kentang/bawang/pisang',
        displayName: l10n.kerepekUbiKayu,
      image: 'kerepek_ubi_kayu.png',
        servingText: l10n.serving6Pieces,
    ),
    FriedFoodItem(
      name: 'Rempeyek',
        displayName: l10n.rempeyek,
      image: 'rempeyek.png',
        servingText: l10n.serving3Pieces,
    ),
    FriedFoodItem(
      name: 'Cempedak goreng',
        displayName: l10n.cempedakGoreng,
      image: 'cempedak_goreng.png',
        servingText: l10n.serving3Pieces,
    ),
    FriedFoodItem(
      name: 'Cucur udang',
        displayName: l10n.cucurUdang,
      image: 'cucur_udang.png',
        servingText: l10n.serving1Plate,
    ),
    FriedFoodItem(
      name: 'Cucur bawang',
        displayName: l10n.cucurBawang,
      image: 'cucur_bawang.png',
        servingText: l10n.serving1Plate,
    ),
    FriedFoodItem(
      name: 'Cucur bilis',
        displayName: l10n.cucurBilis,
      image: 'cucur_bilis.png',
        servingText: l10n.serving1Plate,
    ),
    FriedFoodItem(
      name: 'Karipap',
        displayName: l10n.karipap,
      image: 'karipap.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Popia',
        displayName: l10n.popia,
      image: 'popia.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Vadai',
        displayName: l10n.vadai,
      image: 'vadai.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Ham-chim-penr',
        displayName: l10n.hamChimPeng,
      image: 'ham_chim_penr.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Puri',
        displayName: l10n.puri,
      image: 'puri.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Keria',
        displayName: l10n.keria,
      image: 'keria.png',
        servingText: l10n.serving1Piece,
    ),
    FriedFoodItem(
      name: 'Peneram',
        displayName: l10n.peneram,
      image: 'peneram.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Fried doughstick',
        displayName: l10n.friedDoughstick,
        image: 'fried_doughstick.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'French fries',
        displayName: l10n.frenchFries,
        image: 'french_fries.png',
        servingText: l10n.servingHalfCup,
      ),
      FriedFoodItem(
        name: 'Nugget',
        displayName: l10n.nugget,
        image: 'nugget.png',
        servingText: l10n.serving3Pieces,
      ),
      FriedFoodItem(
        name: 'Samosa',
        displayName: l10n.samosa,
        image: 'samosa.png',
        servingText: l10n.serving1Piece,
    ),
      FriedFoodItem(
        name: 'Cucur badak',
        displayName: l10n.cucurBadak,
        image: 'cucur_badak.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Cekodok pisang',
        displayName: l10n.cekodokPisang,
        image: 'cekodok_pisang.png',
        servingText: l10n.serving3Pieces,
      ),
      FriedFoodItem(
        name: 'Cek mek',
        displayName: l10n.cekMek,
        image: 'cek_mek.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Keledek goreng',
        displayName: l10n.keledekGoreng,
        image: 'keledek_goreng.png',
        servingText: l10n.serving3Pieces,
      ),
      FriedFoodItem(
        name: 'Kasturi',
        displayName: l10n.kasturi,
        image: 'kasturi.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Roti goreng',
        displayName: l10n.rotiGoreng,
        image: 'roti_goreng.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Muruku',
        displayName: l10n.muruku,
        image: 'muruku.png',
        servingText: l10n.servingHalfCup,
      ),
      FriedFoodItem(
        name: 'Beef/Chicken Burger',
        displayName: l10n.beefChickenBurger,
        image: 'burger.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Fried chicken',
        displayName: l10n.friedChicken,
        image: 'fried_chicken.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Fish/Squid balls',
        displayName: l10n.fishSquidBalls,
        image: 'fish_balls.png',
        servingText: l10n.serving3PiecesStick,
      ),
      FriedFoodItem(
        name: 'Sausage',
        displayName: l10n.sausage,
        image: 'sausage.png',
        servingText: l10n.serving1Piece,
      ),
      FriedFoodItem(
        name: 'Pizza',
        displayName: l10n.pizza,
        image: 'pizza.png',
        servingText: l10n.serving1RegularSlice,
    ),
  ];
  }

  bool _shouldBeItalic(String itemName) {
    const nonItalic = {
      'Fried doughstick',
      'French fries',
      'Nugget',
      'Samosa',
      'Beef/Chicken Burger',
      'Fried chicken',
      'Fish/Squid balls',
      'Sausage',
      'Pizza',
    };
    return !nonItalic.contains(itemName);
  }

  // Special case: Nugget should be italic in Malay, normal in English
  bool _shouldBeItalicForLanguage(String itemName) {
    if (itemName == 'Nugget') {
      return Language.code == 'ms'; // Italic in Malay only
    }
    // For other items: italic in English if _shouldBeItalic returns true
    if (Language.code == 'ms') {
      return false; // Not italic in Malay for other items
    }
    return _shouldBeItalic(itemName); // Use existing logic for English
  }

  String _getIconFilename(String itemName, String fallbackImage) {
    switch (itemName) {
      case 'Keropok ikan':
        return 'keropokikanicon.png';
      case 'Pisang goreng':
        return 'pisanggorengicon.png';
      case 'Keropok lekor':
        return 'keropoklekoricon.png';
      case 'Kerepek ubi kayu/ubi kentang/bawang/pisang':
        return 'kerepekubikayuicon.png';
      case 'Rempeyek':
        return 'rempeyekicon.png';
      case 'Cempedak goreng':
        return 'cempedakgorengicon.png';
      case 'Cucur udang':
        return 'cucurudangicon.png';
      case 'Cucur bawang':
        return 'cucurbawangicon.png';
      case 'Cucur bilis':
        return 'cucurbilisicon.png';
      case 'Karipap':
        return 'karipapicon.png';
      case 'Popia':
        return 'popiaicon.png';
      case 'Vadai':
        return 'vadaiicon.png';
      case 'Ham-chim-penr':
        return 'hamchimpenricon.png';
      case 'Puri':
        return 'puriicon.png';
      case 'Keria':
        return 'keriaicon.png';
      case 'Peneram':
        return 'peneramicon.png';
      case 'Fried doughstick':
        return 'frieddoughstickicon.png';
      case 'French fries':
        return 'frenchfriesicon.png';
      case 'Nugget':
        return 'nuggeticon.png';
      case 'Samosa':
        return 'samosaicon.png';
      case 'Cucur badak':
        return 'cucurbadakicon.png';
      case 'Cekodok pisang':
        return 'cekodokpisangicon.png';
      case 'Cek mek':
        return 'cekmekicon.png';
      case 'Keledek goreng':
        return 'keledekgorengicon.png';
      case 'Kasturi':
        return 'kasturiicon.png';
      case 'Roti goreng':
        return 'rotigorengicon.png';
      case 'Muruku':
        return 'murukuicon.png';
      case 'Beef/Chicken Burger':
        return 'burgericon.png';
      case 'Fried chicken':
        return 'friedchickenicon.png';
      case 'Fish/Squid balls':
        return 'fishballsicon.png';
      case 'Sausage':
        return 'sausageicon.png';
      case 'Pizza':
        return 'pizzaicon.png';
      default:
        // Fallback: generate from image name
        final String baseName = fallbackImage.contains('.')
            ? fallbackImage.split('.').first
            : fallbackImage;
        return '${baseName.replaceAll('_', '')}icon.png';
    }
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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  // UI helper: color coding for category score (0.0, 0.5, 1.0)
  Color _scoreColor(double score) {
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5) return Colors.amber;
    return Colors.red;
  }

  double _calculateScore() {
    // Compute TOTAL servings per week for fried foods
    double totalServingsPerWeek = 0.0;

    for (var item in _friedFoodItems) {
      if (!(_consumed.containsKey(item.name) && _consumed[item.name] == true)) {
        continue;
      }

      final int servingSize = int.tryParse(_servingSize[item.name] ?? '') ?? 0;
      final int times = int.tryParse(_times[item.name] ?? '') ?? 0;
      final String frequency = _frequency[item.name] ?? '';

      double perWeekFactor;
      switch (frequency) {
        case 'Daily':
          perWeekFactor = 7.0; // times per day -> per week
          break;
        case 'Weekly':
          perWeekFactor = 1.0; // already per week
          break;
        case 'Monthly':
          perWeekFactor = 0.25; // 1/4 of monthly into weekly
          break;
        default:
          perWeekFactor = 0.0;
      }

      double servingsPerWeek = servingSize * times * perWeekFactor;
      totalServingsPerWeek += servingsPerWeek;
    }

    // Map to MY-MINDD score for fried/fast foods based on scoring table:
    // ≥4 servings/week -> 0.0, 1 to 3 servings/week -> 0.5, <1 serving/week -> 1.0
    if (totalServingsPerWeek >= 4.0) return 0.0;
    if (totalServingsPerWeek >= 1.0) return 0.5;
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

  Widget _buildServingSizeGuide(FriedFoodItem item) {
    // Generate icon filename based on item name
    String iconFilename = _getIconFilename(item.name, item.image);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.orange.withOpacity(0.1),
            Colors.orange.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildServingCard(
            iconPath: iconFilename,
            fallbackPath: item.image,
            itemName: item.name,
            description: item.servingText,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildServingCard({
    required String iconPath,
    required String fallbackPath,
    required String itemName,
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
              // Item Name
              Text(
                itemName,
                style: TextStyle(
                  fontSize: 16,
                  color: color.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  fontStyle: _shouldBeItalicForLanguage(itemName)
                      ? FontStyle.italic
                      : FontStyle.normal,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: 8),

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
                      // Try fallback image if available
                      if (fallbackPath.isNotEmpty) {
                        return Image.asset(
                          'assets/picture/$fallbackPath',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: color.withOpacity(0.1),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.restaurant,
                                    color: color,
                                    size: 50,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Image not found',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: color.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }
                      return Container(
                        color: color.withOpacity(0.1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant,
                              color: color,
                              size: 50,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Image not found',
                              style: TextStyle(
                                fontSize: 10,
                                color: color.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Description text with improved readability
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: color.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  height: 1.2,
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
          title: Text(L10n.of().friedFoodsIntake),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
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
                        'assets/picture/fried_wp.jpeg',
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => const SizedBox.shrink(),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Content
            FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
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
                          color: Colors.orange.withOpacity(0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.1),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.05),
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
                                color: Colors.orange.withOpacity(0.4),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                  spreadRadius: 2,
                                ),
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.1),
                                  blurRadius: 35,
                                  offset: const Offset(0, 15),
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/picture/fried.png',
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
                            L10n.of().friedFoodsIntake,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                  fontSize: 28,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.orange.withOpacity(0.2),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              L10n.of().reportFriedFoodsConsumption,
                              style: TextStyle(
                                color: Colors.orange[700],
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
                        childAspectRatio: 0.55,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: _friedFoodItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodItemCard(
                            _friedFoodItems[index], index);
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
                          color: Colors.orange.withOpacity(0.15),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.08),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.orange.withOpacity(0.04),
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
                                      L10n.of().friedFoods,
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
                                backgroundColor: Colors.orange[600],
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 22),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                elevation: 8,
                                shadowColor: Colors.orange.withOpacity(0.3),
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

  Widget _buildFoodItemCard(FriedFoodItem item, int index) {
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
                    ? Colors.orange.withOpacity(0.4)
                    : Colors.red.withOpacity(0.4))
                : Colors.grey.withOpacity(0.2),
            width: isCompleted ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isCompleted
                  ? (isConsumed
                      ? Colors.orange.withOpacity(0.15)
                      : Colors.red.withOpacity(0.15))
                  : Colors.black.withOpacity(0.08),
              blurRadius: isCompleted ? 15 : 10,
              offset: const Offset(0, 6),
              spreadRadius: 1,
            ),
            BoxShadow(
              color: isCompleted
                  ? (isConsumed
                      ? Colors.orange.withOpacity(0.08)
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
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: isCompleted
                        ? (isConsumed
                            ? Colors.orange.withOpacity(0.5)
                            : Colors.red.withOpacity(0.5))
                        : Colors.grey.withOpacity(0.3),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isCompleted
                          ? (isConsumed
                              ? Colors.orange.withOpacity(0.2)
                              : Colors.red.withOpacity(0.2))
                          : Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: isCompleted
                          ? (isConsumed
                              ? Colors.orange.withOpacity(0.1)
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
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  item.displayName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                      fontSize: 16,
                    fontStyle: _shouldBeItalicForLanguage(item.name)
                        ? FontStyle.italic
                        : FontStyle.normal,
                    color: isCompleted
                        ? (isConsumed ? Colors.orange[700] : Colors.red[700])
                        : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Status Indicator
              if (isCompleted) ...[
                Flexible(
                  child: Container(
                  padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: isConsumed
                        ? Colors.orange.withOpacity(0.12)
                        : Colors.red.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isConsumed
                          ? Colors.orange.withOpacity(0.4)
                          : Colors.red.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isConsumed
                            ? Colors.orange.withOpacity(0.15)
                            : Colors.red.withOpacity(0.15),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: isConsumed
                            ? Colors.orange.withOpacity(0.08)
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
                        fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isConsumed ? Colors.orange[700] : Colors.red[700],
                      letterSpacing: 0.2,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showFoodQuestionnaire(FriedFoodItem item, int index) {
    _showFrequencyQuestion(item, index);
  }

  void _showFrequencyQuestion(FriedFoodItem item, int index) {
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant, color: Colors.orange);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}. ${item.displayName}',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        fontStyle: _shouldBeItalicForLanguage(item.name)
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ],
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
                            ? Colors.orange.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.orange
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
                            activeColor: Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              freqDisplay,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                                color: isSelected
                                  ? Colors.orange[700]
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
                backgroundColor: Colors.orange,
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

  void _showTimesQuestion(FriedFoodItem item, int index, String frequency) {
    // Default to '1' if missing or empty to satisfy DropdownButton assertion
    String times =
        (_times[item.name]?.isNotEmpty == true) ? _times[item.name]! : '1';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('${index + 1}. ${item.displayName}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontStyle: _shouldBeItalicForLanguage(item.name)
                      ? FontStyle.italic
                      : FontStyle.normal)),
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
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: (times.isEmpty ? null : times),
                    isExpanded: true,
                    items:
                        List.generate(10, (i) => (i + 1).toString()).map((v) {
                      return DropdownMenuItem<String>(
                        value: v,
                        child: Text('$v ${L10n.of().timeOrTimes(int.parse(v))}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                    onChanged: (value) => setDialogState(() {
                      times = value ?? '';
                    }),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _showFrequencyQuestion(item, index);
              },
              child: const Text('Previous', style: TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: (times.isNotEmpty)
                  ? () {
                      Navigator.of(ctx).pop();
                      _showServingSizeQuestion(item, index, frequency, times);
                    }
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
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
      FriedFoodItem item, int index, String frequency, String times) {
    String servingSize = _servingSize[item.name] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('${index + 1}. ${item.displayName}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontStyle: _shouldBeItalicForLanguage(item.name)
                      ? FontStyle.italic
                      : FontStyle.normal)),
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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline,
                                color: Colors.orange[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                L10n.of().servingSizeGuide,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange[700],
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
                  ...List.generate(5, (i) {
                    final size = (i + 1).toString();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => setDialogState(() => servingSize = size),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: servingSize == size
                                ? Colors.orange.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: servingSize == size
                                  ? Colors.orange
                                  : Colors.grey.withOpacity(0.3),
                              width: servingSize == size ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Radio<String>(
                                value: size,
                                groupValue: servingSize,
                                onChanged: (v) =>
                                    setDialogState(() => servingSize = v ?? ''),
                                activeColor: Colors.orange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '$size ${L10n.of().servingOrServings(int.parse(size))}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: servingSize == size
                                          ? Colors.orange[700]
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
              onPressed: () {
                Navigator.of(ctx).pop();
                _showTimesQuestion(item, index, frequency);
              },
              child: Text(L10n.of().back, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: servingSize.isNotEmpty
                  ? () {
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
                backgroundColor: Colors.orange,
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
