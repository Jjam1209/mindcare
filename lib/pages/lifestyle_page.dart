import 'package:flutter/material.dart';

import '../utils/test_state.dart' show CollectedData, ProgressState;
import '../utils/l10n.dart' show L10n, Language;
import '../data/local/db.dart';
import '../services/database_service.dart';
import 'activity_lifestyle_questionnaire_page.dart';
import 'physical_activity_questionnaire_page.dart';

class LifestylePage extends StatefulWidget {
  static const String routeName = '/lifestyle';

  const LifestylePage({super.key});

  @override
  State<LifestylePage> createState() => _LifestylePageState();
}

class _LifestylePageState extends State<LifestylePage> {
  static const int _currentStep = 2; // Lifestyle step
  static const int _totalSteps = 6;

  List<String> get _smokingOptions {
    final l10n = L10n.of();
    if (Language.code == 'ms') {
      return [l10n.smokerOption, l10n.exSmokerOption, l10n.nonSmokerOption];
    }
    return ['Smoker', 'Ex-Smoker', 'Non-Smoker'];
  }
  
  // Map displayed value back to English for database storage
  String? _mapSmokingOptionToEnglish(String? value) {
    if (value == null) return null;
    final l10n = L10n.of();
    if (Language.code == 'ms') {
      if (value == l10n.smokerOption) return 'Smoker';
      if (value == l10n.exSmokerOption) return 'Ex-Smoker';
      if (value == l10n.nonSmokerOption) return 'Non-Smoker';
    }
    return value;
  }
  
