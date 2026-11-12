import 'package:flutter/material.dart';
import '../utils/l10n.dart';

class GdsTestPage extends StatefulWidget {
  static const String routeName = '/gds';

  const GdsTestPage({super.key});

  @override
  State<GdsTestPage> createState() => _GdsTestPageState();
}

class _GdsTestPageState extends State<GdsTestPage>
    with TickerProviderStateMixin {
  List<String> get _questions {
    final l10n = L10n.of();
    return [
      l10n.gdsQ1,
      l10n.gdsQ2,
      l10n.gdsQ3,
      l10n.gdsQ4,
      l10n.gdsQ5,
      l10n.gdsQ6,
      l10n.gdsQ7,
      l10n.gdsQ8,
      l10n.gdsQ9,
      l10n.gdsQ10,
      l10n.gdsQ11,
      l10n.gdsQ12,
      l10n.gdsQ13,
      l10n.gdsQ14,
      l10n.gdsQ15,
  ];
  }

  // Scoring: classic GDS-15 (Yes=1 for some, No=1 for others). For simplicity
  // we score Yes=1 for negative questions and Yes=0 for positive questions; No is the inverse.
  // Indexes where "Yes" = 1 (depressive answer). Others are reverse-scored (No = 1)
  final Set<int> _negativeIndexes = {
    1, // dropped activities
    2, // life empty
    3, // bored
    5, // afraid something bad
    7, // helpless
    8, // prefer stay home
    9, // memory problems
    11, // worthless
    13, // hopeless
    14, // others better off
  };

  final Map<int, int> _answers = {}; // 1 or 0
  int _index = 0;
  bool _isMovingForward = true; // Track direction for transition

  late AnimationController _iconController;
  late Animation<double> _iconScaleAnimation;
  late Animation<double> _iconRotationAnimation;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _iconScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeInOut,
    ));

    _iconRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeInOut,
    ));

    // Start icon animation only, no slide/fade
    _iconController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  void _answer(bool yes) {
    final bool isNeg = _negativeIndexes.contains(_index);
    // If negative question: Yes=1, No=0. Else: Yes=0, No=1
    final int score = isNeg ? (yes ? 1 : 0) : (yes ? 0 : 1);
    _answers[_index] = score;

    if (_index < _questions.length - 1) {
      setState(() {
        _isMovingForward = true;
        _index++;
      });
    } else {
      final int total = _answers.values.fold(0, (p, c) => p + c);
      _showResultDialog(total);
    }
  }

  void _goBack() {
    if (_index > 0) {
      setState(() {
        _isMovingForward = false;
        _index--;
        _answers.remove(_index); // Remove answer when going back
      });
    }
  }

  void _showResultDialog(int total) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.psychology, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                L10n.of().gdsTestComplete,
                softWrap: true,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    L10n.of().yourScore,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$total / 15',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _getScoreInterpretation(total),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(total);
            },
            child: Text(L10n.of().continueLabel),
          ),
        ],
      ),
    );
  }

  String _getScoreInterpretation(int score) {
    final l10n = L10n.of();
    if (score <= 4) {
      return l10n.gdsNormal;
    } else if (score <= 9) {
      return l10n.gdsMild;
    } else {
      return l10n.gdsSevere;
    }
  }

  IconData _iconForQuestion(int index) {
    switch (index) {
      case 0:
        return Icons.sentiment_satisfied_alt;
      case 1:
        return Icons.remove_circle_outline; // dropped activities/interests
      case 2:
        return Icons.sentiment_dissatisfied; // life feels empty
      case 3:
        return Icons.hourglass_empty; // bored
      case 4:
        return Icons.lightbulb; // hopeful
      case 5:
        return Icons.psychology_alt; // intrusive thoughts
      case 6:
        return Icons.mood; // good spirits
      case 7:
        return Icons.warning_amber_outlined; // fear something bad
      case 8:
        return Icons.emoji_emotions; // happy most of the time
      case 9:
        return Icons.help_outline; // helpless
      case 10:
        return Icons.directions_run; // restless/fidgety
      case 11:
        return Icons.home_outlined; // prefer to stay home
      case 12:
        return Icons.schedule; // worry about future
      case 13:
        return Icons.memory; // memory problems
      case 14:
        return Icons.celebration; // wonderful to be alive
      case 15:
        return Icons.sentiment_dissatisfied; // downhearted/blue
      case 16:
        return Icons.remove_circle; // worthless
      case 17:
        return Icons.history; // worry about past
      case 18:
        return Icons.bolt; // life exciting
      case 19:
        return Icons.play_disabled; // hard to start
      case 20:
        return Icons.energy_savings_leaf; // full of energy
      case 21:
        return Icons.highlight_off; // hopeless
      case 22:
        return Icons.trending_down; // others better off
      default:
        return Icons.psychology;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String q = _questions[_index];
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color surfaceColor = scheme.surface;
    final Color surfaceVariant = scheme.surfaceVariant;
    final Color onSurface = scheme.onSurface;
    final Color primaryTone = scheme.primary;
    final Color secondaryTone = scheme.secondary;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: surfaceVariant.withOpacity(0.6),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.psychology,
                            color: scheme.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              L10n.of().gdsDepressionScale,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: scheme.primary,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: (_index + 1) / _questions.length,
                        backgroundColor: surfaceVariant.withOpacity(0.5),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(scheme.primary),
                        minHeight: 8,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        L10n.of().questionOf(_index + 1, _questions.length),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: onSurface.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Question Section
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      final offsetAnimation = Tween<Offset>(
                        begin: Offset(_isMovingForward ? 1.0 : -1.0, 0.0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ));
                      final scaleAnimation = Tween<double>(
                        begin: 0.85,
                        end: 1.0,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ));
                      return SlideTransition(
                        position: offsetAnimation,
                        child: ScaleTransition(
                          scale: scaleAnimation,
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      key: ValueKey<int>(_index),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: surfaceVariant.withOpacity(0.6),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                          // Context icon per question with animation
                          Center(
                            child: AnimatedBuilder(
                              animation: _iconController,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _iconScaleAnimation.value,
                                  child: Transform.rotate(
                                    angle: _iconRotationAnimation.value,
                                    child: Container(
                                      width: 100,
                                      height: 100,
                                      decoration: BoxDecoration(
                                        color: scheme.primaryContainer,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: scheme.primary
                                                .withOpacity(0.18),
                                            blurRadius: 18,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        _iconForQuestion(_index),
                                        size: 56,
                                        color: scheme.primary,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Back button below icon
                          if (_index > 0) ...[
                            const SizedBox(height: 16),
                            Center(
                              child: TextButton.icon(
                                onPressed: _goBack,
                                icon: Icon(Icons.arrow_back,
                                    color: scheme.primary),
                                label: Text(
                                  L10n.of().previousQuestion,
                                  style: TextStyle(color: scheme.primary),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Text(
                            q,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                  color: onSurface,
                                ),
                            textAlign: TextAlign.center,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                          const SizedBox(height: 30),

                          // Answer Buttons
                          _AnswerButton(
                            text: L10n.of().yes,
                            icon: Icons.radio_button_checked,
                            color: primaryTone,
                            onPressed: () => _answer(true),
                          ),
                          const SizedBox(height: 16),
                          _AnswerButton(
                            text: L10n.of().no,
                            icon: Icons.radio_button_off,
                            color: secondaryTone,
                            onPressed: () => _answer(false),
                          ),
                          const SizedBox(
                              height: 16), // Bottom padding for scroll
                          ],
                        ),
                      ),
                    ),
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

class _AnswerButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _AnswerButton({
    required this.text,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton>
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
        widget.onPressed();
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
              height: 60,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(_isPressed ? 0.8 : 0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: widget.color.withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(_isPressed ? 0.3 : 0.1),
                    blurRadius: _isPressed ? 15 : 8,
                    offset: Offset(0, _isPressed ? 8 : 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.text,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: widget.color,
                  ),
                  textAlign: TextAlign.center,
                  softWrap: true,
                  overflow: TextOverflow.visible,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
