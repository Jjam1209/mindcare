import 'package:flutter/material.dart';
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/database_service.dart';
import 'demographic_page.dart';
import 'lifestyle_page.dart';
import 'history_page.dart';
import 'antropometri_page.dart';
import 'test_navi_page.dart';
import 'mymind_test_page.dart';
import 'prediction_page.dart';
import 'home_page.dart';
import 'landing_page.dart';

class HomeMenuPage extends StatefulWidget {
  static const String routeName = '/home_menu';

  const HomeMenuPage({super.key});

  @override
  State<HomeMenuPage> createState() => _HomeMenuPageState();
}

class _HomeMenuPageState extends State<HomeMenuPage> {
  Offset _floatingButtonPosition = const Offset(0, 0);
  bool _isDragging = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    // Reset all progress when entering home menu
    ProgressState.demographicDone = false;
    ProgressState.lifestyleDone = false;
    ProgressState.historyDone = false;
    ProgressState.antropometriDone = false;
    ProgressState.myMindDietDone = false;
    TestState.adlScore = null;
    TestState.gdsScore = null;
    TestState.iadlScore = null;
  }

  // Save all user data to database when all sections are completed
  Future<void> _saveAllDataToDatabase() async {
    if (ProgressState.icNumber == null) return;

    try {
      final ic = ProgressState.icNumber!;

      // Update or create user with all collected data (saves to both local and Firebase)
      await DatabaseService.upsertUser(
        ic: ic,
        age: ProgressState.calculatedAge,
        gender: CollectedData.gender,
      );

      // Save assessments if they exist (saves to both local and Firebase)
      if (TestState.gdsScore != null) {
        final assessmentId =
            '${ic}_gds_${DateTime.now().millisecondsSinceEpoch}';
        await DatabaseService.insertAssessmentWithBreakdown(
          assessment: AssessmentsCompanion.insert(
            id: assessmentId,
            userIc: ic,
            kind: 'GDS',
            score: TestState.gdsScore!.toDouble(),
            maxScore: 15.0,
          ),
          breakdown: [],
        );
      }

      if (TestState.iadlScore != null) {
        final assessmentId =
            '${ic}_iadl_${DateTime.now().millisecondsSinceEpoch}';
        await DatabaseService.insertAssessmentWithBreakdown(
          assessment: AssessmentsCompanion.insert(
            id: assessmentId,
            userIc: ic,
            kind: 'IADL',
            score: TestState.iadlScore!.toDouble(),
            maxScore: 16.0,
          ),
          breakdown: [],
        );
      }

      if (TestState.adlScore != null) {
        final assessmentId =
            '${ic}_adl_${DateTime.now().millisecondsSinceEpoch}';
        await DatabaseService.insertAssessmentWithBreakdown(
          assessment: AssessmentsCompanion.insert(
            id: assessmentId,
            userIc: ic,
            kind: 'ADL',
            score: TestState.adlScore!.toDouble(),
            maxScore: 6.0,
          ),
          breakdown: [],
        );
      }

      if (CollectedData.myMindDietScore != null) {
        final assessmentId =
            '${ic}_mymindd_${DateTime.now().millisecondsSinceEpoch}';
        await DatabaseService.insertAssessmentWithBreakdown(
          assessment: AssessmentsCompanion.insert(
            id: assessmentId,
            userIc: ic,
            kind: 'MYMINDD',
            score: CollectedData.myMindDietScore!,
            maxScore: 11.0,
          ),
          breakdown: [],
        );
      }
    } catch (e) {
      print('Error saving data to database: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Initialize floating button position (top right) after first build
    if (_floatingButtonPosition == Offset.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final size = MediaQuery.of(context).size;
        final safeArea = MediaQuery.of(context).padding;
        if (mounted) {
          setState(() {
            _floatingButtonPosition = Offset(
              size.width - 80,
              safeArea.top + 20,
            );
          });
        }
      });
    }
  }

  int _getCompletedCount() {
    int count = 0;
    if (ProgressState.demographicDone) count++;
    if (ProgressState.lifestyleDone) count++;
    if (ProgressState.historyDone) count++;
    if (ProgressState.antropometriDone) count++;
    if (ProgressState.testsDone) count++;
    if (ProgressState.myMindDietDone) count++;
    return count;
  }

  String _getProgressText() {
    final int completed = _getCompletedCount();
    if (completed == 0) {
      return L10n.of().startYourAssessmentJourney;
    } else if (completed < 3) {
      return L10n.of().greatStartKeepGoing;
    } else if (completed < 6) {
      return L10n.of().almostThereDoingGreat;
    } else {
      return L10n.of().assessmentCompleteReady;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canPredict = ProgressState.canPredict;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of().assessmentMenu),
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () async {
            // Check if user has completed all assessments
            if (ProgressState.icNumber != null) {
              try {
                final db = await AppDatabase.open();
                final hasCompleted = await db
                    .hasCompletedAllAssessments(ProgressState.icNumber!);
                if (hasCompleted && mounted) {
                  Navigator.pushReplacementNamed(context, HomePage.routeName);
                } else if (mounted) {
                  Navigator.pushReplacementNamed(
                      context, LandingPage.routeName);
                }
              } catch (e) {
                // On error, go to landing page
                if (mounted) {
                  Navigator.pushReplacementNamed(
                      context, LandingPage.routeName);
                }
              }
            } else {
              // No IC number, go to landing page
              if (mounted) {
                Navigator.pushReplacementNamed(context, LandingPage.routeName);
              }
            }
          },
        ),
      ),
      body: Stack(
        children: [
          // Floral wallpaper (with gradient overlay for readability)
          Positioned.fill(
            child: Stack(
              children: [
                // Floral background image
                Positioned.fill(
                  child: Image.asset(
                    'assets/picture/floral.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFFE8F5E9),
                            const Color(0xFFC8E6C9),
                            const Color(0xFFA5D6A7),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Overlay to ensure content readability
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.20),
                          Colors.black.withOpacity(0.30),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: scheme.outline.withOpacity(0.2),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: scheme.primary.withOpacity(0.1),
                          child: Icon(
                            Icons.psychology_rounded,
                            size: 40,
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          L10n.of().mindcareAssessment,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                                letterSpacing: 0.5,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          L10n.of().completeEachSection,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        // Progress Indicator
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: scheme.outline.withOpacity(0.15)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    L10n.of().assessmentProgress,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: scheme.primary,
                                          fontSize: 20,
                                          letterSpacing: 0.3,
                                        ),
                                  ),
                                  Text(
                                    '${_getCompletedCount()}/6',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: scheme.primary,
                                          fontSize: 20,
                                          letterSpacing: 0.3,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: _getCompletedCount() / 6,
                                  backgroundColor:
                                      scheme.outline.withOpacity(0.15),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    _getCompletedCount() == 6
                                        ? Colors.green
                                        : scheme.primary,
                                  ),
                                  minHeight: 8,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getProgressText(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black87,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                      height: 1.4,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Menu Buttons Section
                  _MenuButton(
                    label: L10n.of().personalInformation,
                    subtitle: L10n.of().demographicBasicInfo,
                    done: ProgressState.demographicDone,
                    icon: Icons.person_rounded,
                    color: const Color(0xFF4CAF50),
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, DemographicPage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: L10n.of().lifestyleInformation,
                    subtitle: L10n.of().dailyHabitsActivities,
                    done: ProgressState.lifestyleDone,
                    icon: Icons.favorite_rounded,
                    color: const Color(0xFF2196F3),
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, LifestylePage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: L10n.of().healthHistory,
                    subtitle: L10n.of().medicalRecordsConditions,
                    done: ProgressState.historyDone,
                    icon: Icons.local_hospital_rounded,
                    color: const Color(0xFFFF9800),
                    onTap: () async {
                      await Navigator.pushNamed(context, HistoryPage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: L10n.of().basicMeasurements,
                    subtitle: L10n.of().heightWeightBodyMetrics,
                    done: ProgressState.antropometriDone,
                    icon: Icons.straighten_rounded,
                    color: const Color(0xFF9C27B0),
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, AntropometriPage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: L10n.of().psychosocialFunctionalTests,
                    subtitle: L10n.of().adlIadlGdsAssessments,
                    done: ProgressState.testsDone,
                    icon: Icons.psychology_alt_rounded,
                    color: const Color(0xFFE91E63),
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, TestNaviPage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 20),
                  _MenuButton(
                    label: L10n.of().myMinddDietScore,
                    subtitle: L10n.of().nutritionalAssessment,
                    done: ProgressState.myMindDietDone,
                    icon: Icons.restaurant_menu_rounded,
                    color: const Color(0xFF00BCD4),
                    onTap: () async {
                      await Navigator.pushNamed(
                          context, MyMindTestPage.routeName);
                      setState(() {}); // Refresh to show updated progress
                    },
                  ),
                  const SizedBox(height: 30),

                  // Prediction Button Section (simplified)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: canPredict
                            ? scheme.primary.withOpacity(0.18)
                            : Colors.grey.withOpacity(0.28),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.analytics_rounded,
                          size: 28,
                          color: canPredict ? scheme.primary : Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: canPredict
                              ? () async {
                                  // Save all data to database when prediction is ready
                                  await _saveAllDataToDatabase();
                                  if (mounted) {
                                    // Navigate to prediction page
                                    // WillPopScope in prediction page will redirect to home after viewing
                                    Navigator.pushNamed(
                                        context, PredictionPage.routeName);
                                  }
                                }
                              : null,
                          icon: Icon(
                            Icons.calculate_rounded,
                            size: 20,
                          ),
                          label: Text(
                            L10n.of().generateMciPrediction,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: canPredict ? 4 : 0,
                          ),
                        ),
                        if (!canPredict) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: Colors.red.shade600,
                                  size: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    L10n.of().pleaseCompleteAllSections,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Colors.red.shade700,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                          letterSpacing: 0.2,
                                        ),
                                    textAlign: TextAlign.left,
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
              ),
            ),
          ),
          // Floating Instruction Button - appears in front of everything
          _DraggableFloatingButton(
            position: _floatingButtonPosition,
            isDragging: _isDragging,
            isHovered: _isHovered,
            onPositionChanged: (newPosition) {
              setState(() {
                _floatingButtonPosition = newPosition;
              });
            },
            onDragStart: () {
              setState(() {
                _isDragging = true;
              });
            },
            onDragEnd: () {
              setState(() {
                _isDragging = false;
              });
            },
            onHover: (hovered) {
              setState(() {
                _isHovered = hovered;
              });
            },
            onTap: () {
              _showInstructionsDialog(context, scheme);
            },
          ),
        ],
      ),
    );
  }

  void _showInstructionsDialog(BuildContext context, ColorScheme scheme) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      scheme.primary.withOpacity(0.1),
                      scheme.primary.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.help_outline_rounded,
                        color: scheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        L10n.of().assessmentInstructions,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade900,
                          letterSpacing: 0.3,
                        ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InstructionItem(
                        icon: Icons.psychology_rounded,
                        title: L10n.of().mindcareAssessment,
                        description: L10n.of().instructionMindcare,
                        color: scheme.primary,
                      ),
                      const SizedBox(height: 24),
                      _InstructionItem(
                        icon: Icons.check_circle_outline_rounded,
                        title: L10n.of().completeAllSections,
                        description: L10n.of().instructionCompleteAll,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 24),
                      _InstructionItem(
                        icon: Icons.track_changes_rounded,
                        title: L10n.of().trackYourProgress,
                        description: L10n.of().instructionProgress,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 24),
                      _InstructionItem(
                        icon: Icons.analytics_rounded,
                        title: L10n.of().generatePrediction,
                        description: L10n.of().instructionPrediction,
                        color: Colors.purple,
                      ),
                    ],
                  ),
                ),
              ),
              // Footer Button
              Padding(
                padding: const EdgeInsets.all(24),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    L10n.of().gotIt,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _InstructionItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade900,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuButton extends StatefulWidget {
  final String label;
  final String subtitle;
  final bool done;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.subtitle,
    required this.done,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.done ? null : widget.onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: widget.color.withOpacity(0.1),
        highlightColor: widget.color.withOpacity(0.05),
        onTapDown: (_) {
          setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          setState(() => _isPressed = false);
        },
        onTapCancel: () {
          setState(() => _isPressed = false);
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 120),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.done
                  ? Colors.green.withOpacity(0.25)
                  : Colors.black.withOpacity(0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isPressed ? 0.12 : 0.06),
                blurRadius: _isPressed ? 16 : 12,
                offset: Offset(0, _isPressed ? 10 : 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon Container
                CircleAvatar(
                  radius: 32,
                  backgroundColor: widget.color.withOpacity(0.12),
                  child: Icon(widget.icon, color: widget.color, size: 28),
                ),
                const SizedBox(width: 20),
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: widget.done
                              ? Colors.green.shade800
                              : Colors.black87,
                          letterSpacing: 0.3,
                          height: 1.2,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.visible,
                      ),
                      if (widget.subtitle.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 18,
                            color: widget.done
                                ? Colors.green.shade600
                                : Colors.black87,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.visible,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Status Indicator
                CircleAvatar(
                  radius: 22,
                  backgroundColor:
                      widget.done ? Colors.green : Colors.grey.shade300,
                  child: Icon(
                    widget.done
                        ? Icons.check_rounded
                        : Icons.arrow_forward_ios_rounded,
                    color: widget.done ? Colors.white : Colors.grey.shade700,
                    size: 20,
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

class _DraggableFloatingButton extends StatefulWidget {
  final Offset position;
  final bool isDragging;
  final bool isHovered;
  final ValueChanged<Offset> onPositionChanged;
  final VoidCallback onDragStart;
  final VoidCallback onDragEnd;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _DraggableFloatingButton({
    required this.position,
    required this.isDragging,
    required this.isHovered,
    required this.onPositionChanged,
    required this.onDragStart,
    required this.onDragEnd,
    required this.onHover,
    required this.onTap,
  });

  @override
  State<_DraggableFloatingButton> createState() =>
      _DraggableFloatingButtonState();
}

class _DraggableFloatingButtonState extends State<_DraggableFloatingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  Offset _dragOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _hoverController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void didUpdateWidget(_DraggableFloatingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHovered && !oldWidget.isHovered) {
      _hoverController.forward();
    } else if (!widget.isHovered && oldWidget.isHovered) {
      _hoverController.reverse();
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
    });
    widget.onPositionChanged(
      Offset(
        (widget.position.dx + _dragOffset.dx)
            .clamp(0.0, MediaQuery.of(context).size.width - 60),
        (widget.position.dy + _dragOffset.dy)
            .clamp(0.0, MediaQuery.of(context).size.height - 60),
      ),
    );
  }

  void _handleDragEnd(DragEndDetails details) {
    setState(() {
      _dragOffset = Offset.zero;
    });
    widget.onDragEnd();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final safeArea = MediaQuery.of(context).padding;

    // Ensure button stays within bounds
    final clampedPosition = Offset(
      widget.position.dx.clamp(0.0, size.width - 60),
      widget.position.dy
          .clamp(safeArea.top, size.height - safeArea.bottom - 60),
    );

    return Positioned(
      left: clampedPosition.dx,
      top: clampedPosition.dy,
      child: IgnorePointer(
        ignoring: false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (_) {
            widget.onDragStart();
          },
          onPanUpdate: _handleDragUpdate,
          onPanEnd: _handleDragEnd,
          child: MouseRegion(
            onEnter: (_) => widget.onHover(true),
            onExit: (_) => widget.onHover(false),
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: widget.isHovered ? _scaleAnimation.value : 1.0,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.green.shade400,
                          Colors.teal.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(
                            widget.isHovered ? 0.5 : 0.3,
                          ),
                          blurRadius: widget.isHovered ? 20 : 12,
                          offset: Offset(0, widget.isHovered ? 8 : 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      elevation: 8,
                      child: InkWell(
                        onTap: widget.onTap,
                        borderRadius: BorderRadius.circular(28),
                        child: Center(
                          child: Icon(
                            Icons.help_outline_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
