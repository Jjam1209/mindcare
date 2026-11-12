import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/test_state.dart';
import '../data/local/db.dart';
import '../data/mymindd_food_groups.dart';
import '../widgets/food_group_icon.dart';
import '../widgets/goal_ui.dart';
import '../widgets/main_bottom_nav.dart';
import 'food_examples_page.dart';

class GoalSettingPage extends StatefulWidget {
  static const String routeName = '/goal-setting';

  const GoalSettingPage({super.key});

  @override
  State<GoalSettingPage> createState() => _GoalSettingPageState();
}

class _GoalSettingPageState extends State<GoalSettingPage> {
  int _step = 0;
  bool _forward = true;
  double _totalScore = 0;
  bool _loading = true;
  bool _hasBreakdown = false;

  /// Per food-group MY-MINDD item score (0 / 0.5 / 1)
  final Map<String, double> _groupScores = {};

  final Set<String> _selectedIds = {};
  String? _primaryId;
  ServingTier? _chosenRec;

  /// First interface: the user picks one intervention, not both.
  FoodGoalType? _focus;

  /// Third interface: one motivation, copied from the approved list.
  String? _motivation;

  @override
  void initState() {
    super.initState();
    _loadScores();
  }

  Future<void> _loadScores() async {
    for (final g in MyMinddFoodGroup.all) {
      _groupScores[g.id] = 0;
    }

    double total = CollectedData.myMindDietScore ?? 0;
    var hasBreakdown = false;
    try {
      final ic = ProgressState.icNumber;
      if (ic != null) {
        final db = await AppDatabase.open();
        final assessments = await db.listAssessments(ic);
        AssessmentWithBreakdown? latest;
        for (final a in assessments) {
          if (a.assessment.kind == 'MYMINDD') {
            latest = a;
            break;
          }
        }
        if (latest != null) {
          total = latest.assessment.score;
          for (final part in latest.breakdown) {
            final id = _mapCategoryToId(part.category);
            if (id != null) {
              _groupScores[id] = part.score;
              hasBreakdown = true;
            }
          }
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _totalScore = total;
      _hasBreakdown = hasBreakdown;
      _loading = false;
    });
  }

  String? _mapCategoryToId(String category) {
    // Prefer exact routeKey from MYMINDD test
    const exact = {
      'Whole Grains': 'wholegrain',
      'Green Leafy Vegetables': 'green_leafy',
      'Other Vegetables': 'other_veg',
      'Flavonoid-rich Fruits': 'fruits',
      'Deep-sea Fish (not fried)': 'fish',
      'Legumes & Soy': 'legumes',
      'Poultry (not fried)': 'poultry',
      'Desserts & Sweetened Beverages': 'desserts',
      'Butter & Margarine': 'butter',
      'Red Meat': 'red_meat',
      'Fried/Fast Foods': 'fried',
    };
    if (exact.containsKey(category)) return exact[category];

    final c = category.toLowerCase();
    if (c.contains('whole')) return 'wholegrain';
    if (c.contains('green') && c.contains('leaf')) return 'green_leafy';
    if (c.contains('other') && c.contains('veg')) return 'other_veg';
    if (c.contains('butter') || c.contains('margarine')) return 'butter';
    if (c.contains('flavonoid') || (c.contains('fruit') && !c.contains('fried'))) {
      return 'fruits';
    }
    if (c.contains('legume') || c.contains('soy')) return 'legumes';
    if (c.contains('fish') || c.contains('deep')) return 'fish';
    if (c.contains('poultry') || c.contains('chicken')) return 'poultry';
    if (c.contains('dessert') || c.contains('sweet') || c.contains('beverage') || c.contains('kuih')) {
      return 'desserts';
    }
    if (c.contains('red meat') || c.contains('redmeat')) return 'red_meat';
    if (c.contains('fried') || c.contains('fast')) return 'fried';
    return null;
  }

  MyMinddFoodGroup? get _primaryGroup =>
      _primaryId == null ? null : MyMinddFoodGroup.byId(_primaryId!);

  void _setFocus(FoodGoalType type) {
    setState(() {
      if (_focus == type) return;
      _focus = type;
      _selectedIds.removeWhere((id) {
        final group = MyMinddFoodGroup.byId(id);
        return group == null || group.goalType != type;
      });
      if (_primaryId != null && !_selectedIds.contains(_primaryId)) {
        _primaryId = _selectedIds.isEmpty ? null : _selectedIds.first;
        _chosenRec = null;
      }
    });
  }

  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_primaryId == id) {
          _primaryId = _selectedIds.isEmpty ? null : _selectedIds.first;
          _chosenRec = null;
        }
      } else if (_selectedIds.length < 2) {
        _selectedIds.add(id);
        _primaryId ??= id;
        _chosenRec = null;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please choose only 1 or 2 food groups.',
                style: TextStyle(fontSize: 17)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  void _goNext() {
    if (_step == 0 && _focus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose Eat More or Eat Less.',
              style: TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_step == 1 && _selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least 1 food group.',
              style: TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_step == 2 && _motivation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose one reason.',
              style: TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_step == 3 && _chosenRec == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose a recommended serving target.',
              style: TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_step < 4) {
      setState(() {
        _forward = true;
        _step++;
      });
      if (_step == 3) _scheduleIntakePopup();
    }
  }

  void _scheduleIntakePopup() {
    final groupId = _primaryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _step != 3 || _primaryId != groupId) return;
      _showIntakePopup();
    });
  }

  Future<void> _showIntakePopup() async {
    final group = _primaryGroup;
    if (group == null || !mounted) return;
    final scoreKnown = _hasBreakdown;
    final score = _groupScores[group.id] ?? 0;
    final effectiveScore = scoreKnown ? score : 0.0;
    final current = group.tierForScore(score);
    final recs = group.recommendationsFor(effectiveScore);
    final keepCurrent = scoreKnown && score >= 1.0;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            group.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF14384F),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Current intake',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  scoreKnown
                      ? '${current.servingLabel} (MY-MINDD score ${current.score})'
                      : 'Not recorded yet',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF14384F),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  keepCurrent
                      ? 'You are already at the best approved serving. You can keep it.'
                      : 'Recommended serving',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                if (recs.isEmpty)
                  const Text(
                    'No approved recommendation is available for this score.',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  )
                else
                  ...recs.map((tier) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF3085B0),
                            minimumSize: const Size.fromHeight(56),
                            alignment: Alignment.centerLeft,
                          ),
                          onPressed: () {
                            setState(() => _chosenRec = tier);
                            Navigator.of(ctx).pop();
                          },
                          child: Text(
                            '${tier.servingLabel} (MY-MINDD score ${tier.score})',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Close',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  void _goBack() {
    if (_step > 0) {
      setState(() {
        _forward = false;
        _step--;
      });
    }
  }

  Future<void> _saveGoal() async {
    final g = _primaryGroup;
    final rec = _chosenRec;
    if (g == null || rec == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please choose a recommended serving target.',
              style: TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final sentence = g.goalSentence(rec);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('smart_goal_text', sentence);
    await prefs.setString('smart_goal_group_id', g.id);
    await prefs.setStringList('smart_goal_foods', _selectedIds.toList());
    await prefs.setDouble('smart_goal_target_score', rec.score);
    if (_motivation != null) {
      await prefs.setString('smart_goal_motivation', _motivation!);
    }
    await prefs.setString(
      'smart_goal_saved_at',
      DateTime.now().toIso8601String(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Your SMART goal was saved. Well done!',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        backgroundColor: GoalUi.accent,
        behavior: SnackBarBehavior.floating,
      ),
    );
    setState(() {
      _forward = true;
      _step = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GoalUi.bg,
      appBar: AppBar(
        title: const Text(
          'SMART Goal',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 23,
            letterSpacing: -0.2,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading:
            ModalRoute.of(context)?.settings.arguments == true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFE8EEF2)),
        ),
      ),
      body: Column(
        children: [
          _StepHeader(step: _step),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ...previousChildren.map(
                      (c) => Positioned.fill(child: c),
                    ),
                    if (currentChild != null)
                      Positioned.fill(child: currentChild),
                  ],
                );
              },
              transitionBuilder: (child, animation) {
                return GoalUi.stepTransition(
                  animation: animation,
                  child: child,
                  forward: _forward,
                );
              },
              child: KeyedSubtree(
                key: ValueKey(_step),
                child: _buildStep(),
              ),
            ),
          ),
          AnimatedSlide(
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            offset: _step < 4 ? Offset.zero : const Offset(0, 1.2),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 280),
              opacity: _step < 4 ? 1 : 0,
              child: IgnorePointer(
                ignoring: _step >= 4,
                child: _BottomActions(
                  step: _step,
                  onBack: _goBack,
                  onNext: _step == 3 ? _saveGoal : _goNext,
                  nextLabel: _step == 0
                      ? 'Continue'
                      : _step == 3
                          ? 'Save Goal'
                          : 'Next',
                ),
              ),
            ),
          ),
          const MainBottomNav(currentIndex: 1),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return _StepAssessment(
          loading: _loading,
          totalScore: _totalScore,
          groupScores: _groupScores,
          hasBreakdown: _hasBreakdown,
          focus: _focus,
          onFocus: _setFocus,
        );
      case 1:
        return _StepSelect(
          groupScores: _groupScores,
          hasBreakdown: _hasBreakdown,
          selected: _selectedIds,
          focus: _focus ?? FoodGoalType.eatMore,
          onToggle: _toggleSelect,
        );
      case 2:
        return _StepMotivation(
          selected: _motivation,
          onSelect: (value) => setState(() => _motivation = value),
        );
      case 3:
        final g = _primaryGroup;
        if (g == null) {
          return const Center(child: Text('Please select a food group.'));
        }
        return _StepRecommendGoal(
          group: g,
          currentScore: _groupScores[g.id] ?? 0,
          scoreKnown: _hasBreakdown,
          chosen: _chosenRec,
          onChoose: (t) => setState(() => _chosenRec = t),
          otherIds: _selectedIds.where((id) => id != _primaryId).toList(),
          onReview: _showIntakePopup,
          onSwitchPrimary: (id) {
            setState(() {
              _primaryId = id;
              _chosenRec = null;
            });
            _scheduleIntakePopup();
          },
        );
      default:
        final g = _primaryGroup;
        final rec = _chosenRec;
        if (g == null || rec == null) {
          return const Center(child: Text('Goal not ready.'));
        }
        return _StepDone(
          group: g,
          chosen: rec,
          sentence: g.goalSentence(rec),
        );
    }
  }
}

