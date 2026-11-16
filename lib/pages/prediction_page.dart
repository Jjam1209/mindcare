import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/test_state.dart' show TestState, CollectedData, ProgressState;
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/mci_prediction_service.dart';
import '../services/mci_local_prediction_service.dart';
import '../services/mci_gradient_boosting_service.dart';
import '../services/health_tips_service.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';
import 'home_page.dart';
import 'goal_setting_page.dart';

class PredictionPage extends StatefulWidget {
  static const String routeName = '/predict';

  const PredictionPage({super.key});

  @override
  State<PredictionPage> createState() => _PredictionPageState();
}

class _PredictionPageState extends State<PredictionPage>
    with TickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnimation;
  late AnimationController _celebrationController;
  bool _showCelebration = false;

  // Database data
  User? _user;
  DemographicDataData? _demographic;
  LifestyleDataData? _lifestyle;
  HistoryDataData? _history;
  AntropometriDataData? _antropometri;
  List<AssessmentWithBreakdown> _assessments = [];
  bool _loadingData = true;

  // ML Prediction state (kept for future use, but currently using mock calculation)
  Map<String, dynamic>? _mlPredictionResult;
  bool _usingMLModel = false;

  // Health tips
  List<HealthTip> _healthTips = [];
  bool _loadingTips = true;

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _gaugeAnimation = CurvedAnimation(
      parent: _gaugeController,
      curve: Curves.easeOutCubic,
    );
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _gaugeController.forward();

    // Load assessment data from database
    _loadAssessmentData().then((_) {
      // After loading data, try to get ML prediction
      _getMLPrediction();
      // Load health tips
      _loadHealthTips();
    });

    // Trigger celebration animation after gauge animation completes
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() {
          _showCelebration = true;
        });
        _celebrationController.forward();
        Future.delayed(const Duration(milliseconds: 2000), () {
          if (mounted) {
            setState(() {
              _showCelebration = false;
            });
          }
        });
      }
    });
  }

  Future<void> _loadAssessmentData() async {
    if (ProgressState.icNumber == null) {
      setState(() => _loadingData = false);
      return;
    }

    try {
      final db = await AppDatabase.open();
      final ic = ProgressState.icNumber!;

      // Load from local database first
      _user = await db.getUserByIc(ic);
      _demographic = await db.getDemographicData(ic);
      _lifestyle = await db.getLifestyleData(ic);
      _history = await db.getHistoryData(ic);
      _antropometri = await db.getAntropometriData(ic);
      _assessments = await db.listAssessments(ic);

      // ALWAYS sync from Firebase to get latest data
      try {
        // Load demographic from Firebase and update local DB
        final fbDemographic = await FirebaseService.getDemographicData(ic);
        if (fbDemographic != null) {
          print('📊 Syncing demographic data from Firebase');
          try {
            await db.upsertDemographicData(
              ic,
              gender: fbDemographic['gender'] as String?,
              race: fbDemographic['race'] as String?,
              maritalStatus: fbDemographic['maritalStatus'] as String?,
              educationYears: fbDemographic['educationYears'] as int?,
              educationLevel: fbDemographic['educationLevel'] as String?,
              householdIncome:
                  (fbDemographic['householdIncome'] as num?)?.toDouble(),
              phoneNumber: fbDemographic['phoneNumber'] as String?,
              workingStatus: fbDemographic['workingStatus'] as String?,
              state: fbDemographic['state'] as String?,
              district: fbDemographic['district'] as String?,
            );
            _demographic = await db.getDemographicData(ic);
            print(
                '✅ Demographic synced: phone=${_demographic?.phoneNumber}, working=${_demographic?.workingStatus}');
          } catch (e) {
            print('  ⚠️ Could not save Firebase demographic to local DB: $e');
          }
        }

        // Load lifestyle from Firebase and update local DB
        final fbLifestyle = await FirebaseService.getLifestyleData(ic);
        if (fbLifestyle != null) {
          print('📊 Syncing lifestyle data from Firebase');
          try {
            await db.upsertLifestyleData(
              ic,
              smokingStatus: fbLifestyle['smokingStatus'] as String?,
              alcoholConsumption: fbLifestyle['alcoholConsumption'] as String?,
              socialActivity: fbLifestyle['socialActivity'] as String?,
              physicalActivity: fbLifestyle['physicalActivity'] as String?,
              socialActivityScore:
                  (fbLifestyle['socialActivityScore'] as num?)?.toDouble(),
              physicalActivityCategory:
                  fbLifestyle['physicalActivityCategory'] as String?,
              physicalActivityScore:
                  (fbLifestyle['physicalActivityScore'] as num?)?.toDouble(),
            );
            _lifestyle = await db.getLifestyleData(ic);
            print(
                '✅ Lifestyle synced: physical=${_lifestyle?.physicalActivity}, social=${_lifestyle?.socialActivity}');
          } catch (e) {
            print('  ⚠️ Could not save Firebase lifestyle to local DB: $e');
          }
        }

        // Load history from Firebase and update local DB
        final fbHistory = await FirebaseService.getHistoryData(ic);
        if (fbHistory != null) {
          print('📊 Syncing history data from Firebase');
          try {
            await db.upsertHistoryData(
              ic,
              hypertension: fbHistory['hypertension'] as String?,
              hyperlipidemia: fbHistory['hyperlipidemia'] as String?,
              diabetes: fbHistory['diabetes'] as String?,
            );
            _history = await db.getHistoryData(ic);
          } catch (e) {
            print('  ⚠️ Could not save Firebase history to local DB: $e');
          }
        }

        // Load antropometri from Firebase and update local DB
        final fbAntropometri = await FirebaseService.getAntropometriData(ic);
        if (fbAntropometri != null) {
          print('📊 Syncing antropometri data from Firebase');
          try {
            await db.upsertAntropometriData(
              ic,
              bmi: (fbAntropometri['bmi'] as num?)?.toDouble(),
              weight: (fbAntropometri['weight'] as num?)?.toDouble(),
              height: (fbAntropometri['height'] as num?)?.toDouble(),
            );
            _antropometri = await db.getAntropometriData(ic);
          } catch (e) {
            print('  ⚠️ Could not save Firebase antropometri to local DB: $e');
          }
        }
      } catch (e) {
        print('⚠️ Warning: Could not load data from Firebase: $e');
        // Continue with local data only
      }

      setState(() => _loadingData = false);
    } catch (e) {
      print('Error loading assessment data: $e');
      setState(() => _loadingData = false);
    }
  }

  Future<void> _loadHealthTips() async {
    if (_loadingData) return;

    try {
      final tips = await HealthTipsService.getPersonalizedTips(
        lifestyle: _lifestyle,
        history: _history,
        antropometri: _antropometri,
        assessments: _assessments,
      );

      if (mounted) {
        setState(() {
          _healthTips = tips;
          _loadingTips = false;
        });
      }
    } catch (e) {
      print('Error loading health tips: $e');
      if (mounted) {
        setState(() {
          _healthTips = [];
          _loadingTips = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  /// Build features map for ML model from database data
  Map<String, dynamic> _buildFeaturesMap() {
    final features = <String, dynamic>{};

    // Basic demographics
    features['Jantina'] = _demographic?.gender ??
        _user?.gender ??
        CollectedData.gender ??
        'Perempuan';
    features['Umur'] = _user?.age ?? ProgressState.calculatedAge ?? 0;
    features['Status_Perkahwinan'] = _demographic?.maritalStatus ?? 'Berkahwin';
    features['Tahun_Pendidikan'] = _demographic?.educationYears ?? 0;
    features['Taraf_Pendidikan'] = _demographic?.educationLevel ?? 'Rendah';
    features['Household_Income'] = _demographic?.householdIncome?.toInt() ?? 0;

    // Lifestyle
    features['Status_Merokok'] =
        _lifestyle?.smokingStatus ?? CollectedData.smokingStatus ?? 'Tidak';
    features['Alcohol_Consumption'] = _lifestyle?.alcoholConsumption ??
        CollectedData.alcoholConsumption ??
        'Tidak';

    // Health history (convert Yes/No to 1/0)
    features['Hypertension'] =
        (_history?.hypertension == 'Yes' || CollectedData.hypertension == 'Yes')
            ? 1
            : 0;
    features['Hyperlipidemia'] = (_history?.hyperlipidemia == 'Yes' ||
            CollectedData.hyperlipidemia == 'Yes')
        ? 1
        : 0;
    features['Diabetes'] =
        (_history?.diabetes == 'Yes' || CollectedData.diabetes == 'Yes')
            ? 1
            : 0;

    // Physical measurements
    features['BMI'] = _antropometri?.bmi ?? CollectedData.bmi ?? 0.0;

    // Assessment scores
    try {
      final gdsAssessment =
          _assessments.firstWhere((a) => a.assessment.kind == 'GDS');
      features['GDS'] = gdsAssessment.assessment.score.toInt();
    } catch (e) {
      features['GDS'] = TestState.gdsScore ?? 0;
    }

    try {
      final iadlAssessment =
          _assessments.firstWhere((a) => a.assessment.kind == 'IADL');
      features['IADL'] = iadlAssessment.assessment.score.toInt();
    } catch (e) {
      features['IADL'] = TestState.iadlScore ?? 0;
    }

    try {
      final adlAssessment =
          _assessments.firstWhere((a) => a.assessment.kind == 'ADL');
      features['ADL'] = adlAssessment.assessment.score.toInt();
    } catch (e) {
      features['ADL'] = TestState.adlScore ?? 0;
    }

    // Lifestyle activities
    features['Socialactivity'] = _lifestyle?.socialActivity ?? 'Kadang-kadang';
    features['Physical_Activity_Senaman'] =
        _lifestyle?.physicalActivity ?? 'Kadang-kadang';

    // MY-MINDD diet score
    try {
      final myMinddAssessment =
          _assessments.firstWhere((a) => a.assessment.kind == 'MYMINDD');
      features['MIND_Diet_Score'] = myMinddAssessment.assessment.score;
    } catch (e) {
      features['MIND_Diet_Score'] = CollectedData.myMindDietScore ?? 0.0;
    }

    // Derived features (optional, model may handle these)
    final age = features['Umur'] as int;
    if (age >= 65) {
      features['Age_Group'] = 'Lanjut';
    } else if (age >= 50) {
      features['Age_Group'] = 'Tengah';
    } else {
      features['Age_Group'] = 'Muda';
    }

    final bmi = features['BMI'] as double;
    if (bmi >= 30) {
      features['BMI_Category'] = 'Obese';
    } else if (bmi >= 25) {
      features['BMI_Category'] = 'Overweight';
    } else if (bmi >= 18.5) {
      features['BMI_Category'] = 'Normal';
    } else {
      features['BMI_Category'] = 'Underweight';
    }

    final educationLevel = features['Taraf_Pendidikan'] as String;
    if (educationLevel.contains('Tinggi') ||
        educationLevel.contains('University')) {
      features['Education_Level'] = 'Tinggi';
    } else if (educationLevel.contains('Sederhana') ||
        educationLevel.contains('Secondary')) {
      features['Education_Level'] = 'Sederhana';
    } else {
      features['Education_Level'] = 'Rendah';
    }

    // Health risk score
    int healthRisk = 0;
    if (features['Hypertension'] == 1) healthRisk++;
    if (features['Hyperlipidemia'] == 1) healthRisk++;
    if (features['Diabetes'] == 1) healthRisk++;
    if (features['Status_Merokok'] == 'Smoker' ||
        features['Status_Merokok'] == 'Ya') healthRisk++;
    if (features['Alcohol_Consumption'] == 'Yes' ||
        features['Alcohol_Consumption'] == 'Ya') healthRisk++;
    features['Health_Risk_Score'] = healthRisk;

    // Cognitive score (estimated MMSE)
    final cognitiveScore = _calculateCognitiveScore();
    features['Cognitive_Score'] = cognitiveScore;

    return features;
  }

  /// Get ML prediction using Gradient Boosting (TRUE ML with decision trees)
  /// Falls back to API, then local weighted algorithm if both fail
  Future<void> _getMLPrediction() async {
    if (_loadingData) return; // Wait for data to load first

    final features = _buildFeaturesMap();

    // Debug: Print all feature values to verify they're loaded correctly
    print('📊 Features for ML Prediction:');
    print('   MIND_Diet_Score: ${features['MIND_Diet_Score']}');
    print('   Socialactivity: ${features['Socialactivity']}');
    print(
        '   Physical_Activity_Senaman: ${features['Physical_Activity_Senaman']}');
    print('   BMI: ${features['BMI']}');
    print('   GDS: ${features['GDS']}');
    print('   IADL: ${features['IADL']}');
    print('   ADL: ${features['ADL']}');
    print('   Umur: ${features['Umur']}');
    print('   Tahun_Pendidikan: ${features['Tahun_Pendidikan']}');
    print('   Household_Income: ${features['Household_Income']}');
    print('   Hypertension: ${features['Hypertension']}');
    print('   Hyperlipidemia: ${features['Hyperlipidemia']}');
    print('   Diabetes: ${features['Diabetes']}');
    print('   Status_Perkahwinan: ${features['Status_Perkahwinan']}');
    print('   Jantina: ${features['Jantina']}');
    Map<String, dynamic>? result;
    bool usingML = false;

    // PRIMARY: Use Gradient Boosting with actual decision tree inference
    // This is TRUE machine learning running on-device!
    try {
      final gbResult = MCIGradientBoostingService.predictMCI(features);

      if (mounted && gbResult['success'] == true) {
        result = gbResult;
        usingML = true;
        print(
            '✅ Using Gradient Boosting ML (${gbResult['trees_used']} decision trees)');
      }
    } catch (e) {
      print('⚠️ Gradient Boosting failed: $e');
      // Continue to API fallback
    }

    // FALLBACK 1: Try remote API if Gradient Boosting fails
    if (result == null) {
      try {
        final apiResult = await MCIPredictionService.predictMCI(features);

        if (mounted && apiResult['success'] == true) {
          result = apiResult;
          usingML = true;
          print('✅ Using Remote API ML');
        }
      } catch (e) {
        print('⚠️ Remote API failed: $e');
        // Continue to local prediction
      }
    }

    // FALLBACK 2: Use local weighted prediction algorithm
    if (result == null) {
      try {
        final localResult = MCILocalPredictionService.predictMCI(features);
        result = localResult;
        usingML = true; // Mark as using model (local algorithm)
        print('✅ Using Local Weighted Algorithm');
      } catch (e) {
        // Even local prediction failed, fall back to mock
        print('⚠️ All ML methods failed, using mock calculation');
        result = null;
        usingML = false;
      }
    }

    // Update state and save prediction ONCE
    if (mounted) {
      setState(() {
        _mlPredictionResult = result;
        _usingMLModel = usingML;
      });
      // Save prediction to Firebase only once, after determining which method to use
      _savePredictionToDatabase(result, features);
    }
  }

  /// Save prediction result to database (Firebase)
  Future<void> _savePredictionToDatabase(
    Map<String, dynamic>? mlResult,
    Map<String, dynamic> features,
  ) async {
    if (ProgressState.icNumber == null) return;

    try {
      final riskPercentage = _getRiskPercentage();
      // Always use MCI Risk labels based on percentage thresholds
      // Use English-only label for Firebase storage
      final predictionLabel = _getRiskLabelForStorage(riskPercentage);
      final confidenceLabel = _getConfidenceLabel(riskPercentage);

      await DatabaseService.savePrediction(
        userIc: ProgressState.icNumber!,
        riskPercentage: riskPercentage,
        predictionLabel: predictionLabel,
        confidenceLabel: confidenceLabel,
        features: features,
        mlResult: mlResult,
      );
      print('✅ Prediction saved to database');
      print('   Risk: $predictionLabel, Confidence: $confidenceLabel');
    } catch (e) {
      print('⚠️ Warning: Could not save prediction: $e');
    }
  }

  /// Get risk label for Firebase storage (English only)
  String _getRiskLabelForStorage(double percentage) {
    if (percentage >= 65) {
      return 'High MCI Risk';
    } else if (percentage >= 35) {
      return 'Moderate MCI Risk';
    } else {
      return 'Low MCI Risk';
    }
  }

  /// Get confidence label based on risk percentage
  /// High risk (>= 65%) = High confidence
  /// Moderate risk (35-64%) = Moderate confidence
  /// Low risk (< 35%) = Low confidence
  String _getConfidenceLabel(double percentage) {
    if (percentage >= 65) {
      return 'High';
    } else if (percentage >= 35) {
      return 'Moderate';
    } else {
      return 'Low';
    }
  }

  /// Get short risk label (Low, Moderate, High) for gauge display
  String _getShortRiskLabel(double percentage) {
    final l10n = L10n.of();
    if (percentage >= 65) {
      return l10n.highRisk;
    } else if (percentage >= 35) {
      return l10n.moderateRisk;
    } else {
      return l10n.lowRisk;
    }
  }

  /// Get the risk percentage - uses ML model if available, otherwise mock calculation
  /// Always returns MCI risk percentage (0-100)
  /// Focuses on MCI risk only - no "NoMCI" labels
  double _getRiskPercentage() {
    if (_usingMLModel && _mlPredictionResult != null) {
      final probability = _mlPredictionResult!['probability'] as double? ?? 0.0;

      // Always use probability directly as MCI risk percentage
      // The algorithm now always returns MCI risk (not "NoMCI")
      // Probability of 0.0 = 0% MCI risk, 1.0 = 100% MCI risk
      return (probability * 100).clamp(0.0, 100.0);
    }

    // Fallback to mock calculation
    return _calculateMockRiskPercentage();
  }

  // Calculate a mock prediction risk percentage (0-100) based on database assessment data
  // Used as fallback when ML API is unavailable
  double _calculateMockRiskPercentage() {
    final cognitiveScore = _calculateCognitiveScore();
    final healthRisk = _calculateHealthRiskScore();
    final myMindScore = _getMyMindScore();

    // Lower cognitive score = higher risk
    // Higher health risk = higher risk
    // Lower MY-MINDD score = higher risk

    double risk = 30.0; // Base risk

    // Cognitive impact (0-30 score, lower = higher risk)
    risk += (30 - cognitiveScore) * 1.5;

    // Health risk impact (0-5)
    risk += healthRisk * 5.0;

    // Diet impact (0-11 score, lower = higher risk)
    risk += (11 - myMindScore) * 2.0;

    return risk.clamp(0.0, 100.0);
  }

  // Get MY-MINDD score from database, fallback to in-memory state
  double _getMyMindScore() {
    try {
      final myMinddAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'MYMINDD',
      );
      return myMinddAssessment.assessment.score;
    } catch (e) {
      // Fallback to in-memory state if not in database
      return CollectedData.myMindDietScore ?? 0.0;
    }
  }

  int _calculateHealthRiskScore() {
    int score = 0;
    // Use database data if available, otherwise fallback to in-memory state
    final hypertension = _history?.hypertension ?? CollectedData.hypertension;
    final hyperlipidemia =
        _history?.hyperlipidemia ?? CollectedData.hyperlipidemia;
    final diabetes = _history?.diabetes ?? CollectedData.diabetes;
    final smokingStatus =
        _lifestyle?.smokingStatus ?? CollectedData.smokingStatus;
    final alcoholConsumption =
        _lifestyle?.alcoholConsumption ?? CollectedData.alcoholConsumption;

    if (hypertension == 'Yes') score += 1;
    if (hyperlipidemia == 'Yes') score += 1;
    if (diabetes == 'Yes') score += 1;
    if (smokingStatus == "Smoker") score += 1;
    if (alcoholConsumption == "Yes") score += 1;
    return score;
  }

  int _calculateCognitiveScore() {
    // Get scores from database assessments, fallback to in-memory state
    int gds = 0;
    int iadl = 0;
    int adl = 0;

    try {
      final gdsAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'GDS',
      );
      gds = gdsAssessment.assessment.score.toInt();
    } catch (e) {
      gds = TestState.gdsScore ?? 0;
    }

    try {
      final iadlAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'IADL',
      );
      iadl = iadlAssessment.assessment.score.toInt();
    } catch (e) {
      iadl = TestState.iadlScore ?? 0;
    }

    try {
      final adlAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'ADL',
      );
      adl = adlAssessment.assessment.score.toInt();
    } catch (e) {
      adl = TestState.adlScore ?? 0;
    }

    int estimatedMMSE = 30;
    estimatedMMSE -= gds;
    estimatedMMSE -= (16 - iadl);
    estimatedMMSE -= (6 - adl);
    return estimatedMMSE.clamp(0, 30);
  }

  // Get BMI category based on Malaysian BMI Range Guide
  // Underweight: < 22, Normal: 22-27, Overweight: > 27
  String _getBMICategory(double bmi) {
    if (bmi > 27) {
      return 'Overweight';
    } else if (bmi >= 22) {
      return 'Normal';
    } else {
      return 'Underweight';
    }
  }

  // Get color for MCI Risk based on percentage:
  // High (>= 65%): Red
  // Mid (35-64%): Yellow/Orange
  // Low (< 35%): Green
  Color _getMciRiskColor(double percentage) {
    if (percentage >= 65) {
      // High risk = Red
      if (percentage >= 80) return Colors.red.shade700; // Very high = dark red
      return Colors.red; // High = red
    } else if (percentage >= 35) {
      // Mid risk = Yellow/Orange
      if (percentage >= 50) return Colors.orange.shade600; // Mid-high = orange
      return Colors.orange; // Mid = orange/yellow
    } else {
      // Low risk = Green
      if (percentage >= 20)
        return Colors.green.shade500; // Low-mid = medium green
      return Colors.green.shade600; // Very low = green
    }
  }

  @override
  Widget build(BuildContext context) {
    final riskPercentage = _getRiskPercentage();
    // Always show MCI Risk with color based on percentage (high=red, mid=yellow, low=green)
    final riskColor = _getMciRiskColor(riskPercentage);
    final highFactors = _getHighFactors();

    return WillPopScope(
      onWillPop: () async {
        // If all assessments are complete, navigate to home page instead of going back
        if (ProgressState.canPredict) {
          Navigator.pushReplacementNamed(context, HomePage.routeName);
          return false; // Prevent default back navigation
        }
        return true; // Allow normal back navigation
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            L10n.of().mciRiskAssessment,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
          ),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF14384F),
          elevation: 0,
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.blue.shade50,
                Colors.white,
              ],
            ),
          ),
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Percentage Meter Wheel at Top
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            riskColor.withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: riskColor.withOpacity(0.2),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                        border: Border.all(
                          color: riskColor.withOpacity(0.2),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            L10n.of().mciRiskAssessment,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.blue.shade900,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          AnimatedBuilder(
                            animation: _gaugeAnimation,
                            builder: (context, child) {
                              return _PercentageMeterWheel(
                                percentage:
                                    riskPercentage * _gaugeAnimation.value,
                                riskColor: riskColor,
                                riskLevelLabel:
                                    _getShortRiskLabel(riskPercentage),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Test Summary Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.blue.shade50,
                              Colors.white,
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.assessment,
                                    color: Colors.blue.shade700, size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  L10n.of().assessmentSummary,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // High Risk Factors Section
                            if (highFactors.isNotEmpty) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.orange.shade200,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.orange.shade700,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          L10n.of().highRiskFactors,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.orange.shade900,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    ...highFactors.map((factor) => Padding(
                                          padding: const EdgeInsets.only(
                                            left: 30,
                                            top: 6,
                                            bottom: 6,
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.arrow_right,
                                                size: 18,
                                                color: Colors.orange.shade700,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  factor,
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    height: 1.35,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        Colors.orange.shade900,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],
                            // Assessment Scores from Database
                            if (_loadingData)
                              const Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(),
                              )
                            else ...[
                              // Test Scores
                              _buildSummaryRow(L10n.of().gdsScore,
                                  _getAssessmentScoreSafe('GDS', 15.0)),
                              _buildSummaryRow(L10n.of().iadlScore,
                                  _getAssessmentScoreSafe('IADL', 16.0)),
                              _buildSummaryRow(L10n.of().adlScore,
                                  _getAssessmentScoreSafe('ADL', 6.0)),
                              _buildSummaryRow(L10n.of().myMinddDietScore,
                                  _getAssessmentScoreSafe('MYMINDD', 11.0)),

                              // Demographic Information - Always show
                              const Divider(height: 24),
                              _buildSectionHeader(L10n.of().demographicInfo),
                              if (_demographic?.gender != null)
                                _buildSummaryRow(
                                    L10n.of().genderLabel,
                                    L10n.of()
                                        .translateGender(_demographic!.gender)),
                              // Always show phone, working status, and address
                              _buildSummaryRow(
                                  L10n.of().phoneNumberLabel,
                                  _demographic?.phoneNumber ??
                                      L10n.of().notProvided),
                              _buildSummaryRow(
                                  L10n.of().workingStatusLabel,
                                  L10n.of().translateWorkingStatus(
                                      _demographic?.workingStatus)),
                              _buildSummaryRow(L10n.of().stateLabel,
                                  _demographic?.state ?? L10n.of().notProvided),
                              _buildSummaryRow(
                                  L10n.of().districtLabel,
                                  _demographic?.district ??
                                      L10n.of().notProvided),
                              if (_demographic?.race != null)
                                _buildSummaryRow(
                                    L10n.of().raceLabel,
                                    L10n.of()
                                        .translateRace(_demographic!.race)),
                              if (_user?.age != null)
                                _buildSummaryRow(
                                    L10n.of().ageLabel, '${_user!.age}'),
                              if (_demographic?.maritalStatus != null)
                                _buildSummaryRow(
                                    L10n.of().maritalStatusLabel,
                                    L10n.of().translateMaritalStatus(
                                        _demographic!.maritalStatus)),
                              if (_demographic?.educationLevel != null)
                                _buildSummaryRow(
                                    L10n.of().educationLabel,
                                    L10n.of().translateEducationLevel(
                                        _demographic!.educationLevel)),
                              if (_demographic?.educationYears != null)
                                _buildSummaryRow(L10n.of().educationYearsLabel,
                                    '${_demographic!.educationYears}'),
                              if (_demographic?.householdIncome != null)
                                _buildSummaryRow(L10n.of().householdIncomeLabel,
                                    'RM ${_demographic!.householdIncome!.toStringAsFixed(0)}'),

                              // Lifestyle Information - Always show physical and social activity
                              const Divider(height: 24),
                              _buildSectionHeader(L10n.of().lifestyleLabel),
                              // Always show physical and social activity status
                              _buildSummaryRow(
                                  L10n.of().physicalActivityLabel,
                                  L10n.of().translateActivityLevel(
                                      _lifestyle?.physicalActivity)),
                              if (_lifestyle?.physicalActivityScore != null)
                                _buildSummaryRow(
                                    L10n.of().physicalActivityScore,
                                    _lifestyle!.physicalActivityScore!
                                        .toStringAsFixed(1)),
                              _buildSummaryRow(
                                  L10n.of().socialActivityLabel,
                                  L10n.of().translateActivityLevel(
                                      _lifestyle?.socialActivity)),
                              if (_lifestyle?.socialActivityScore != null)
                                _buildSummaryRow(
                                    L10n.of().socialActivityScore,
                                    _lifestyle!.socialActivityScore!
                                        .toStringAsFixed(1)),
                              if (_lifestyle?.smokingStatus != null)
                                _buildSummaryRow(
                                    L10n.of().smokingLabel,
                                    L10n.of().translateSmokingStatus(
                                        _lifestyle!.smokingStatus)),
                              if (_lifestyle?.alcoholConsumption != null)
                                _buildSummaryRow(
                                    L10n.of().alcoholLabel,
                                    L10n.of().translateAlcoholConsumption(
                                        _lifestyle!.alcoholConsumption)),

                              // Health History
                              if (_history != null) ...[
                                const Divider(height: 24),
                                _buildSectionHeader(L10n.of().healthHistory),
                                if (_history!.hypertension != null)
                                  _buildSummaryRow(
                                      L10n.of().hypertensionLabel,
                                      L10n.of().translateHealthCondition(
                                          _history!.hypertension)),
                                if (_history!.hyperlipidemia != null)
                                  _buildSummaryRow(
                                      L10n.of().hyperlipidemiaLabel,
                                      L10n.of().translateHealthCondition(
                                          _history!.hyperlipidemia)),
                                if (_history!.diabetes != null)
                                  _buildSummaryRow(
                                      L10n.of().diabetesLabel,
                                      L10n.of().translateHealthCondition(
                                          _history!.diabetes)),
                              ],

                              // Physical Measurements
                              if (_antropometri != null) ...[
                                const Divider(height: 24),
                                _buildSectionHeader(
                                    L10n.of().physicalMeasurements),
                                if (_antropometri!.bmi != null)
                                  _buildSummaryRow(L10n.of().bmiLabel,
                                      '${_antropometri!.bmi!.toStringAsFixed(2)} (${L10n.of().translateBMICategory(_getBMICategory(_antropometri!.bmi!))})'),
                                if (_antropometri!.weight != null)
                                  _buildSummaryRow(L10n.of().weightLabel,
                                      '${_antropometri!.weight!.toStringAsFixed(1)} kg'),
                                if (_antropometri!.height != null)
                                  _buildSummaryRow(L10n.of().heightLabel,
                                      '${_antropometri!.height!.toStringAsFixed(1)} cm'),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // General Tips Card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.green.shade50,
                              Colors.white,
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lightbulb_outline,
                                    color: Colors.green.shade700, size: 28),
                                const SizedBox(width: 12),
                                Text(
                                  L10n.of().generalHealthTips,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (_loadingTips)
                              const Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(),
                              )
                            else if (_healthTips.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Text(
                                  L10n.of().completeAllAssessmentsToReceiveTips,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF14384F),
                                  ),
                                ),
                              )
                            else
                              ..._healthTips.map((tip) => _buildTipItem(
                                    tip.icon,
                                    tip.title,
                                    tip.description,
                                    tip.color,
                                  )),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Goal Setting Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            GoalSettingPage.routeName,
                            arguments: true,
                          );
                        },
                        icon: const Icon(Icons.flag_rounded),
                        label: const Text(
                          'SMART Goal',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.teal.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Return to Home Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                              context, HomePage.routeName);
                        },
                        icon: const Icon(Icons.home),
                        label: Text(
                          L10n.of().returnToHome,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
              if (_showCelebration)
                _CelebrationAnimation(controller: _celebrationController),
            ],
          ),
        ),
      ),
    );
  }

  String _getAssessmentScoreSafe(String kind, double maxScore) {
    try {
      final assessment = _assessments.firstWhere(
        (a) => a.assessment.kind == kind,
      );
      return '${assessment.assessment.score.toStringAsFixed(1)}/$maxScore';
    } catch (e) {
      return L10n.of().na;
    }
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: Color(0xFF14384F),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                height: 1.3,
                fontWeight: FontWeight.w800,
                color: Colors.blue.shade800,
              ),
              textAlign: TextAlign.end,
              maxLines: 5,
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade900,
        ),
      ),
    );
  }

  Widget _buildTipItem(
      IconData icon, String title, String description, Color color) {
    // Use darker variant for title
    final darkColor = Color.fromRGBO(
      (color.red * 0.7).round().clamp(0, 255),
      (color.green * 0.7).round().clamp(0, 255),
      (color.blue * 0.7).round().clamp(0, 255),
      1.0,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: darkColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF14384F),
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getHighFactors() {
    final factors = <String>[];
    final myMindScore = _getMyMindScore();

    // Risk: IADL score (lower score indicates impairment)
    try {
      final iadlAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'IADL',
      );
      final iadl = iadlAssessment.assessment.score.toInt();
      final iadlMax = iadlAssessment.assessment.maxScore.toInt();
      if (iadl < iadlMax) {
        final l10n = L10n.of();
        factors.add(
            '${l10n.iadlScore}: $iadl/$iadlMax (${l10n.riskOfFunctionalImpairment})');
      }
    } catch (e) {
      // Fallback to in-memory state
      if (TestState.iadlScore != null && TestState.iadlScore! < 16) {
        final l10n = L10n.of();
        factors.add(
            '${l10n.iadlScore}: ${TestState.iadlScore}/16 (${l10n.riskOfFunctionalImpairment})');
      }
    }

    // Risk: ADL score (lower score indicates impairment)
    try {
      final adlAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'ADL',
      );
      final adl = adlAssessment.assessment.score.toInt();
      final adlMax = adlAssessment.assessment.maxScore.toInt();
      if (adl < adlMax) {
        final l10n = L10n.of();
        factors.add(
            '${l10n.adlScore}: $adl/$adlMax (${l10n.riskOfFunctionalImpairment})');
      }
    } catch (e) {
      // Fallback to in-memory state
      if (TestState.adlScore != null && TestState.adlScore! < 6) {
        final l10n = L10n.of();
        factors.add(
            '${l10n.adlScore}: ${TestState.adlScore}/6 (${l10n.riskOfFunctionalImpairment})');
      }
    }

    // High risk: low diet score (below 5.5)
    if (myMindScore < 5.5) {
      final l10n = L10n.of();
      factors.add(
          '${l10n.lowMyMinddDietScore} (${myMindScore.toStringAsFixed(1)}/11.0)');
    }

    // High risk: abnormal BMI (Underweight < 22 or Overweight > 27)
    final bmi = _antropometri?.bmi ?? CollectedData.bmi;
    if (bmi != null && (bmi < 22 || bmi > 27)) {
      final bmiCategory = _getBMICategory(bmi);
      final l10n = L10n.of();
      factors.add(
          '${l10n.highBmi}: ${l10n.translateBMICategory(bmiCategory)} (${bmi.toStringAsFixed(1)})');
    }

    // High risk: high GDS score (depression)
    try {
      final gdsAssessment = _assessments.firstWhere(
        (a) => a.assessment.kind == 'GDS',
      );
      final gds = gdsAssessment.assessment.score.toInt();
      if (gds > 5) {
        final l10n = L10n.of();
        factors.add('${l10n.highDepressionScore} (${l10n.gdsTest}: $gds)');
      }
    } catch (e) {
      // Fallback to in-memory state
      if (TestState.gdsScore != null && TestState.gdsScore! > 5) {
        final l10n = L10n.of();
        factors.add(
            '${l10n.highDepressionScore} (${l10n.gdsTest}: ${TestState.gdsScore})');
      }
    }

    // High risk: Not Regular Social Activity
    final socialActivity =
        _lifestyle?.socialActivity ?? CollectedData.socialActivity;
    if (socialActivity == 'Not Regular') {
      factors.add(L10n.of().notRegularSocialActivity);
    }

    // High risk: Not Regular Physical Activity
    final physicalActivity =
        _lifestyle?.physicalActivity ?? CollectedData.physicalActivity;
    if (physicalActivity == 'Not Regular') {
      factors.add(L10n.of().notRegularPhysicalActivity);
    }

    // High risk: Hypertension
    final hypertension = _history?.hypertension ?? CollectedData.hypertension;
    if (hypertension == 'Yes') {
      factors.add(L10n.of().hypertension);
    }

    // High risk: Hyperlipidemia
    final hyperlipidemia =
        _history?.hyperlipidemia ?? CollectedData.hyperlipidemia;
    if (hyperlipidemia == 'Yes') {
      factors.add(L10n.of().hyperlipidemia);
    }

    // High risk: Diabetes
    final diabetes = _history?.diabetes ?? CollectedData.diabetes;
    if (diabetes == 'Yes') {
      factors.add(L10n.of().diabetes);
    }

    return factors;
  }
}

