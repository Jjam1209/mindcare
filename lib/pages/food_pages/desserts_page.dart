import 'package:flutter/material.dart';
import '../../utils/l10n.dart';

class DessertsPage extends StatefulWidget {
  static const String routeName = '/desserts';

  const DessertsPage({super.key});

  @override
  State<DessertsPage> createState() => _DessertsPageState();
}

class DessertItem {
  final String name;
  final String displayName;
  final String image;
  final String servingUnit;

  DessertItem({
    required this.name,
    required this.displayName,
    required this.image,
    required this.servingUnit,
  });
}

class _DessertsPageState extends State<DessertsPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bgController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _bgAnimation;

  // Track consumption for each food item
  final Map<String, bool> _consumed = {};
  final Map<String, String> _frequency = {};
  final Map<String, String> _servingSize = {};
  final Map<String, String> _times = {};

  // Only items with green ticks from the provided images
  List<DessertItem> get _dessertItems {
    final l10n = L10n.of();
    return [
    // From first image - Traditional kuih with green ticks
    DessertItem(
      name: 'Pulut panggang',
        displayName: l10n.pulutPanggang,
      image: 'pulut_panggang.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Kuih apam',
        displayName: l10n.kuihApam,
      image: 'apam.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Pau kaya/kacang merah/kelapa',
        displayName: l10n.pauKaya,
      image: 'pau_kaya.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Kuih talam/kasui/kuih lapis/seri muka/bingka/sekaya pulut',
        displayName: l10n.kuihTalam,
      image: 'kuih_talam.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Lepat ubi/lepat pisang',
        displayName: l10n.lepatUbiPisang,
      image: 'lepat_pisang.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Ketayap',
        displayName: l10n.ketayap,
      image: 'ketayap.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Tepung pelita',
        displayName: l10n.tepungPelita,
      image: 'tepung_pelita.png',
      servingUnit: 'piece',
    ),

    // From second image - Sweet drinks and foods with green ticks
    DessertItem(
      name: 'Carbonated drinks',
        displayName: l10n.carbonatedDrinks,
      image: 'minuman_berkorbonat.png',
      servingUnit: 'glass',
    ),
    DessertItem(
      name: 'Energy/Isotonic drinks',
        displayName: l10n.energyIsotonicDrinks,
      image: 'minuman_bertenaga.png',
      servingUnit: 'glass',
    ),
    DessertItem(
      name: 'Fruit juice (with sugar)',
        displayName: l10n.fruitJuiceSugar,
      image: 'jus_buah.png',
      servingUnit: 'glass',
    ),
    DessertItem(
      name: 'Condensed milk',
        displayName: l10n.condensedMilk,
      image: 'susu_pekat_manis.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Sugar',
        displayName: l10n.sugar,
      image: 'gula_pasir.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Honey',
        displayName: l10n.honey,
      image: 'madu.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Fruits jam',
        displayName: l10n.fruitsJam,
      image: 'jem_buah_buahan.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Kaya',
        displayName: l10n.kaya,
      image: 'kaya.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Chocolate spread',
        displayName: l10n.chocolateSpread,
      image: 'coklat.png',
      servingUnit: 'piece',
    ),

    // From third image - Modern desserts with green ticks
    DessertItem(
      name: 'Ice-cream',
        displayName: l10n.iceCream,
      image: 'aiskrim.png',
      servingUnit: 'cup',
    ),
    DessertItem(
      name: 'Chocolate bar',
        displayName: l10n.chocolateBar,
      image: 'coklat_bar.png',
      servingUnit: 'bar',
    ),
    DessertItem(
      name: 'Sweets',
        displayName: l10n.sweets,
      image: 'gula_gula.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Teh susu',
        displayName: l10n.tehSusu,
      image: 'teh_susu.png',
      servingUnit: 'glass',
    ),
    DessertItem(
      name: '3 in 1 drinks',
        displayName: l10n.threeInOneDrinks,
      image: 'teh_3_dalam_1.png',
      servingUnit: 'sachet',
    ),
    DessertItem(
      name: 'Malted milk drink',
        displayName: l10n.maltedMilkDrink,
      image: 'minuman_bermalta.png',
      servingUnit: 'tablespoon',
    ),
    DessertItem(
      name: 'Kuih ang-kool',
        displayName: l10n.kuihAngKool,
      image: 'kuih_ang_kool.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Putu piring',
        displayName: l10n.putuPiring,
      image: 'putu_piring.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Putu mayam',
        displayName: l10n.putuMayam,
      image: 'putu_mayam.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Kuih koci',
        displayName: l10n.kuihKoci,
      image: 'kuih_koci.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Sekaya',
        displayName: l10n.sekaya,
      image: 'sekaya.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Nagasari',
        displayName: l10n.nagasari,
      image: 'nagasari.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Bubur kacang hijau/durian/jagung/kacang merah/pulut hitam',
        displayName: l10n.buburKacang,
      image: 'bubur_kacang.png',
      servingUnit: 'bowl',
    ),
    DessertItem(
      name: 'Pengat pisang/keledek',
        displayName: l10n.pengatPisang,
      image: 'pengat_pisang.png',
      servingUnit: 'bowl',
    ),
    DessertItem(
      name: 'Puding/agar-agar',
        displayName: l10n.agarAgar,
      image: 'agar_agar.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Ais kacang',
        displayName: l10n.aisKacang,
      image: 'ais_kacang.png',
      servingUnit: 'bowl',
    ),
    DessertItem(
      name: 'Laddoo',
        displayName: l10n.laddoo,
      image: 'laddoo.png',
      servingUnit: 'piece',
    ),
    DessertItem(
      name: 'Cendol',
        displayName: l10n.cendol,
      image: 'cendol.png',
      servingUnit: 'bowl',
    ),
      DessertItem(
        name: 'Kuih Lapis',
        displayName: l10n.kuihLapis,
        image: 'kuih_lapis.png',
        servingUnit: 'piece',
      ),
      DessertItem(
        name: 'Sweet potato soup',
        displayName: l10n.sweetPotatoSoup,
        image: 'sweet_potato_soup.png',
        servingUnit: 'bowl',
      ),
      DessertItem(
        name: 'Pulut inti',
        displayName: l10n.pulutInti,
        image: 'pulut_inti.png',
        servingUnit: 'piece',
      ),
      DessertItem(
        name: 'Chocolate/cheese/butter/sponge cake',
        displayName: l10n.chocolateCheeseCake,
        image: 'chocolate_cake.png',
        servingUnit: 'piece',
      ),
      DessertItem(
        name: 'Doughnut/Donut',
        displayName: l10n.doughnutDonut,
        image: 'doughnut.png',
        servingUnit: 'piece',
      ),
      DessertItem(
        name: 'Kopi susu',
        displayName: l10n.kopiSusu,
        image: 'kopi_susu.png',
        servingUnit: 'glass',
      ),
      DessertItem(
        name: 'Cocoa drinks',
        displayName: l10n.cocoaDrinks,
        image: 'cocoa_drinks.png',
        servingUnit: 'glass',
      ),
      DessertItem(
        name: "Kopi 'O'",
        displayName: l10n.kopiO,
        image: 'kopi_o.png',
        servingUnit: 'glass',
      ),
      DessertItem(
        name: "Teh 'O'",
        displayName: l10n.tehO,
        image: 'teh_o.png',
        servingUnit: 'glass',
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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  // UI helper: check if item name should be italic (all items except specified exceptions)
  bool _shouldBeItalic(String itemName) {
    final nonItalicItems = [
      'Malted milk drink',
      '3 in 1 drinks',
      'Sweets',
      'Chocolate bar',
      'Ice-cream',
      'Chocolate spread',
      'Fruits jam',
      'Honey',
      'Sugar',
      'Condensed milk',
      'Fruit juice (with sugar)',
      'Energy/Isotonic drinks',
      'Carbonated drinks',
      'Sweet potato soup',
      'Chocolate/cheese/butter/sponge cake',
      'Doughnut/Donut',
      'Cocoa drinks',
    ];
    return !nonItalicItems.contains(itemName);
  }

  // UI helper: color coding for category score (0.0, 0.5, 1.0)
  Color _scoreColor(double score) {
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5)
      return Colors.orange.shade700; // Darker orange for better readability
    return Colors.red;
  }

  double _calculateScore() {
    // Compute TOTAL servings per week for desserts and sweetened beverages
    double totalServingsPerWeek = 0.0;

    for (var item in _dessertItems) {
      if (!(_consumed.containsKey(item.name) && _consumed[item.name] == true)) {
        continue;
      }

      final int servingSize = int.tryParse(_servingSize[item.name] ?? '') ?? 0;
      final int times = int.tryParse(_times[item.name] ?? '') ?? 0;
      final String frequency = _frequency[item.name] ?? '';

      double perWeekFactor;
      switch (frequency) {
        case 'Daily':
          perWeekFactor = 7.0; // 7 days per week
          break;
        case 'Weekly':
          perWeekFactor = 1.0; // 1 week per week
          break;
        case 'Monthly':
          perWeekFactor = 0.25; // 1/4 week per month (4 weeks per month)
          break;
        default:
          perWeekFactor = 0.0;
      }

      double servingsPerWeek = servingSize * times * perWeekFactor;
      totalServingsPerWeek += servingsPerWeek;
    }

    // Map to MY-MINDD score (Desserts, Sweetened Kuih & Beverages):
    // ≥7 servings/week -> 0.0, 5–6 servings/week -> 0.5, <5 -> 1.0
    if (totalServingsPerWeek >= 7.0) return 0.0;
    if (totalServingsPerWeek >= 5.0) return 0.5;
    return 1.0;
  }

  String _displayName(DessertItem item) {
    return Language.code == 'ms' ? item.displayName : item.name;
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

  String _getServingDescription(DessertItem item) {
    final l10n = L10n.of();
    switch (item.name) {
      // Traditional kuih
      case 'Pulut panggang':
        return l10n.serving1Piece;
      case 'Kuih apam':
        return l10n.serving3SmallPieces;
      case 'Pau kaya/kacang merah/kelapa':
        return l10n.servingHalfPiece;
      case 'Kuih talam/kasui/kuih lapis/seri muka/bingka/sekaya pulut':
        return l10n.servingHalfPiece;
      case 'Lepat ubi/lepat pisang':
        return l10n.servingOneThirdPiece;
      case 'Ketayap':
        return l10n.servingOneThirdPiece;
      case 'Tepung pelita':
        return l10n.serving1Piece;

      // Drinks & sweet foods
      case 'Carbonated drinks':
        return l10n.servingHalfGlass;
      case 'Energy/Isotonic drinks':
        return l10n.serving1Glass;
      case 'Fruit juice (with sugar)':
        return l10n.serving1Glass;
      case 'Condensed milk':
        return l10n.serving3TbspFlat;
      case 'Sugar':
        return l10n.serving1TbspHeap;
      case 'Honey':
        return l10n.serving2Tbsp;
      case 'Fruits jam':
        return l10n.serving1TbspHeap;
      case 'Kaya':
        return l10n.serving1TbspHeap;

      // Modern desserts
      case 'Chocolate':
        return l10n.serving1Piece;
      case 'Chocolate bar':
        return l10n.serving5Squares;
      case 'Ice-cream':
        return l10n.serving1Cup;
      case 'Sweets':
        return l10n.serving3Pieces;
      case 'Teh susu':
        return l10n.serving1Glass;
      case '3 in 1 drinks':
        return l10n.serving1Sachet;
      case 'Malted milk drink':
        return l10n.serving2TbspFlat;

      // Additional traditional kuih
      case 'Kuih ang-kool':
        return l10n.serving1Piece;
      case 'Putu piring':
        return l10n.serving1Piece;
      case 'Putu mayam':
        return l10n.serving1Piece;
      case 'Kuih koci':
        return l10n.serving1Piece;
      case 'Sekaya':
        return l10n.serving1Piece;
      case 'Nagasari':
        return l10n.serving1Piece;
      case 'Bubur kacang hijau/durian/jagung/kacang merah/pulut hitam':
        return l10n.servingHalfSmallBowl;
      case 'Pengat pisang/keledek':
        return l10n.servingHalfSmallBowl;
      case 'Puding/agar-agar':
        return l10n.serving1Piece;
      case 'Ais kacang':
        return l10n.serving1SmallBowl;
      case 'Laddoo':
        return l10n.serving1Piece;
      case 'Cendol':
        return l10n.serving1SmallBowl;
      case 'Kuih Lapis':
        return l10n.serving1Piece;
      case 'Sweet potato soup':
        return l10n.serving1SmallBowl;
      case 'Pulut inti':
        return l10n.serving1Piece;
      case 'Chocolate/cheese/butter/sponge cake':
        return l10n.serving1Piece;
      case 'Doughnut/Donut':
        return l10n.servingOneThirdPiece;
      case 'Kopi susu':
        return l10n.serving1Glass;
      case 'Cocoa drinks':
        return l10n.serving1Glass;
      case "Kopi 'O'":
        return l10n.serving1Glass;
      case "Teh 'O'":
        return l10n.serving1Glass;

      default:
        // Fallback: use serving unit
        return l10n.servingEquals('1 ${item.servingUnit}');
    }
  }

  String _getIconFilename(DessertItem item) {
    // Map item names to specific icon filenames
    switch (item.name) {
      case 'Pau kaya/kacang merah/kelapa':
        return 'pau_icon.png';
      case 'Kuih talam/kasui/kuih lapis/seri muka/bingka/sekaya pulut':
        return 'kuih_icon.png';
      case 'Lepat ubi':
      case 'Lepat pisang':
        return 'lepat_icon.png';
      case 'Tepung pelita':
        return 'tepung_icon.png';
      case 'Ketayap':
        return 'ketayap_icon.png';
      case 'Apam':
        return 'apam_icon.png';
      // Specific icon filenames for items from serving size guide images
      case 'Kuih ang-kool':
        return 'kuihangkoolicon.png';
      case 'Putu piring':
        return 'putupiringicon.png';
      case 'Putu mayam':
        return 'putumayamicon.png';
      case 'Kuih koci':
        return 'kuihkociicon.png';
      case 'Sekaya':
        return 'sekayaicon.png';
      case 'Nagasari':
        return 'nagasariicon.png';
      case 'Bubur kacang hijau/durian/jagung/kacang merah/pulut hitam':
        return 'buburkacangicon.png';
      case 'Pengat pisang/keledek':
        return 'pengatpisangicon.png';
      case 'Puding/agar-agar':
        return 'agaragaricon.png';
      case 'Ais kacang':
        return 'aiskacangicon.png';
      case 'Laddoo':
        return 'laddooicon.png';
      case 'Cendol':
        return 'cendolicon.png';
      case 'Kuih Lapis':
        return 'kuihlapisicon.png';
      case 'Sweet potato soup':
        return 'sweetpotatosoupicon.png';
      case 'Pulut inti':
        return 'pulutintiicon.png';
      case 'Chocolate/cheese/butter/sponge cake':
        return 'cakeicon.png';
      case 'Doughnut/Donut':
        return 'doughnuticon.png';
      case 'Kopi susu':
        return 'kopisusuicon.png';
      case 'Cocoa drinks':
        return 'cocoadrinksicon.png';
      case "Kopi 'O'":
        return 'kopioicon.png';
      case "Teh 'O'":
        return 'tehoicon.png';
      default:
        // For other items, add "icon" as suffix to image filename
        final baseName =
            item.image.contains('.') ? item.image.split('.').first : item.image;
        return '${baseName}_icon.png';
    }
  }

  Widget _buildServingSizeGuide(DessertItem item) {
    // Use specific icon filename based on item name, or default pattern
    String iconFilename = _getIconFilename(item);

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
            itemName: _displayName(item),
            description: _getServingDescription(item),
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
                  fontStyle: Language.code == 'ms'
                      ? FontStyle.normal
                      : (_shouldBeItalic(itemName)
                      ? FontStyle.italic
                          : FontStyle.normal),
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
          title: Text(L10n.of().dessertsIntake),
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
                        'assets/picture/dessert_wp.jpeg',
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
                                'assets/picture/dessert.png',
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
                            L10n.of().dessertsIntake,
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
                              L10n.of().reportDessertsConsumption,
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
                      itemCount: _dessertItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodItemCard(_dessertItems[index], index);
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
                                      L10n.of().desserts,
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

  Widget _buildFoodItemCard(DessertItem item, int index) {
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
                  _displayName(item),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                      fontSize: 16,
                    fontStyle: Language.code == 'ms'
                        ? FontStyle.normal
                        : (_shouldBeItalic(item.name)
                        ? FontStyle.italic
                            : FontStyle.normal),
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

  void _showFoodQuestionnaire(DessertItem item, int index) {
    _showFrequencyQuestion(item, index);
  }

  void _showFrequencyQuestion(DessertItem item, int index) {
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
                      color: Colors.orange.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.withOpacity(0.1),
                        child: Icon(Icons.restaurant,
                            color: Colors.orange, size: 30),
                      );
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
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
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

  void _showTimesQuestion(DessertItem item, int index, String frequency) {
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
                      color: Colors.orange.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.withOpacity(0.1),
                        child: Icon(Icons.restaurant,
                            color: Colors.orange, size: 30),
                      );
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
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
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
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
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
              onPressed: () {
                Navigator.of(ctx).pop();
                _showFrequencyQuestion(item, index);
              },
              child: Text(L10n.of().back, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                _showServingSizeQuestion(item, index, frequency, times);
              },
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
      DessertItem item, int index, String frequency, String times) {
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
                      color: Colors.orange.withOpacity(0.3), width: 2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.orange.withOpacity(0.1),
                        child: Icon(Icons.restaurant,
                            color: Colors.orange, size: 30),
                      );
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
                      fontStyle: Language.code == 'ms'
                          ? FontStyle.normal
                          : (_shouldBeItalic(item.name)
                          ? FontStyle.italic
                              : FontStyle.normal)),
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
              onPressed: () {
                Navigator.of(ctx).pop();
                _showTimesQuestion(item, index, frequency);
              },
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