class _StepHeader extends StatelessWidget {
  final int step;
  const _StepHeader({required this.step});

  @override
  Widget build(BuildContext context) {
    final labels = [
      'See What to Eat',
      'Choose Foods',
      'Your Reason',
      'Set SMART Goal',
      'Examples',
    ];
    final active = step.clamp(0, 4);

    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final seg = w / 5;
              return SizedBox(
                height: 42,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: seg / 2,
                      right: seg / 2,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: active / 4,
                          minHeight: 3,
                          backgroundColor: const Color(0xFFE8EEF2),
                          color: GoalUi.accent,
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        final isActive = i == active;
                        final done = i < active;
                        return Expanded(
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              width: isActive ? 42 : 34,
                              height: isActive ? 42 : 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done || isActive
                                    ? GoalUi.accent
                                    : Colors.white,
                                border: Border.all(
                                  color: done || isActive
                                      ? GoalUi.accent
                                      : const Color(0xFFD5DEE5),
                                  width: 2,
                                ),
                                boxShadow: isActive
                                    ? [
                                        BoxShadow(
                                          color: GoalUi.accent
                                              .withValues(alpha: 0.28),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: done
                                  ? const Icon(Icons.check_rounded,
                                      color: Colors.white, size: 20)
                                  : Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontSize: isActive ? 18 : 15,
                                        fontWeight: FontWeight.w800,
                                        color: isActive
                                            ? Colors.white
                                            : GoalUi.muted,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(5, (i) {
              final isActive = i == active;
              return Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    color: isActive ? GoalUi.brand : GoalUi.muted,
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _StepAssessment extends StatelessWidget {
  final bool loading;
  final double totalScore;
  final Map<String, double> groupScores;
  final bool hasBreakdown;
  final FoodGoalType? focus;
  final ValueChanged<FoodGoalType> onFocus;

  const _StepAssessment({
    required this.loading,
    required this.totalScore,
    required this.groupScores,
    required this.hasBreakdown,
    required this.focus,
    required this.onFocus,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  @override
  Widget build(BuildContext context) {
    final ratio = (totalScore / 11.0).clamp(0.0, 1.0);
    final low = totalScore < 7.7;
    final eatMore = MyMinddFoodGroup.all
        .where((g) => g.goalType == FoodGoalType.eatMore)
        .toList();
    final limit = MyMinddFoodGroup.all
        .where((g) => g.goalType == FoodGoalType.limit)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _brand.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '1. See What to Eat More / Less',
                style: TextStyle(
                  fontSize: 24,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 16),
              if (loading)
                const Center(child: CircularProgressIndicator(color: _brand))
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width < 360 ? 84 : 108,
                      height: MediaQuery.sizeOf(context).width < 360 ? 84 : 108,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: MediaQuery.sizeOf(context).width < 360
                                ? 84
                                : 108,
                            height: MediaQuery.sizeOf(context).width < 360
                                ? 84
                                : 108,
                            child: CircularProgressIndicator(
                              value: ratio,
                              strokeWidth: 12,
                              backgroundColor: const Color(0xFFE6EEF2),
                              color: low ? Colors.orange.shade700 : _accent,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${totalScore.toStringAsFixed(totalScore % 1 == 0 ? 0 : 1)}/11',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: low ? Colors.orange.shade800 : _accent,
                                ),
                              ),
                              const Text(
                                'MY-MINDD',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: _ink,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        low
                            ? 'Your score is lower than recommended. Let’s improve it together!'
                            : 'Good progress! Keep strengthening your habits.',
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                  ],
                ),
              if (!hasBreakdown) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F8FA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Complete or re-save the MY-MINDD food test to unlock each food score. You can still set a goal now.',
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Choose one focus for this goal.',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap Eat more or Eat less. Then look through every food in that group.',
          style: TextStyle(
            fontSize: 17,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 12),
        _ScoreListCard(
          title: 'Food to eat more',
          titleColor: _accent,
          groups: eatMore,
          scores: groupScores,
          hasBreakdown: hasBreakdown,
          up: true,
          selected: focus == FoodGoalType.eatMore,
          onTap: () => onFocus(FoodGoalType.eatMore),
        ),
        const SizedBox(height: 12),
        _ScoreListCard(
          title: 'Food to eat less',
          titleColor: Colors.red.shade700,
          groups: limit,
          scores: groupScores,
          hasBreakdown: hasBreakdown,
          up: false,
          selected: focus == FoodGoalType.limit,
          onTap: () => onFocus(FoodGoalType.limit),
        ),
      ],
    );
  }
}

class _ScoreListCard extends StatelessWidget {
  final String title;
  final Color titleColor;
  final List<MyMinddFoodGroup> groups;
  final Map<String, double> scores;
  final bool hasBreakdown;
  final bool up;
  final bool selected;
  final VoidCallback onTap;

  const _ScoreListCard({
    required this.title,
    required this.titleColor,
    required this.groups,
    required this.scores,
    required this.hasBreakdown,
    required this.up,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? titleColor.withValues(alpha: 0.08) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? titleColor : titleColor.withValues(alpha: 0.2),
          width: selected ? 2.4 : 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: titleColor,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            up ? 'Eat a little more of these foods.' : 'Eat a little less of these foods.',
            style: const TextStyle(
              fontSize: 17,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: Color(0xFF14384F),
            ),
          ),
          const SizedBox(height: 12),
          ...groups.map((g) {
            final score = scores[g.id] ?? 0;
            final tier = g.tierForScore(score);
            final statusColor =
                hasBreakdown ? tier.color : const Color(0xFF5A6F7C);
            final period = g.period == FoodPeriod.daily ? 'Every day' : 'Every week';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFC),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FoodGroupIcon(group: g, size: 56),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.name,
                          style: const TextStyle(
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF14384F),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          period,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF5A6F7C),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasBreakdown
                              ? 'Current: ${tier.servingLabel}'
                              : 'Not recorded yet',
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    up
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: titleColor,
                    size: 28,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
        ),
      ),
    );
  }
}

class _StepSelect extends StatelessWidget {
  final Map<String, double> groupScores;
  final bool hasBreakdown;
  final Set<String> selected;
  final FoodGoalType focus;
  final ValueChanged<String> onToggle;

  const _StepSelect({
    required this.groupScores,
    required this.hasBreakdown,
    required this.selected,
    required this.focus,
    required this.onToggle,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _brand.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '2. Choose 1–2 Food Groups',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                focus == FoodGoalType.eatMore
                    ? 'Choose 1 or 2 foods to eat more. One or two changes at a time is enough.'
                    : 'Choose 1 or 2 foods to eat less. One or two changes at a time is enough.',
                style: TextStyle(
                  fontSize: 17,
                  height: 1.35,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${selected.length}/2 selected',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _accent,
                ),
              ),
              const SizedBox(height: 12),
              ...MyMinddFoodGroup.all.where((g) => g.goalType == focus).map((g) {
                final score = groupScores[g.id] ?? 0;
                final tier = g.tierForScore(score);
                final on = selected.contains(g.id);
                final color = g.goalType == FoodGoalType.eatMore
                    ? _accent
                    : Colors.red.shade700;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: on
                        ? color.withValues(alpha: 0.1)
                        : const Color(0xFFF7FAFC),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => onToggle(g.id),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: on ? color : Colors.grey.shade300,
                            width: on ? 2.2 : 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            FoodGroupIcon(group: g, size: 48),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    g.name,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    hasBreakdown
                                        ? '${g.period == FoodPeriod.daily ? 'Daily' : 'Weekly'} · Current ${tier.servingLabel}'
                                        : '${g.period == FoodPeriod.daily ? 'Daily' : 'Weekly'} · Not recorded yet',
                                    style: TextStyle(
                                      fontSize: 17,
                                      height: 1.3,
                                      fontWeight: FontWeight.w700,
                                      color: hasBreakdown
                                          ? tier.color
                                          : Colors.blueGrey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              on
                                  ? Icons.check_box_rounded
                                  : Icons.check_box_outline_blank_rounded,
                              color: on ? color : Colors.grey.shade500,
                              size: 30,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepMotivation extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;

  const _StepMotivation({
    required this.selected,
    required this.onSelect,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  static const List<String> options = [
    'I want to live with dignity and independence.',
    'I want to protect my memory for my family.',
    'I want to stay sharp and make my own decisions.',
    'I want to keep doing the activities I enjoy.',
    'I want to stay healthy and enjoy more meaningful time with my loved ones.',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      children: [
        const Text(
          '3. Your reason',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose one reason. This stays with your goal.',
          style: TextStyle(
            fontSize: 17,
            height: 1.35,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 14),
        ...options.map((text) {
          final on = selected == text;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: on ? _accent.withValues(alpha: 0.1) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: () => onSelect(text),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: on ? _accent : const Color(0xFFD5DEE5),
                      width: on ? 2.4 : 1.2,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        on
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: on ? _accent : _brand,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StepRecommendGoal extends StatelessWidget {
  final MyMinddFoodGroup group;
  final double currentScore;
  final bool scoreKnown;
  final ServingTier? chosen;
  final ValueChanged<ServingTier> onChoose;
  final List<String> otherIds;
  final ValueChanged<String> onSwitchPrimary;
  final VoidCallback onReview;

  const _StepRecommendGoal({
    required this.group,
    required this.currentScore,
    required this.scoreKnown,
    required this.chosen,
    required this.onChoose,
    required this.otherIds,
    required this.onSwitchPrimary,
    required this.onReview,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _ink = Color(0xFF14384F);

  @override
  Widget build(BuildContext context) {
    final effectiveScore = scoreKnown ? currentScore : 0.0;
    final current = group.tierForScore(currentScore);
    final recs = group.recommendationsFor(effectiveScore);
    final actionWord =
        group.goalType == FoodGoalType.limit ? 'reduce to' : 'increase to';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _brand.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '4. Set your goal',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.info_outline_rounded, size: 22),
                label: const Text(
                  'Current intake and recommended serving',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                group.shortDescription,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (otherIds.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Setting goal for:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(group.name),
                      selected: true,
                      selectedColor: _brand,
                      labelStyle: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      onSelected: (_) {},
                    ),
                    ...otherIds.map((id) {
                      final g = MyMinddFoodGroup.byId(id)!;
                      return ChoiceChip(
                        label: Text(g.name),
                        selected: false,
                        labelStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        onSelected: (_) => onSwitchPrimary(id),
                      );
                    }),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scoreKnown
                      ? const Color(0xFFFFF8F0)
                      : const Color(0xFFF3F8FB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: (scoreKnown ? current.color : _brand)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current intake',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      scoreKnown
                          ? '${current.servingLabel}  (Score ${current.score})'
                          : 'Not recorded yet — recommendations start from Score 0',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: scoreKnown ? current.color : _brand,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                scoreKnown && currentScore >= 1.0
                    ? 'You are already at the healthy target. You can keep this goal.'
                    : 'Recommendation — please $actionWord:',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              ...recs.map((t) {
                final on = chosen?.score == t.score &&
                    chosen?.servingLabel == t.servingLabel;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: on
                        ? t.color.withValues(alpha: 0.12)
                        : const Color(0xFFF4FBF6),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => onChoose(t),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: on ? t.color : Colors.grey.shade300,
                            width: on ? 2.4 : 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              on
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: t.color,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${t.servingLabel}  (Score ${t.score})',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: t.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (chosen != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _brand.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _brand.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your goal statement',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _brand,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        group.goalSentence(chosen!),
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                          color: _ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StepDone extends StatelessWidget {
  final MyMinddFoodGroup group;
  final ServingTier chosen;
  final String sentence;

  const _StepDone({
    required this.group,
    required this.chosen,
    required this.sentence,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: _brand.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flag_rounded, color: _accent, size: 40),
              ),
              const SizedBox(height: 14),
              const Text(
                'Goal saved!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                sentence,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Target: ${chosen.servingLabel} (Score ${chosen.score})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: chosen.color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _BigNavCard(
          stepNo: '1',
          title: 'Review food examples',
          subtitle: group.goalType == FoodGoalType.limit
              ? 'Examples and serving sizes for ${group.name}'
              : 'Examples for ${group.name}, then the serving guide, then recipes',
          icon: Icons.grid_view_rounded,
          onTap: () {
            Navigator.pushNamed(
              context,
              FoodExamplesPage.routeName,
              arguments: group.id,
            );
          },
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              final canReturn =
                  ModalRoute.of(context)?.settings.arguments == true;
              if (canReturn && Navigator.canPop(context)) {
                Navigator.pop(context);
                return;
              }
              Navigator.pushReplacementNamed(context, '/home');
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(58),
              side: const BorderSide(color: _brand, width: 2),
              foregroundColor: _brand,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}

class _BigNavCard extends StatelessWidget {
  final String stepNo;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _BigNavCard({
    required this.stepNo,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);
  static const Color _ink = Color(0xFF14384F);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _accent.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _accent,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  stepNo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: _brand, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final int step;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String nextLabel;

  const _BottomActions({
    required this.step,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
  });

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (step > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: onBack,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  side: const BorderSide(color: _brand, width: 2),
                  foregroundColor: _brand,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          if (step > 0) const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(58),
                backgroundColor: step == 3 ? _accent : _brand,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                nextLabel,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