  // Map English value to display value
  String? _mapSmokingOptionToDisplay(String? value) {
    if (value == null) return null;
    final l10n = L10n.of();
    if (Language.code == 'ms') {
      return l10n.translateSmokingStatus(value);
    }
    return value;
  }
  String? _smokingStatus;
  String? _alcoholConsumption;
  String? _physicalActivity;
  String? _socialCategory;
  double? _socialScore;
  String? _physicalCategory;
  double? _physicalScore;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _smokingStatus = CollectedData.smokingStatus;
    _alcoholConsumption = CollectedData.alcoholConsumption;
    _physicalActivity = CollectedData.physicalActivity;
    _socialCategory = CollectedData.socialActivity;
    _socialScore = CollectedData.socialActivityScore;
    _physicalCategory = CollectedData.physicalActivityCategory;
    _physicalScore = CollectedData.physicalActivityScore;
  }

  Future<void> _openQuestionnaire() async {
    final result = await Navigator.pushNamed(
      context,
      LifestyleActivityQuestionnairePage.routeName,
    );

    if (result is LifestyleActivityResult) {
      setState(() {
        _socialCategory = result.category;
        _socialScore = result.score;
        _hasUnsavedChanges = true;
      });
      CollectedData.socialActivity = result.category;
      CollectedData.socialActivityScore = result.score;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${L10n.of().lifestyleQuestionnaireSaved} ${L10n.of().translateActivityLevel(result.category)} '
            '(${result.score.toStringAsFixed(0)}/32).',
          ),
        ),
      );
    }
  }

  Future<void> _openPhysicalActivityQuestionnaire() async {
    final result = await Navigator.pushNamed(
      context,
      PhysicalActivityQuestionnairePage.routeName,
    );

    if (result is PhysicalActivityResult) {
      setState(() {
        _physicalCategory = result.category;
        _physicalScore = result.score;
        _physicalActivity = result.category;
        _hasUnsavedChanges = true;
      });
      CollectedData.physicalActivityCategory = result.category;
      CollectedData.physicalActivityScore = result.score;
      CollectedData.physicalActivity = result.category;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${L10n.of().physicalActivityQuestionnaireSaved} ${L10n.of().translateActivityLevel(result.category)} '
            '(${result.score.toStringAsFixed(0)}/24).',
          ),
        ),
      );
    }
  }

  void _saveLifestyle() async {
    if (_smokingStatus == null || _alcoholConsumption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(L10n.of().pleaseCompleteAllLifestyle),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    CollectedData.smokingStatus = _smokingStatus;
    CollectedData.alcoholConsumption = _alcoholConsumption;
    if (_physicalActivity != null) {
      CollectedData.physicalActivity = _physicalActivity;
    }
    if (_socialCategory != null) {
      CollectedData.socialActivity = _socialCategory;
    }
    if (_physicalCategory != null) {
      CollectedData.physicalActivityCategory = _physicalCategory;
    }
    ProgressState.lifestyleDone = true;
    _hasUnsavedChanges = false;

    // Save to database (both local and Firebase)
    if (ProgressState.icNumber != null) {
      try {
        await DatabaseService.upsertLifestyleData(
          ProgressState.icNumber!,
          smokingStatus: _smokingStatus,
          alcoholConsumption: _alcoholConsumption,
          socialActivity: _socialCategory,
          physicalActivity: _physicalActivity,
          socialActivityScore: CollectedData.socialActivityScore,
          physicalActivityCategory: _physicalCategory,
          physicalActivityScore: CollectedData.physicalActivityScore,
        );
      } catch (e) {
        print('Error saving lifestyle data: $e');
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L10n.of().lifestyleInfoSaved)),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!_hasUnsavedChanges) return true;
        final shouldLeave = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                title: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        L10n.of().unsavedChanges,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                content: SingleChildScrollView(
                  child: Text(
                    L10n.of().unsavedChangesMessage,
                    softWrap: true,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(L10n.of().stay),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(L10n.of().leave),
                  ),
                ],
              ),
            ) ??
            false;
        return shouldLeave;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(L10n.of().lifestyleInformation),
          backgroundColor: Colors.blue.shade600,
          foregroundColor: Colors.white,
          actions: [
            if (_hasUnsavedChanges)
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: const Icon(Icons.circle, size: 12, color: Colors.orange),
              ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.blueGrey.shade50,
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProgressHeader(context),
                  const SizedBox(height: 20),
                  _buildSectionCard(
                    title: L10n.of().smokingStatus,
                    icon: Icons.smoking_rooms_outlined,
                    color: Colors.redAccent,
                    description: L10n.of().smokingStatusDescription,
                    child: _buildChoiceChips(
                      options: _smokingOptions,
                      selectedValue: _mapSmokingOptionToDisplay(_smokingStatus),
                      onSelected: (value) => setState(() {
                        _smokingStatus = _mapSmokingOptionToEnglish(value);
                        _hasUnsavedChanges = true;
                      }),
                      singleLine: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    title: L10n.of().alcoholConsumptionTitle,
                    icon: Icons.local_bar_outlined,
                    color: Colors.purpleAccent,
                    description: L10n.of().alcoholDescription,
                    child: _buildChoiceChips(
                      options: [L10n.of().yes, L10n.of().no],
                      selectedValue: _alcoholConsumption,
                      onSelected: (value) => setState(() {
                        _alcoholConsumption = value;
                        _hasUnsavedChanges = true;
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSocialActivityCard(),
                  const SizedBox(height: 16),
                  _buildPhysicalActivityCard(),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveLifestyle,
                    icon: const Icon(Icons.save_rounded),
                    label:
                        Text(_isSaving ? L10n.of().saving : L10n.of().saveLifestyleInfo),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader(BuildContext context) {
    final progress = _currentStep / _totalSteps;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                L10n.of().assessmentProgress,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '$_currentStep of $_totalSteps',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
            valueColor:
                AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          ),
          const SizedBox(height: 10),
          Text(
            L10n.of().lifestyleInformation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
    String? description,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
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
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87, // Black for better readability
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (description != null) ...[
            Text(
              description,
              style: TextStyle(
                fontSize: 16, // Increased from 15
                color: Colors.black87, // Changed from grey.shade700 to black
                height: 1.4,
                fontWeight: FontWeight.w500, // Added for better readability
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildChoiceChips({
    required List<String> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
    bool singleLine = false,
  }) {
    final chips = options
        .map(
          (option) => ChoiceChip(
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 16, // Increased from 15
                  fontWeight: FontWeight.w600,
                  color: selectedValue == option
                      ? Colors.white
                      : Colors
                          .black87, // Changed from blueGrey.shade700 to black
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
            selected: selectedValue == option,
            onSelected: (_) => onSelected(option),
            selectedColor: Colors.blue.shade600,
            backgroundColor: Colors.blueGrey.shade50,
            side: BorderSide(
              color: selectedValue == option
                  ? Colors.blue.shade600
                  : Colors.blueGrey.shade100,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          ),
        )
        .toList();

    if (singleLine) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: chips
              .expand((chip) => [chip, const SizedBox(width: 12)])
              .take(chips.length * 2 - 1)
              .toList(),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: chips,
    );
  }

  Widget _buildSocialActivityCard() {
    final hasResult = _socialScore != null && _socialCategory != null;
    final category = _socialCategory ?? L10n.of().notCompletedLabel;

    return _buildSectionCard(
      title: L10n.of().socialActivityAssessment,
      icon: Icons.groups_2_outlined,
      color: Colors.orange,
      description: L10n.of().socialActivityDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasResult) ...[
            _buildSocialScoreSummary(category),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              L10n.of().noQuestionnaireYet,
              style: TextStyle(
                fontSize: 18, // Increased from 17
                color: Colors
                    .black87, // Changed from grey.shade600 for better contrast
                fontWeight: FontWeight.w600, // Increased from w500
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.tonalIcon(
            onPressed: _openQuestionnaire,
            icon: Icon(hasResult ? Icons.refresh : Icons.assignment_rounded),
            label: Text(hasResult
                ? L10n.of().retakeLifestyleQuestionnaire
                : L10n.of().startLifestyleQuestionnaire),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialScoreSummary(String category) {
    final normalized = (_socialScore! / 32).clamp(0.0, 1.0);
    final Color chipColor = _categoryColor(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                '${L10n.of().scoreLabel}: ${_socialScore!.toStringAsFixed(0)} / 32',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Chip(
              label: Text(
                  L10n.of().translateActivityLevel(category),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                  softWrap: true,
                  overflow: TextOverflow.visible,
              ),
              backgroundColor: chipColor.withOpacity(0.15),
              labelStyle: TextStyle(
                color: chipColor,
                fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            color: chipColor,
          ),
        ),
      ],
    );
  }

  Widget _buildPhysicalActivityCard() {
    final hasResult = _physicalScore != null && _physicalCategory != null;
    final category = _physicalCategory ?? L10n.of().notCompletedLabel;

    return _buildSectionCard(
      title: L10n.of().physicalActivityAssessment,
      icon: Icons.directions_run,
      color: Colors.green,
      description: L10n.of().physicalActivityDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasResult) ...[
            _buildPhysicalScoreSummary(category),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              L10n.of().noQuestionnaireYet,
              style: TextStyle(
                fontSize: 18, // Increased from 17
                color: Colors
                    .black87, // Changed from grey.shade600 for better contrast
                fontWeight: FontWeight.w600, // Increased from w500
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.tonalIcon(
            onPressed: _openPhysicalActivityQuestionnaire,
            icon: Icon(hasResult ? Icons.refresh : Icons.fitness_center),
            label: Text(hasResult
                ? L10n.of().retakePhysicalActivityQuestionnaire
                : L10n.of().startPhysicalActivityQuestionnaire),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicalScoreSummary(String category) {
    final maxScore = 24.0;
    final normalized = (_physicalScore! / maxScore).clamp(0.0, 1.0);
    final Color chipColor = _categoryColor(category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                '${L10n.of().scoreLabel}: ${_physicalScore!.toStringAsFixed(0)} / 24',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                ),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Chip(
              label: Text(
                  L10n.of().translateActivityLevel(category),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                  softWrap: true,
                  overflow: TextOverflow.visible,
              ),
              backgroundColor: chipColor.withOpacity(0.15),
              labelStyle: TextStyle(
                color: chipColor,
                fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 12,
            backgroundColor: Colors.grey.shade200,
            color: chipColor,
          ),
        ),
      ],
    );
  }

  Color _categoryColor(String category) {
    // Handle both English and Malay translations
    if (category == 'Regular' || category == L10n.of().regular) {
        return Colors.green.shade600;
    }
    if (category == 'Not Regular' || category == L10n.of().notRegular) {
        return Colors.orange.shade600;
    }
    return Colors.grey.shade600;
  }
}
