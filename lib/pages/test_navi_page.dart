import 'package:flutter/material.dart';
import 'adl_test_page.dart';
import 'gds_test_page.dart';
import 'iadl_test_page.dart';
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';

class TestNaviPage extends StatefulWidget {
  static const String routeName = '/tests';

  const TestNaviPage({super.key});

  @override
  State<TestNaviPage> createState() => _TestNaviPageState();
}

class _TestNaviPageState extends State<TestNaviPage>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic));
    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  Future<void> _saveAssessmentToDatabase(String kind, double score, double maxScore) async {
    if (ProgressState.icNumber == null) return;
    
    try {
      final db = await AppDatabase.open();
      final ic = ProgressState.icNumber!;
      final assessmentId = '${ic}_${kind.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}';
      
      await db.insertAssessmentWithBreakdown(
        assessment: AssessmentsCompanion.insert(
          id: assessmentId,
          userIc: ic,
          kind: kind,
          score: score,
          maxScore: maxScore,
        ),
        breakdown: [],
      );
    } catch (e) {
      print('Error saving $kind assessment: $e');
    }
  }

  void _openAdl() async {
    if (TestState.adlScore != null) return;
    final int? score =
        await Navigator.pushNamed(context, AdlTestPage.routeName) as int?;
    if (score != null) {
      setState(() => TestState.adlScore = score);
      await _saveAssessmentToDatabase('ADL', score.toDouble(), 6.0);
    }
  }

  void _openGds() async {
    if (TestState.gdsScore != null) return;
    final int? score =
        await Navigator.pushNamed(context, GdsTestPage.routeName) as int?;
    if (score != null) {
      setState(() => TestState.gdsScore = score);
      await _saveAssessmentToDatabase('GDS', score.toDouble(), 15.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of().psychosocialFunctionalTests),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final isSmallDevice = screenWidth < 600;
              final contentMaxWidth = screenWidth > 800 ? 700.0 : screenWidth;
              
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallDevice ? 16.0 : 24.0,
                  vertical: 16.0,
                ),
                child: Center(
            child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: contentMaxWidth,
                    ),
              child: Column(
                children: [
                  // Progress header with animation
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  L10n.of().assessmentProgress,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                Text(
                                  '5 of 6',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: 5 / 6,
                              backgroundColor: Colors.grey.withOpacity(0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor),
                              minHeight: 6,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              L10n.of().psychosocialFunctionalTests,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Header text
                  Text(
                    L10n.of().completeAllThreeAssessments,
                    style: TextStyle(
                          fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                  // Test buttons in a column for better visibility
                  _ScoreButton(
                    title: L10n.of().gdsTitle,
                    subtitle: L10n.of().gdsSubtitle,
                    description: '',
                    color: const Color(0xFF4CAF50), // Green
                    icon: Icons.psychology,
                    score: TestState.gdsScore,
                    onTap: _openGds,
                  ),
                  const SizedBox(height: 20),
                  _ScoreButton(
                    title: L10n.of().iadlTitle,
                    subtitle: L10n.of().iadlSubtitle,
                    description: '',
                    color: const Color(0xFF2196F3), // Blue
                    icon: Icons.handyman,
                    score: TestState.iadlScore,
                    onTap: () async {
                      if (TestState.iadlScore != null) return;
                      final int? s = await Navigator.pushNamed(
                          context, IadlTestPage.routeName) as int?;
                      if (s != null) {
                        setState(() => TestState.iadlScore = s);
                            await _saveAssessmentToDatabase('IADL', s.toDouble(), 16.0);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  _ScoreButton(
                    title: L10n.of().adlTitle,
                    subtitle: L10n.of().adlSubtitle,
                    description: '',
                    color: const Color(0xFFFF9800), // Orange
                    icon: Icons.accessibility_new,
                    score: TestState.adlScore,
                    onTap: _openAdl,
                  ),
                  const SizedBox(height: 24),
                  // Submit button (enabled when all tests have scores) at bottom
                  FilledButton.icon(
                    onPressed: (TestState.adlScore != null &&
                            TestState.gdsScore != null &&
                            TestState.iadlScore != null)
                        ? () => Navigator.of(context).pop()
                        : null,
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(
                      L10n.of().submit,
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScoreButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final Color color;
  final IconData icon;
  final int? score;
  final VoidCallback onTap;

  const _ScoreButton({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.icon,
    required this.score,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (score != null) {
      return Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: color.withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Icon section
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(width: 16),
              // Text section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Score: $score',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Checkmark
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _InteractiveTestButton(
      title: title,
      subtitle: subtitle,
      description: description,
      color: color,
      icon: icon,
      onTap: onTap,
    );
  }
}

class _InteractiveTestButton extends StatefulWidget {
  final String title;
  final String subtitle;
  final String description;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _InteractiveTestButton({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_InteractiveTestButton> createState() => _InteractiveTestButtonState();
}

class _InteractiveTestButtonState extends State<_InteractiveTestButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(_isPressed ? 0.8 : 0.9),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(_isPressed ? 0.5 : 0.3),
                    blurRadius: _isPressed ? 25 : 18,
                    offset: Offset(0, _isPressed ? 15 : 10),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    // Icon section
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.icon,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Text section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.subtitle,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (widget.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.description,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white60,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Arrow icon
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
