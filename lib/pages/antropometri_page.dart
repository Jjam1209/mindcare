import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../utils/test_state.dart' show ProgressState, CollectedData;
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/database_service.dart';

class AntropometriPage extends StatefulWidget {
  static const String routeName = '/antropometri';

  const AntropometriPage({super.key});

  @override
  State<AntropometriPage> createState() => _AntropometriPageState();
}

class _AntropometriPageState extends State<AntropometriPage> {
  final TextEditingController _heightCm = TextEditingController();
  final TextEditingController _weightKg = TextEditingController();

  double? _bmi;

  bool _isLoading = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _heightCm.addListener(_recalc);
    _weightKg.addListener(_recalc);
  }

  @override
  void dispose() {
    _heightCm.dispose();
    _weightKg.dispose();
    super.dispose();
  }

  void _recalc() {
    final double? h = double.tryParse(_heightCm.text);
    final double? w = double.tryParse(_weightKg.text);
    if (h == null || w == null || h == 0) {
      setState(() => _bmi = null);
      return;
    }
    final double meters = h / 100.0;
    final double bmi = w / (meters * meters);
    setState(() {
      _bmi = bmi;
      _hasUnsavedChanges = true;
    });
  }

  String _bmiCategory(double bmi) {
    if (bmi < 22) return L10n.of().underweight;
    if (bmi <= 27) return L10n.of().normal;
    return L10n.of().overweight;
  }

  Color _bmiColor(double bmi) {
    if (bmi < 22) return Colors.amber;
    if (bmi <= 27) return Colors.green;
    return Colors.red;
  }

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
          title: Text(L10n.of().basicMeasurement),
          actions: [
            if (_hasUnsavedChanges)
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: const Icon(Icons.circle, color: Colors.orange, size: 12),
              ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.05),
                Theme.of(context).secondaryHeaderColor.withOpacity(0.03),
                Colors.white,
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress header
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).primaryColor.withOpacity(0.1),
                        Theme.of(context).primaryColor.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                        spreadRadius: 0,
                      ),
                    ],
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
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 16,
                                  ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                                ),
                          ),
                          Text(
                            '4 of 6',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 16,
                                ),
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: 4 / 6,
                        backgroundColor:
                            Theme.of(context).primaryColor.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        L10n.of().basicMeasurement,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.7),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                        textAlign: TextAlign.center,
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Form Fields Container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
                      Text(
                        L10n.of().physicalMeasurements,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: Theme.of(context).primaryColor,
                                  fontSize: 24,
                                ),
                        textAlign: TextAlign.center,
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                      const SizedBox(height: 24),
            TextField(
              controller: _heightCm,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
              decoration: InputDecoration(
                          labelText: L10n.of().heightCm,
                          labelStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColor,
                                  ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor:
                              Theme.of(context).primaryColor.withOpacity(0.05),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          suffixIcon: Tooltip(
                            message: L10n.of().heightTooltip,
                            child: const Icon(Icons.info_outline, color: Colors.blue),
                          ),
                        ),
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 16),
            TextField(
              controller: _weightKg,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
              decoration: InputDecoration(
                          labelText: L10n.of().weightKg,
                          labelStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColor,
                                  ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor:
                              Theme.of(context).primaryColor.withOpacity(0.05),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          suffixIcon: Tooltip(
                            message: L10n.of().weightTooltip,
                            child: const Icon(Icons.info_outline, color: Colors.blue),
                          ),
                        ),
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: InputDecoration(
                          labelText: L10n.of().bmiKgM2,
                          labelStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColor,
                                  ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor:
                              Theme.of(context).primaryColor.withOpacity(0.05),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          _bmi == null ? '-' : _bmi!.toStringAsFixed(2),
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _bmi != null
                                        ? _bmiColor(_bmi!)
                                        : Colors.grey,
                                    fontStyle: FontStyle.italic,
                                  ),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                    ],
                  ),
            ),
            const SizedBox(height: 16),
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      Text(
                        L10n.of().bmiVisualIndicator,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
              child: CustomPaint(
                          painter: _EnhancedBmiGaugePainter(
                            value: _bmi,
                            underweightLabel: L10n.of().underweight,
                            normalLabel: L10n.of().normal,
                            overweightLabel: L10n.of().overweight,
                          ),
                child: Center(
                  child: _bmi == null
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.monitor_weight_outlined,
                                        size: 48,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        L10n.of().enterHeightAndWeight,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                          fontWeight: FontWeight.w500,
                                        ),
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                        _bmi!.toStringAsFixed(2),
                                        style: TextStyle(
                                          fontSize: 32,
                                          fontWeight: FontWeight.bold,
                                          color: _bmiColor(_bmi!),
                                        ),
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                      ),
                                      const SizedBox(height: 8),
                            Text(
                              _bmiCategory(_bmi!),
                              style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                color: _bmiColor(_bmi!),
                              ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            ),
                          ],
                        ),
                ),
              ),
            ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // BMI Range Guide
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Theme.of(context).primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                            L10n.of().bmiRangeGuide,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                  ),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                                ),
                          ),
                        ],
            ),
            const SizedBox(height: 20),
                      Row(
                        children: [
                          // Underweight
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.amber.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    L10n.of().underweight,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '< 22',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Normal
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    L10n.of().normal,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '22 - 27',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Overweight
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    L10n.of().overweight,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '> 27',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color:
                                Theme.of(context).primaryColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: Theme.of(context).primaryColor,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                L10n.of().maintainHealthyBmi,
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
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
                ),
                const SizedBox(height: 24),
                // Submit Button Container
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Theme.of(context).primaryColor.withOpacity(0.1),
                        Theme.of(context).primaryColor.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context).primaryColor.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: FilledButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                if (_bmi == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.warning, color: Colors.white),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          L10n.of().pleaseEnterHeightAndWeight,
                                          maxLines: 2,
                                          softWrap: true,
                                          overflow: TextOverflow.visible,
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: Colors.orange,
                                  behavior: SnackBarBehavior.floating,
                                  margin: EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      16 +
                                          MediaQuery.of(context)
                                              .viewPadding
                                              .bottom),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                  );
                  return;
                }
                            setState(() => _isLoading = true);

                            // Save BMI to global state
                            CollectedData.bmi = _bmi;

                            // Save to database (both local and Firebase)
                            if (ProgressState.icNumber != null) {
                              try {
                                await DatabaseService.upsertAntropometriData(
                                  ProgressState.icNumber!,
                                  bmi: _bmi,
                                  weight: double.tryParse(_weightKg.text),
                                  height: double.tryParse(_heightCm.text),
                                );
                              } catch (e) {
                                print('Error saving antropometri data: $e');
                              }
                            }

                            await Future.delayed(
                                const Duration(milliseconds: 800));
                            setState(() => _isLoading = false);
                            ProgressState.antropometriDone = true;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.check_circle,
                                        color: Colors.white),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        L10n.of().physicalMeasurementsSaved,
                                        maxLines: 2,
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                margin: EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    16 +
                                        MediaQuery.of(context)
                                            .viewPadding
                                            .bottom),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            Navigator.pop(context);
                          },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: 18, horizontal: 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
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
                              Text(
                                L10n.of().saving,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_rounded, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                L10n.of().saveAndContinue,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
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

class _EnhancedBmiGaugePainter extends CustomPainter {
  final double? value; // BMI
  final String underweightLabel;
  final String normalLabel;
  final String overweightLabel;
  
  _EnhancedBmiGaugePainter({
    required this.value,
    required this.underweightLabel,
    required this.normalLabel,
    required this.overweightLabel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    final Offset center = Offset(width / 2, height * 0.8);
    final double radius = math.min(width, height) * 0.6;

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    // Enhanced colors with better contrast
    final List<_EnhancedSegment> segments = [
      _EnhancedSegment(
          color: const Color(0xFFFFB74D), // Amber
          start: 180,
          sweep: 60,
          label: underweightLabel,
          range: '< 22'),
      _EnhancedSegment(
          color: const Color(0xFF66BB6A), // Green
          start: 240,
          sweep: 60,
          label: normalLabel,
          range: '22 - 27'),
      _EnhancedSegment(
          color: const Color(0xFFEF5350), // Red
          start: 300,
          sweep: 60,
          label: overweightLabel,
          range: '> 27'),
    ];

    // Draw background segments
    for (final s in segments) {
      final Paint background = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round
        ..color = s.color.withOpacity(0.2);

      canvas.drawArc(
          arcRect, _deg2rad(s.start), _deg2rad(s.sweep), false, background);

      // Draw segment borders
      final Paint border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = s.color.withOpacity(0.4);

      canvas.drawArc(
          arcRect, _deg2rad(s.start), _deg2rad(s.sweep), false, border);
    }

    if (value != null) {
      // Map BMI to angle: 15..35 BMI range
      final double bmi = value!.clamp(15.0, 35.0);
      final double t = (bmi - 15.0) / (35.0 - 15.0); // 0..1
      final double angleDeg = 180 + t * 180; // 180..360

      // Get active color
      Color activeColor;
      if (bmi < 22) {
        activeColor = const Color(0xFFFFB74D);
      } else if (bmi <= 27) {
        activeColor = const Color(0xFF66BB6A);
      } else {
        activeColor = const Color(0xFFEF5350);
      }

      // Draw active segment with glow effect
      final Paint activeSegment = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round
        ..color = activeColor.withOpacity(0.8);

      // Find which segment this BMI falls into
      double segmentStart = 180;
      double segmentSweep = 60;
      for (final s in segments) {
        if (bmi >= _getBmiForAngle(s.start) &&
            bmi <= _getBmiForAngle(s.start + s.sweep)) {
          segmentStart = s.start;
          segmentSweep = s.sweep;
          break;
        }
      }

      canvas.drawArc(arcRect, _deg2rad(segmentStart), _deg2rad(segmentSweep),
          false, activeSegment);

      // Draw needle with shadow
      final Paint needleShadow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = Colors.black.withOpacity(0.3);

      final Paint needle = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = activeColor;

      final double angleRad = _deg2rad(angleDeg);
      final Offset end = Offset(
        center.dx + radius * math.cos(angleRad),
        center.dy + radius * math.sin(angleRad),
      );

      // Draw shadow first
      canvas.drawLine(Offset(center.dx + 2, center.dy + 2),
          Offset(end.dx + 2, end.dy + 2), needleShadow);

      // Draw needle
      canvas.drawLine(center, end, needle);

      // Draw hub with gradient effect
      final Paint hubShadow = Paint()..color = Colors.black.withOpacity(0.3);
      canvas.drawCircle(Offset(center.dx + 2, center.dy + 2), 8, hubShadow);

      final Paint hub = Paint()..color = activeColor;
      canvas.drawCircle(center, 8, hub);

      final Paint hubCenter = Paint()..color = Colors.white;
      canvas.drawCircle(center, 4, hubCenter);
    }

    // Draw labels
    _drawLabels(canvas, center, radius, segments);
  }

  void _drawLabels(Canvas canvas, Offset center, double radius,
      List<_EnhancedSegment> segments) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (final segment in segments) {
      final double midAngle = segment.start + segment.sweep / 2;
      final double labelRadius = radius + 35;

      final Offset labelPos = Offset(
        center.dx + labelRadius * math.cos(_deg2rad(midAngle)),
        center.dy + labelRadius * math.sin(_deg2rad(midAngle)),
      );

      // Draw label background
      final Paint labelBg = Paint()
        ..color = segment.color.withOpacity(0.1)
        ..style = PaintingStyle.fill;

      final Rect labelRect = Rect.fromCenter(
        center: labelPos,
        width: 60,
        height: 20,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(labelRect, const Radius.circular(10)),
        labelBg,
      );

      // Draw label text
      textPainter.text = TextSpan(
        text: segment.range,
        style: TextStyle(
          color: segment.color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          labelPos.dx - textPainter.width / 2,
          labelPos.dy - textPainter.height / 2,
        ),
      );
    }
  }

  double _getBmiForAngle(double angle) {
    // Convert angle back to BMI for range checking
    final double t = (angle - 180) / 180; // 0..1
    return 15.0 + t * 20.0; // 15..35
  }

  double _deg2rad(double deg) => deg * math.pi / 180.0;

  @override
  bool shouldRepaint(covariant _EnhancedBmiGaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

class _EnhancedSegment {
  final Color color;
  final double start;
  final double sweep;
  final String label;
  final String range;

  _EnhancedSegment({
    required this.color,
    required this.start,
    required this.sweep,
    required this.label,
    required this.range,
  });
}
