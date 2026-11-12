import 'package:flutter/material.dart';
import '../utils/test_state.dart' show ProgressState, CollectedData;
import '../utils/l10n.dart';
import '../services/database_service.dart';

class HistoryPage extends StatefulWidget {
  static const String routeName = '/history';

  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String? _hypertension; // Hypertension
  String? _hyperlipidemia; // Hyperlipidemia
  String? _diabetes; // Diabetes

  bool _isLoading = false;
  bool _hasUnsavedChanges = false;

  List<String> get yesNo => ['Yes', 'No'];

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_hasUnsavedChanges) {
          return await showDialog(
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
                      child: Text(L10n.of().stay)),
                  FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(L10n.of().leave)),
              ],
            ),
          );
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(L10n.of().healthHistory),
          actions: [
            if (_hasUnsavedChanges)
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: const Icon(Icons.circle, color: Colors.orange, size: 12),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            L10n.of().assessmentProgress,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),
                        Text(
                          '3 of 6',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: 3 / 6,
                      backgroundColor:
                          Theme.of(context).primaryColor.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor),
                      minHeight: 6,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      L10n.of().healthHistory,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _InteractiveGuideCard(
                title: L10n.of().hypertension,
                description: L10n.of().hypertensionQuestion,
                icon: Icons.favorite,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              _LabeledRadioGroup(
                value: _hypertension,
                options: yesNo,
                onChanged: (v) => setState(() {
                  _hypertension = v;
                  _hasUnsavedChanges = true;
                }),
              ),
              const SizedBox(height: 16),
              _InteractiveGuideCard(
                title: L10n.of().hyperlipidemia,
                description: L10n.of().hyperlipidemiaQuestion,
                icon: Icons.water_drop,
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              _LabeledRadioGroup(
                value: _hyperlipidemia,
                options: yesNo,
                onChanged: (v) => setState(() {
                  _hyperlipidemia = v;
                  _hasUnsavedChanges = true;
                }),
              ),
              const SizedBox(height: 16),
              _InteractiveGuideCard(
                title: L10n.of().diabetes,
                description: L10n.of().diabetesQuestion,
                icon: Icons.bloodtype,
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              _LabeledRadioGroup(
                value: _diabetes,
                options: yesNo,
                onChanged: (v) => setState(() {
                  _diabetes = v;
                  _hasUnsavedChanges = true;
                }),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        if (_hypertension == null ||
                            _hyperlipidemia == null ||
                            _diabetes == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(L10n.of().pleaseCompleteAllFields)),
                          );
                          return;
                        }
                        setState(() => _isLoading = true);

                        // Save data to global state
                        CollectedData.hypertension = _hypertension;
                        CollectedData.hyperlipidemia = _hyperlipidemia;
                        CollectedData.diabetes = _diabetes;

                        // Save to database (both local and Firebase)
                        if (ProgressState.icNumber != null) {
                          try {
                            await DatabaseService.upsertHistoryData(
                              ProgressState.icNumber!,
                              hypertension: _hypertension,
                              hyperlipidemia: _hyperlipidemia,
                              diabetes: _diabetes,
                            );
                          } catch (e) {
                            print('Error saving history data: $e');
                          }
                        }

                        await Future.delayed(const Duration(milliseconds: 800));
                        setState(() => _isLoading = false);
                        ProgressState.historyDone = true;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(L10n.of().saved)),
                        );
                        Navigator.pop(context);
                      },
                child: _isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white))),
                          const SizedBox(width: 12),
                          Text(L10n.of().saving),
                        ],
                      )
                    : Text(L10n.of().saveAndContinue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InteractiveGuideCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const _InteractiveGuideCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  State<_InteractiveGuideCard> createState() => _InteractiveGuideCardState();
}

class _InteractiveGuideCardState extends State<_InteractiveGuideCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _elevation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _elevation = Tween<double>(begin: 2.0, end: 8.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scale.value,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.color.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.1),
                    blurRadius: _elevation.value,
                    offset: Offset(0, _elevation.value / 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: widget.color,
                                  ),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.description,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.black87, // Changed to black for better readability
                                    height: 1.3,
                                    fontWeight: FontWeight.w500, // Added weight for better readability
                                  ),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ],
                    ),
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

class _LabeledRadioGroup<T> extends StatelessWidget {
  final String? label;
  final T? value;
  final List<T> options;
  final ValueChanged<T?> onChanged;

  const _LabeledRadioGroup({
    this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(
              label!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            const SizedBox(height: 12),
          ],
          Column(
            children: options.map((option) {
              final isSelected = value == option;
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                child: GestureDetector(
                  onTap: () => onChanged(option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey.withOpacity(0.3),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Radio<T>(
                          value: option,
                          groupValue: value,
                          onChanged: onChanged,
                          activeColor: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            L10n.of().translateHealthCondition(option.toString()),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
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
          ),
        ],
      ),
    );
  }
}
