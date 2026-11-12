import 'package:flutter/material.dart';
import '../utils/test_state.dart' show ProgressState, CollectedData;
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/database_service.dart';

class MyMindTestPage extends StatefulWidget {
  static const String routeName = '/mymind_test';

  const MyMindTestPage({super.key});

  @override
  State<MyMindTestPage> createState() => _MyMindTestPageState();
}

class _MyMindTestPageState extends State<MyMindTestPage>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late Animation<double> _bgAnim;
  // Food categories based on MY-MINDD© scoring system
  List<FoodCategory> get _foodCategories {
    final l10n = L10n.of();
    return [
    FoodCategory(
        title: l10n.brainHealthyFoods,
      color: Colors.green,
      foods: [
          FoodItem(name: l10n.wholeGrains, image: 'wgrain.png', servings: '', routeKey: 'Whole Grains'),
        FoodItem(
              name: l10n.greenLeafyVegetables,
            image: 'greenveg.png',
              servings: '',
              routeKey: 'Green Leafy Vegetables'),
          FoodItem(name: l10n.otherVegetables, image: 'otherveg.png', servings: '', routeKey: 'Other Vegetables'),
        FoodItem(
              name: l10n.flavonoidRichFruits,
            image: 'flavonoid.png',
              servings: '',
              routeKey: 'Flavonoid-rich Fruits'),
        FoodItem(
              name: l10n.deepSeaFish, image: 'fish.png', servings: '', routeKey: 'Deep-sea Fish (not fried)'),
          FoodItem(name: l10n.legumesSoy, image: 'soy.png', servings: '', routeKey: 'Legumes & Soy'),
        FoodItem(
              name: l10n.poultry, image: 'poultry.png', servings: '', routeKey: 'Poultry (not fried)'),
      ],
    ),
    FoodCategory(
        title: l10n.limitForBrainHealth,
      color: Colors.orange,
      foods: [
        FoodItem(
              name: l10n.dessertsSweetened,
            image: 'dessert.png',
              servings: '',
              routeKey: 'Desserts & Sweetened Beverages'),
          FoodItem(name: l10n.butterMargarine, image: 'butter.png', servings: '', routeKey: 'Butter & Margarine'),
          FoodItem(name: l10n.redMeat, image: 'redmeat.png', servings: '', routeKey: 'Red Meat'),
          FoodItem(name: l10n.friedFastFoods, image: 'fried.png', servings: '', routeKey: 'Fried/Fast Foods'),
      ],
    ),
  ];
  }

  final Map<String, double> _foodScores = {}; // food name -> score (0, 0.5, 1)

  void _selectFoodScore(String foodName, double score) {
    setState(() {
      _foodScores[foodName] = score;
    });
  }

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);
    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);

    // Show instructions popup when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showInstructionsDialog();
    });
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _navigateToFoodPage(FoodItem food) async {
    // For Whole Grains, navigate to dedicated page
    if (food.routeKey == 'Whole Grains') {
      final result = await Navigator.pushNamed(context, '/whole_grains');
      if (result != null && result is double) {
        _selectFoodScore(food.name, result);
      }
      return;
    }

    String routeName;

    // Map food route keys to their respective route names
    switch (food.routeKey) {
      case 'Green Leafy Vegetables':
        routeName = '/green_leafy_vegetables';
        break;
      case 'Other Vegetables':
        routeName = '/other_vegetables';
        break;
      case 'Flavonoid-rich Fruits':
        routeName = '/flavonoid_fruits';
        break;
      case 'Deep-sea Fish (not fried)':
        routeName = '/deep_sea_fish';
        break;
      case 'Legumes & Soy':
        routeName = '/legumes_soy';
        break;
      case 'Poultry (not fried)':
        routeName = '/poultry';
        break;
      case 'Desserts & Sweetened Beverages':
        routeName = '/desserts';
        break;
      case 'Butter & Margarine':
        routeName = '/butter_margarine';
        break;
      case 'Red Meat':
        routeName = '/red_meat';
        break;
      case 'Fried/Fast Foods':
        routeName = '/fried_foods';
        break;
      default:
        return; // Unknown food item
    }

    final result = await Navigator.pushNamed(context, routeName);
    if (result != null && result is double) {
      _selectFoodScore(food.name, result);
    }
  }

  Future<void> _submitTest() async {
    if (_foodScores.length < _getTotalFoodCount()) {
      final double safeBottom = MediaQuery.of(context).viewPadding.bottom;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.black87),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  L10n.of().pleaseFillAllFoods,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                  softWrap: true,
                ),
              ),
            ],
          ),
          backgroundColor: Colors.amberAccent.shade100,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, 16 + safeBottom),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    // Calculate and save total MY-MINDD diet score
    final double totalScore =
        _foodScores.values.fold(0.0, (sum, score) => sum + score);
    CollectedData.myMindDietScore = totalScore;

    // Save to database (both local and Firebase)
    if (ProgressState.icNumber != null) {
      try {
        final ic = ProgressState.icNumber!;
        final assessmentId = '${ic}_mymindd_${DateTime.now().millisecondsSinceEpoch}';

        // Persist per-food scores so SMART Goal can recommend correctly
        final breakdown = <MyMinddBreakdownCompanion>[];
        var partIndex = 0;
        for (final category in _foodCategories) {
          for (final food in category.foods) {
            final score = _foodScores[food.name];
            if (score == null) continue;
            breakdown.add(
              MyMinddBreakdownCompanion.insert(
                id: '${assessmentId}_$partIndex',
                assessmentId: assessmentId,
                category: food.routeKey,
                score: score,
              ),
            );
            partIndex++;
          }
        }

        await DatabaseService.insertAssessmentWithBreakdown(
          assessment: AssessmentsCompanion.insert(
            id: assessmentId,
            userIc: ic,
            kind: 'MYMINDD',
            score: totalScore,
            maxScore: 11.0,
          ),
          breakdown: breakdown,
        );
      } catch (e) {
        print('Error saving MYMINDD assessment: $e');
      }
    }

    ProgressState.myMindDietDone = true;
    // No popup; simply return to previous screen
    Navigator.of(context).pop();
  }

  // Color mapping for per-food MY-MINDD scores
  Color _chipColorForScore(double? score) {
    if (score == null) return Colors.grey;
    if (score >= 1.0) return Colors.green;
    if (score >= 0.5)
      return Colors.orange.shade700; // Darker orange for better readability
    return Colors.red;
  }

  void _showInstructionsDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.info_outline, color: Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  L10n.of().instructions,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                  softWrap: true,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                L10n.of().instructionText1,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 17,
                      height: 1.5,
                    ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: 8),
              Text(
                L10n.of().instructionText2,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 17,
                      height: 1.5,
                    ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: Text(L10n.of().gotItLabel),
            ),
          ],
        ),
      ),
    );
  }

  int _getTotalFoodCount() {
    return _foodCategories.fold(
        0, (sum, category) => sum + category.foods.length);
  }

  // (helpers removed as result popup is disabled)

  @override
  Widget build(BuildContext context) {
    final int completed = _foodScores.length;
    final int total = _getTotalFoodCount();
    final double runningTotal =
        _foodScores.values.fold(0.0, (sum, score) => sum + score);

    return WillPopScope(
      onWillPop: () async {
        if (completed < total) {
          _showIncompleteWarning();
          return false; // Prevent navigation
        }
        return true; // Allow navigation
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(L10n.of().dietAssessment),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          actions: [
            Text(
              '$completed/$total',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Stack(
          children: [
            // Animated green wallpaper
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _bgAnim,
                builder: (context, _) {
                  final t = _bgAnim.value;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(const Color(0xFFE8F5E9),
                              const Color(0xFFDCEDC8), t)!,
                          Color.lerp(const Color(0xFFC8E6C9),
                              const Color(0xFFA5D6A7), t)!,
                          Color.lerp(const Color(0xFFA5D6A7),
                              const Color(0xFF81C784), t)!,
                        ],
                      ),
                    ),
                    child: Opacity(
                      opacity: 0.12 + 0.08 * t,
                      child: Transform.scale(
                        scale: 1.0 + 0.03 * t,
                        child: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              Colors.green.withOpacity(0.35),
                              BlendMode.overlay),
                          child: Image.asset(
                            'assets/picture/elderly_man_wallpaper.png',
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Content
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Progress header
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.25),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.12),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of().assessmentProgress,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              '$completed of $total',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: total == 0 ? 0 : completed / total,
                          backgroundColor: Colors.green.withOpacity(0.25),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.green.shade600),
                          minHeight: 6,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          L10n.of().dietAssessment,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // All food items in one card
                  _buildAllFoodItems(),
                  const SizedBox(height: 20),
                  // Live total MY-MINDD score summary (larger & clearer)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.green.withOpacity(0.25), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.green.withOpacity(0.35)),
                          ),
                          child: Icon(Icons.stacked_bar_chart,
                              color: Colors.green.shade700, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.of().totalDietScore,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                L10n.of().completedOf(completed, total),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w600,
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.green.withOpacity(0.35),
                                width: 2),
                          ),
                          child: Text(
                            '${runningTotal.toStringAsFixed(1)}/${total.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Colors.green.shade700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Submit button (modern, solid color, no gradient)
                  FilledButton.icon(
                    onPressed: _submitTest,
                    icon: const Icon(Icons.check_rounded, size: 24),
                    label: Text(
                      L10n.of().submitSaveScore,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          (completed == total) ? Colors.green : Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      elevation: 3,
                      shadowColor: Colors.black.withOpacity(0.15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                        side: BorderSide(
                          color: (completed == total)
                              ? Colors.greenAccent.withOpacity(0.35)
                              : Colors.white.withOpacity(0.15),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllFoodItems() {
    // Combine all foods from all categories
    List<FoodItemWithColor> allFoods = [];
    for (var category in _foodCategories) {
      for (var food in category.foods) {
        allFoods.add(FoodItemWithColor(food: food, color: category.color));
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: allFoods.asMap().entries.map((entry) {
          int index = entry.key;
          FoodItemWithColor foodWithColor = entry.value;
          bool isLast = index == allFoods.length - 1;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: _buildFoodItem(foodWithColor.food, foodWithColor.color),
              ),
              if (!isLast)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.grey.withOpacity(0.2),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFoodItem(FoodItem food, Color categoryColor) {
    final currentScore = _foodScores[food.name];
    final Color chipColor = _chipColorForScore(currentScore);
    final bool isDone = currentScore != null;
    // Chip is always stacked below for consistent layout

    return GestureDetector(
        onTap: () => _navigateToFoodPage(food),
        child: Container(
          decoration: BoxDecoration(
            color: isDone ? Colors.green.withOpacity(0.08) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDone
                  ? Colors.green.withOpacity(0.45)
                  : Colors.grey.withOpacity(0.15),
              width: isDone ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isDone
                    ? Colors.green.withOpacity(0.18)
                    : Colors.black.withOpacity(0.05)),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Food image
              ClipOval(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: isDone
                            ? Colors.green
                            : categoryColor.withOpacity(0.4)),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/picture/${food.image}',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.restaurant,
                          color: isDone ? Colors.green : categoryColor);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Food info (+ optional stacked chip)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.visible,
                      softWrap: true,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      food.servings,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ScoreChip(
                        currentScore: currentScore, chipColor: chipColor),
                  ],
                ),
              ),
              // Trailing done badge
              if (isDone)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green.withOpacity(0.45)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, size: 16, color: Colors.green),
                      const SizedBox(width: 6),
                      Text(
                        L10n.of().done,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ));
  }

  void _showIncompleteWarning() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.orange[700], size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                L10n.of().assessmentIncomplete,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[700],
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of().mustCompleteAll,
              style: const TextStyle(fontSize: 16),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      L10n.of().completeMore(_getTotalFoodCount() - _foodScores.length),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange[700],
                      ),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close dialog
              Navigator.of(context).pop(); // Leave page
            },
            child: Text(L10n.of().leave),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(L10n.of().continueAssessment),
          ),
        ],
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  final double? currentScore;
  final Color chipColor;

  const _ScoreChip({required this.currentScore, required this.chipColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color:
            (currentScore != null ? chipColor : Colors.grey).withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color:
              (currentScore != null ? chipColor : Colors.grey).withOpacity(0.5),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            currentScore != null ? Icons.grade : Icons.more_horiz,
            size: 16,
            color: currentScore != null ? chipColor : Colors.grey[600],
          ),
          const SizedBox(width: 6),
          Text(
            currentScore != null
                  ? '${L10n.of().myMinddScoreLabel} : ${currentScore!.toStringAsFixed(1)}'
                  : L10n.of().notScored,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: currentScore != null ? chipColor : Colors.grey[700],
              letterSpacing: 0.2,
            ),
              softWrap: true,
              overflow: TextOverflow.visible,
          ),
        ],
      ),
    );
  }
}

// Data classes for food items and categories
class FoodItem {
  final String name;
  final String image;
  final String servings;
  final String routeKey; // English key for routing

  const FoodItem({
    required this.name,
    required this.image,
    required this.servings,
    required this.routeKey,
  });
}

class FoodCategory {
  final String title;
  final Color color;
  final List<FoodItem> foods;

  const FoodCategory({
    required this.title,
    required this.color,
    required this.foods,
  });
}

class FoodItemWithColor {
  final FoodItem food;
  final Color color;

  const FoodItemWithColor({
    required this.food,
    required this.color,
  });
}
