import 'package:flutter/material.dart';
import '../utils/l10n.dart';

class AdlTestPage extends StatefulWidget {
  static const String routeName = '/adl';

  const AdlTestPage({super.key});

  @override
  State<AdlTestPage> createState() => _AdlTestPageState();
}

class _AdlTestPageState extends State<AdlTestPage>
    with TickerProviderStateMixin {
  // ADL items per image
  List<Map<String, String>> get _questions {
    final l10n = L10n.of();
    return [
      {'question': l10n.adlBathing, 'image': 'bathing.png'},
      {'question': l10n.adlDressing, 'image': 'dressing.png'},
      {'question': l10n.adlToilet, 'image': 'toilet.png'},
      {'question': l10n.adlSitStand, 'image': 'sit_stand.png'},
      {'question': l10n.adlExcretion, 'image': 'excretion.png'},
      {'question': l10n.adlEating, 'image': 'eating.png'},
    ];
  }

  // 1=Independent, 0=Dependent
  final Map<int, int> _answers = {};
  int _index = 0;
  bool _isMovingForward = true; // Track direction for transition

  void _select(int value) {
    _answers[_index] = value;

    if (_index < _questions.length - 1) {
      setState(() {
        _isMovingForward = true;
        _index++;
      });
    } else {
      final int score = _answers.values.fold(0, (p, c) => p + c);
      _showResultDialog(score);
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

  void _showResultDialog(int score) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.accessibility_new,
                color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                L10n.of().adlTestComplete,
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
                    '$score / ${_questions.length}',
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
              _getScoreInterpretation(score),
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
              Navigator.of(context).pop(score);
            },
            child: Text(L10n.of().continueLabel),
          ),
        ],
      ),
    );
  }

  String _getScoreInterpretation(int score) {
    final l10n = L10n.of();
    if (score >= 5) {
      return l10n.adlExcellent;
    } else if (score >= 3) {
      return l10n.adlGood;
    } else {
      return l10n.adlSignificant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String q = _questions[_index]['question']!;
    final String imagePath = _questions[_index]['image']!;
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
                            Icons.accessibility_new,
                            color: scheme.primary,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              L10n.of().adlAssessment,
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
                          const SizedBox(height: 20),

                          // Question Image
                          Center(
                            child: Container(
                              width: 280,
                              height: 220,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: scheme.primary.withOpacity(0.25),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: scheme.primary.withOpacity(0.2),
                                    blurRadius: 18,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Image.asset(
                                  'assets/picture/$imagePath',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color:
                                          scheme.primary.withOpacity(0.12),
                                      child: Icon(
                                        Icons.help_outline,
                                        color: scheme.primary,
                                        size: 100,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          // Back button below image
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
                          const SizedBox(height: 20),

                          // Answer Buttons
                          _AdlAnswerButton(
                            text: L10n.of().independent,
                            color: primaryTone,
                            onPressed: () => _select(1),
                          ),
                          const SizedBox(height: 16),
                          _AdlAnswerButton(
                            text: L10n.of().dependent,
                            color: secondaryTone,
                            onPressed: () => _select(0),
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

class _AdlAnswerButton extends StatefulWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;

  const _AdlAnswerButton({
    required this.text,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_AdlAnswerButton> createState() => _AdlAnswerButtonState();
}

class _AdlAnswerButtonState extends State<_AdlAnswerButton>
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
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
