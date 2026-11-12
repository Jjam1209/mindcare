import 'package:flutter/material.dart';
import '../../utils/l10n.dart';

class LegumesSoyPage extends StatefulWidget {
  static const String routeName = '/legumes_soy';

  const LegumesSoyPage({super.key});

  @override
  State<LegumesSoyPage> createState() => _LegumesSoyPageState();
}

class LegumesSoyItem {
  final String name;
  final String displayName;
  final String image;
  final String servingUnit;
  final String? examples;

  LegumesSoyItem({
    required this.name,
    required this.displayName,
    required this.image,
    required this.servingUnit,
    this.examples,
  });
}

class LegumesSoyCategory {
  final String name;
  final String image;
  final String examples;
  final Color color;
  final bool isDirect;

  LegumesSoyCategory({
    required this.name,
    required this.image,
    required this.examples,
    required this.color,
    this.isDirect = false,
  });
}

class _LegumesSoyPageState extends State<LegumesSoyPage>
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
  final Map<String, String> _times = {}; // number of times per period

  // Individual food items (15 total)
  List<LegumesSoyItem> get _legumesSoyItems {
    final l10n = L10n.of();
    return [
    // Nuts & Seeds (9 items)
    LegumesSoyItem(
      name: 'Peanuts',
        displayName: l10n.peanuts,
      image: 'peanuts.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Almond',
        displayName: l10n.almond,
      image: 'almond.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Pecans',
        displayName: l10n.pecans,
      image: 'pecans.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Walnut',
        displayName: l10n.walnut,
      image: 'walnut.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Cashew nuts',
        displayName: l10n.cashewNuts,
      image: 'cashew.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Sunflower seed',
        displayName: l10n.sunflowerSeed,
      image: 'kuaci.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Pistachio',
        displayName: l10n.pistachio,
      image: 'pistachio.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Pumpkin seed',
        displayName: l10n.pumpkinSeed,
      image: 'biji_labu.png',
      servingUnit: 'cup',
    ),

    // Legumes (2 items)
    LegumesSoyItem(
      name: 'Chickpeas',
        displayName: l10n.chickpeas,
      image: 'chickpeas.png',
      servingUnit: 'cup',
    ),
    LegumesSoyItem(
      name: 'Baked beans',
        displayName: l10n.bakedBeans,
      image: 'baked_beans.png',
      servingUnit: 'cup',
    ),

    // Soy Products (3 items)
    LegumesSoyItem(
      name: 'Tempeh',
        displayName: l10n.tempeh,
      image: 'tempeh.png',
      servingUnit: 'piece',
    ),
    LegumesSoyItem(
      name: 'Soft tauhu',
        displayName: l10n.softTauhu,
      image: 'soft_tauhu.png',
      servingUnit: 'box',
    ),
    LegumesSoyItem(
      name: 'Tau kua',
        displayName: l10n.tauKua,
      image: 'tau_kua.png',
      servingUnit: 'piece',
    ),
    LegumesSoyItem(
      name: 'Fucok',
        displayName: l10n.fucok,
      image: 'fucok.png',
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

  // UI helper: check if item name should be italic
  bool _shouldBeItalic(String itemName) {
    final italicItems = ['Tempeh', 'Soft tauhu', 'Tau kua', 'Fucok'];
    return italicItems.contains(itemName);
  }

  // UI helper: color coding for category score (0.0, 0.5, 1.0)
  Color _scoreColor(double score) {
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5) return Colors.amber;
    return Colors.red;
  }

  double _calculateScore() {
    // Compute TOTAL servings per week for legumes and soy
    double totalServingsPerWeek = 0.0;

    for (var item in _legumesSoyItems) {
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

    // Map to MY-MINDD score for legumes and soy based on scoring table:
    // <1 serving/week -> 0.0
    // 1 to <3 servings/week -> 0.5
    // ≥3 servings/week -> 1.0
    if (totalServingsPerWeek < 1.0) return 0.0;
    if (totalServingsPerWeek < 3.0) return 0.5;
    return 1.0;
  }

  String _displayName(LegumesSoyItem item) {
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

  void _showFoodQuestionnaire(LegumesSoyItem item, int index) {
    _showFrequencyQuestion(item, index);
  }

  void _showFrequencyQuestion(LegumesSoyItem item, int index) {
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
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/picture/${item.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant, color: Colors.green);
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
                      '${index + 1}. ${_displayName(item)}',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        fontStyle: Language.code == 'ms'
                            ? FontStyle.normal
                            : (_shouldBeItalic(item.name)
                              ? FontStyle.italic
                              : FontStyle.normal),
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

  void _showTimesQuestion(LegumesSoyItem item, int index, String frequency) {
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
          title: Text('${index + 1}. ${_displayName(item)}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontStyle: Language.code == 'ms'
                      ? FontStyle.normal
                      : (_shouldBeItalic(item.name)
                      ? FontStyle.italic
                          : FontStyle.normal))),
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
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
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
              child: Text(L10n.of().back, style: const TextStyle(fontSize: 16)),
            ),
            FilledButton(
              onPressed: (times.isNotEmpty)
                  ? () {
                      Navigator.of(ctx).pop();
                      _showServingSizeQuestion(item, index, frequency, times);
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

  void _showServingSizeQuestion(
      LegumesSoyItem item, int index, String frequency, String times) {
    String servingSize = _servingSize[item.name] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('${index + 1}. ${_displayName(item)}',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontStyle: Language.code == 'ms'
                      ? FontStyle.normal
                      : (_shouldBeItalic(item.name)
                      ? FontStyle.italic
                          : FontStyle.normal))),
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
                                onChanged: (v) =>
                                    setDialogState(() => servingSize = v ?? ''),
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

  Widget _buildServingSizeGuide(LegumesSoyItem item) {
    // Use specific icon filename based on item name
    String iconFilename = _getIconFilename(item.name);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.withOpacity(0.1),
            Colors.green.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.green.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Single serving guide for this specific item
          _buildServingCard(
            iconPath: iconFilename,
            fallbackPath: item.image,
            itemName: _displayName(item),
            description: _getServingDescription(item),
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  String _getIconFilename(String itemName) {
    // Map item names to specific icon filenames
    switch (itemName) {
      case 'Peanuts':
      case 'Almond':
      case 'Pecans':
      case 'Cashew nuts':
      case 'Pistachio':
        return 'nuticon.png';
      case 'Sunflower seed':
      case 'Pumpkin seed':
        return 'spoonicon.png';
      case 'Walnut':
        return 'walnuticon.png';
      case 'Chickpeas':
        return 'chickpeaicon.png';
      case 'Baked beans':
        return 'bakedbeanicon.png';
      case 'Tempeh':
        return 'tempehicon.png';
      case 'Soft tauhu':
        return 'softtauhuicon.png';
      case 'Tau kua':
        return 'taukuaicon.png';
      case 'Fucok':
        return 'fucokicon.png';
      case 'Dhal gravy':
        return 'dhalicon.png';
      case 'Peanut gravy':
        return 'nutgravyicon.png';
      default:
        // Fallback to default pattern if item not found
        return '${itemName.toLowerCase().replaceAll(' ', '')}icon.png';
    }
  }

  String _getServingDescription(LegumesSoyItem item) {
    final l10n = L10n.of();
    // Based on the images, return the appropriate serving description
    switch (item.name) {
      // Peanuts/almonds/cashew - @10pc/2 dessert spoon
      case 'Peanuts':
      case 'Almond':
      case 'Pecans':
      case 'Cashew nuts':
      case 'Pistachio':
        return l10n.serving10pcOr2DessertSpoon;
      // Walnut - 1 piece
      case 'Walnut':
        return l10n.serving1PieceNut;
      // Seeds - 2 dessert spoons (15g)
      case 'Sunflower seed':
      case 'Pumpkin seed':
        return l10n.serving2DessertSpoons15g;
      case 'Chickpeas':
        return l10n.serving1CupCooked;
      case 'Baked beans':
        return l10n.serving1HalfCupCooked;
      case 'Tempeh':
        return l10n.serving2Piece;
      case 'Soft tauhu':
        return l10n.serving1Box;
      case 'Tau kua':
        return l10n.serving1HalfPiece;
      case 'Fucok':
        return l10n.serving1Piece;
      default:
        return l10n.servingEquals('1 ${item.servingUnit}');
    }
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
          title: Text(L10n.of().legumesSoyIntake),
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
                    child: Opacity(
                      opacity: 0.18,
                      child: Image.asset(
                        'assets/picture/soy_wp.jpeg',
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
                                'assets/picture/soy.png',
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
                            L10n.of().legumesSoyIntake,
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
                              L10n.of().reportLegumesSoyConsumption,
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
                      itemCount: _legumesSoyItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodItemCard(
                            _legumesSoyItems[index], index);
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
                                      L10n.of().legumesSoy,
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

  Widget _buildFoodItemCard(LegumesSoyItem item, int index) {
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
}
