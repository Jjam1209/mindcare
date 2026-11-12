import 'package:flutter/material.dart';
import '../utils/l10n.dart';

class LifestyleActivityResult {
  final double score;
  final String category;

  const LifestyleActivityResult({
    required this.score,
    required this.category,
  });
}

class LifestyleActivityQuestionnairePage extends StatefulWidget {
  static const String routeName = '/lifestyle-activities';

  const LifestyleActivityQuestionnairePage({super.key});

  @override
  State<LifestyleActivityQuestionnairePage> createState() =>
      _LifestyleActivityQuestionnairePageState();
}

class _LifestyleActivityQuestionnairePageState
    extends State<LifestyleActivityQuestionnairePage> {
  late final List<_ActivityQuestion> _questions;
  late final List<int?> _answers;
  int _currentIndex = 0;
  bool _isMovingForward = true; // Track direction for transition

  List<_LikertOption> get _options {
    final l10n = L10n.of();
    return [
      _LikertOption(value: 0, label: l10n.never),
      _LikertOption(value: 1, label: l10n.verySeldom),
      _LikertOption(value: 2, label: l10n.seldom),
      _LikertOption(value: 3, label: l10n.often),
      _LikertOption(value: 4, label: l10n.veryOften),
  ];
  }

  @override
  void initState() {
    super.initState();
    _questions = _buildQuestions();
    _answers = List<int?>.filled(_questions.length, null);
  }

  List<_ActivityQuestion> _buildQuestions() {
    final l10n = L10n.of();
    return [
      _ActivityQuestion(text: l10n.socialQ1),
      _ActivityQuestion(text: l10n.socialQ2),
      _ActivityQuestion(text: l10n.socialQ3),
      _ActivityQuestion(text: l10n.socialQ4),
      _ActivityQuestion(text: l10n.socialQ5),
      _ActivityQuestion(text: l10n.socialQ6),
      _ActivityQuestion(text: l10n.socialQ7),
      _ActivityQuestion(text: l10n.socialQ8),
    ];
  }

  String _mapScoreToCategory(int totalScore) {
    final l10n = L10n.of();
    if (totalScore >= 24) {
      return 'Regular'; // Keep English for database, will be translated in display
    }
    return 'Not Regular'; // Keep English for database, will be translated in display
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];
    final selectedValue = _answers[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of().socialActivityAssessment),
        centerTitle: false,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
        child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                _buildProgressHeader(context, progress),
                const SizedBox(height: 20),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (Widget child, Animation<double> animation) {
                      final offsetAnimation = Tween<Offset>(
                        begin: Offset(_isMovingForward ? 1.0 : -1.0, 0.0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ));
                      return SlideTransition(
                        position: offsetAnimation,
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: _buildQuestionCard(
                      context,
                      question,
                      selectedValue,
                      key: ValueKey<int>(_currentIndex),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildNavigationRow(),
              ],
            ),
              ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader(BuildContext context, double progress) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.assignment_turned_in,
                    color: Theme.of(context).primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${L10n.of().questionLabel} ${_currentIndex + 1} ${L10n.of().ofLabel} ${_questions.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            L10n.of().useLikertScale,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    _ActivityQuestion question,
    int? selectedValue, {
    Key? key,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.text,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: _options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final option = _options[index];
                final isSelected = selectedValue == option.value;
                return _LikertOptionTile(
                  option: option,
                  isSelected: isSelected,
                  onTap: () => _handleAnswer(option.value),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: _currentIndex == 0 ? null : _previousQuestion,
          icon: const Icon(Icons.arrow_back),
          label: Text(L10n.of().previousQuestionLabel),
        ),
        Text(
          '${L10n.of().progressLabel}: ${((_currentIndex + 1) / _questions.length * 100).round()}%',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  void _previousQuestion() {
    if (_currentIndex == 0) return;
    setState(() {
      _isMovingForward = false;
      _currentIndex--;
    });
  }

  void _handleAnswer(int value) {
    final bool isLast = _currentIndex == _questions.length - 1;
    setState(() {
      _answers[_currentIndex] = value;
      if (!isLast) {
        _isMovingForward = true;
        _currentIndex++;
      }
    });

    if (isLast) {
      _submitAnswers();
    }
  }

  void _submitAnswers() {
    if (_answers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.of().pleaseAnswerAllActivities),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final totalScore = _answers.fold<int>(
        0, (previousValue, element) => previousValue + element!);
    final category = _mapScoreToCategory(totalScore);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.emoji_people, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Text(L10n.of().complete),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    L10n.of().totalScore,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
        ),
                  const SizedBox(height: 8),
                  Text(
                    '$totalScore / 32',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    L10n.of().translateActivityLevel(category),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _categoryColor(category),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop(
                LifestyleActivityResult(
                  score: totalScore.toDouble(),
                  category: category,
                ),
              );
            },
            child: Text(L10n.of().saveAndContinue),
        ),
        ],
      ),
    );
  }
}

class _ActivityQuestion {
  final String text;

  const _ActivityQuestion({required this.text});
}

class _LikertOption {
  final int value;
  final String label;

  const _LikertOption({required this.value, required this.label});
}

class _LikertOptionTile extends StatefulWidget {
  final _LikertOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _LikertOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LikertOptionTile> createState() => _LikertOptionTileState();
}

class _LikertOptionTileState extends State<_LikertOptionTile>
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
    final Color primary = Theme.of(context).primaryColor;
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
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
                color: widget.isSelected
                    ? primary.withOpacity(_isPressed ? 0.25 : 0.15)
                    : (_isPressed ? primary.withOpacity(0.1) : Colors.white),
        border: Border.all(
                  color: widget.isSelected
                      ? primary
                      : (_isPressed
                          ? primary.withOpacity(0.5)
                          : Colors.grey.shade300),
                  width: widget.isSelected ? 1.8 : (_isPressed ? 1.5 : 1),
        ),
        boxShadow: [
          BoxShadow(
                    color: Colors.black.withOpacity(_isPressed ? 0.08 : 0.03),
                    blurRadius: _isPressed ? 15 : 10,
                    offset: Offset(0, _isPressed ? 8 : 4),
          ),
        ],
      ),
              child: Row(
        children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: widget.isSelected
                        ? primary
                        : (_isPressed
                            ? primary.withOpacity(0.3)
                            : Colors.grey.shade200),
                    child: Text(
                      widget.option.value.toString(),
                      style: TextStyle(
                        color: widget.isSelected || _isPressed
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.option.label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.isSelected || _isPressed
                            ? primary
                            : Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    widget.isSelected
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: widget.isSelected
                        ? primary
                        : (_isPressed
                            ? primary.withOpacity(0.7)
                            : Colors.grey.shade400),
                  ),
                ],
              ),
          ),
          );
        },
      ),
    );
  }
}

Color _categoryColor(String category) {
  final l10n = L10n.of();
  // Handle both English and Malay translations
  if (category == 'Regular' || category == l10n.regular) {
      return Colors.green.shade600;
  }
  if (category == 'Not Regular' || category == l10n.notRegular) {
      return Colors.orange.shade600;
  }
  return Colors.grey.shade600;
}