class _PercentageMeterWheel extends StatelessWidget {
  final double percentage; // 0-100
  final Color riskColor;
  final String riskLevelLabel; // Low, Moderate, High

  const _PercentageMeterWheel({
    required this.percentage,
    required this.riskColor,
    required this.riskLevelLabel,
  });

  @override
  Widget build(BuildContext context) {
    final double pct = percentage.clamp(0, 100);
    final Color bgArc = Colors.grey.shade200;

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(180.0, 280.0)
            : 280.0;
        return SizedBox(
      width: side,
      height: side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Gauge
          CustomPaint(
            size: Size(side, side),
            painter: _RadialGaugePainter(
              progress: pct / 100.0,
              color: riskColor,
              backgroundColor: bgArc,
            ),
          ),
          // Center content
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: riskColor, // Solid color for better contrast
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: riskColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  riskLevelLabel.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${pct.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: riskColor,
                  shadows: [
                    Shadow(
                      color: riskColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ),
        ],
      ),
    );
      },
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  final double progress; // 0.0 - 1.0
  final Color color;
  final Color backgroundColor;

  _RadialGaugePainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (size.width / 2) - 20;

    // Background arc with subtle gradient effect
    final Paint bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round
      ..color = backgroundColor;

    // Progress arc with simple solid color
    final Paint fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round
      ..color = color;

    // Draw background arc (full circle baseline)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,
      math.pi * 1.5,
      false,
      bg,
    );

    // Draw progress arc with simple solid color
    final double sweep = (math.pi * 1.5) * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi * 0.75,
      sweep,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _CelebrationAnimation extends StatelessWidget {
  final AnimationController controller;

  const _CelebrationAnimation({required this.controller});

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFFC107),
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
    ];

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final double t = Curves.easeOut.transform(controller.value);
          return Stack(
            children: List.generate(20, (i) {
              final double dx = (i % 10) / 10.0;
              final double dir = i.isEven ? -1.0 : 1.0;
              final double dy = t;
              final double sway = (1 - t) * 40.0 * dir;
              // Fade out more as it drops - opacity decreases with progress
              final double opacity = (1.0 - t).clamp(0.0, 1.0);
              return Positioned(
                left: MediaQuery.of(context).size.width * dx + sway,
                top: MediaQuery.of(context).size.height * 0.25 * dy,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.rotate(
                    angle: (i * 18 + t * 360) * 0.0174533,
                    child: Container(
                      width: 8 + (i % 3) * 3,
                      height: 8 + (i % 4) * 2,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
