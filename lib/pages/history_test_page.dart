import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart' show Value;
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart';

class HistoryTestPage extends StatefulWidget {
  static const String routeName = '/history_test';

  const HistoryTestPage({super.key});

  @override
  State<HistoryTestPage> createState() => _HistoryTestPageState();
}

class _HistoryTestPageState extends State<HistoryTestPage> {
  DemographicDataData? _demographic;
  LifestyleDataData? _lifestyle;
  HistoryDataData? _history;
  AntropometriDataData? _antropometri;
  List<AssessmentWithBreakdown> _assessments = [];
  List<Map<String, dynamic>> _predictions =
      []; // Saved predictions from Firebase
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (ProgressState.icNumber == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final db = await AppDatabase.open();
      final ic = ProgressState.icNumber!;

      print('═══════════════════════════════════════');
      print('🔍 Loading data for IC: $ic');

      // Load from local database first
      _demographic = await db.getDemographicData(ic);
      _lifestyle = await db.getLifestyleData(ic);
      _history = await db.getHistoryData(ic);
      _antropometri = await db.getAntropometriData(ic);
      _assessments = await db.listAssessments(ic);

      print('📊 Loaded ${_assessments.length} assessments from local database');

      // Try to load from Firebase and merge/sync
      try {
        // Load assessments from Firebase
        final firebaseAssessments = await FirebaseService.listAssessments(ic);
        print(
            '📊 Loaded ${firebaseAssessments.length} assessments from Firebase');

        // Merge Firebase assessments with local ones - save missing ones to local DB
        final existingIds = _assessments.map((a) => a.assessment.id).toSet();

        for (final fbAssessment in firebaseAssessments) {
          if (!existingIds.contains(fbAssessment['id'])) {
            print(
                '  Found new assessment from Firebase: ${fbAssessment['kind']} - saving to local DB');
            try {
              // Convert Firebase timestamp to DateTime
              DateTime? createdAt;
              if (fbAssessment['createdAt'] != null) {
                if (fbAssessment['createdAt'] is Timestamp) {
                  createdAt = (fbAssessment['createdAt'] as Timestamp).toDate();
                } else if (fbAssessment['createdAt'] is DateTime) {
                  createdAt = fbAssessment['createdAt'] as DateTime;
                } else {
                  createdAt = DateTime.now();
                }
              } else {
                createdAt = DateTime.now();
              }

              // Save Firebase assessment to local database
              await db.insertAssessmentWithBreakdown(
                assessment: AssessmentsCompanion.insert(
                  id: fbAssessment['id'] as String,
                  userIc: fbAssessment['userIc'] as String,
                  kind: fbAssessment['kind'] as String,
                  score: (fbAssessment['score'] as num).toDouble(),
                  maxScore: (fbAssessment['maxScore'] as num).toDouble(),
                  createdAt: Value(createdAt),
                ),
                breakdown: (fbAssessment['breakdown'] as List<dynamic>?)
                        ?.map((b) => MyMinddBreakdownCompanion.insert(
                              id: b['id'] as String? ??
                                  '${fbAssessment['id']}_${b['category']}',
                              assessmentId: fbAssessment['id'] as String,
                              category: b['category'] as String,
                              score: (b['score'] as num).toDouble(),
                            ))
                        .toList() ??
                    [],
              );
            } catch (e) {
              print('  ⚠️ Could not save Firebase assessment to local DB: $e');
            }
          }
        }

        // Reload assessments after syncing from Firebase
        _assessments = await db.listAssessments(ic);
        print('📊 After sync: ${_assessments.length} total assessments');

        // Load saved predictions from Firebase
        try {
          _predictions = await DatabaseService.getPredictions(ic);
          print('📊 Loaded ${_predictions.length} predictions from Firebase');
          for (var i = 0; i < _predictions.length; i++) {
            final pred = _predictions[i];
            final predDate = pred['createdAt'];
            DateTime? predDateTime;
            if (predDate is Timestamp) {
              predDateTime = predDate.toDate();
            } else if (predDate is DateTime) {
              predDateTime = predDate;
            }
            print(
                '   Prediction ${i + 1}: Date=${predDateTime?.toString()}, Risk=${pred['riskPercentage']}%, Label=${pred['predictionLabel']}');
          }
        } catch (e) {
          print('⚠️ Could not load predictions from Firebase: $e');
        }

        // ALWAYS sync from Firebase to get latest data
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

      for (int i = 0; i < _assessments.length; i++) {
        final a = _assessments[i].assessment;
        print(
            '  Assessment ${i + 1}: ${a.kind} - Score: ${a.score}/${a.maxScore} - Date: ${a.createdAt}');
      }
      print('═══════════════════════════════════════');

      setState(() => _loading = false);
    } catch (e) {
      print('Error loading history data: $e');
      setState(() => _loading = false);
    }
  }

  // Get unique assessments - only the most recent one of each kind
  // This deduplicates to show only one entry per test type
  List<AssessmentWithBreakdown> _getUniqueAssessments(
      List<AssessmentWithBreakdown> assessments) {
    // Group by kind
    final Map<String, List<AssessmentWithBreakdown>> assessmentsByKind = {};

    for (final assessmentWithBreakdown in assessments) {
      final kind = assessmentWithBreakdown.assessment.kind;
      assessmentsByKind.putIfAbsent(kind, () => []);
      assessmentsByKind[kind]!.add(assessmentWithBreakdown);
    }

    // Return only the most recent assessment of each kind
    final result = <AssessmentWithBreakdown>[];
    for (final kind in ['GDS', 'IADL', 'ADL', 'MYMINDD']) {
      if (assessmentsByKind.containsKey(kind)) {
        final sorted = assessmentsByKind[kind]!
          ..sort((a, b) =>
              b.assessment.createdAt.compareTo(a.assessment.createdAt));
        // Only add the most recent one (first after sorting)
        if (sorted.isNotEmpty) {
          result.add(sorted.first);
        }
      }
    }

    return result;
  }

  // Calculate MCI risk percentage for an assessment set
  // First tries to use saved prediction from Firebase if available, otherwise calculates
  double _calculateMciRiskPercentage(
      List<AssessmentWithBreakdown> assessments,
      DemographicDataData? demographic,
      LifestyleDataData? lifestyle,
      HistoryDataData? history,
      DateTime? assessmentDate) {
    // Try to find a saved prediction for this assessment date/time
    // FIXED: Use strict 10-minute window to ensure each session matches only its own prediction
    if (assessmentDate != null && _predictions.isNotEmpty) {
      Map<String, dynamic>? bestMatch;
      DateTime? bestMatchDate;
      Duration? smallestTimeDiff;

      // Define a strict time window: prediction must be within 10 minutes AFTER the assessment
      // This ensures each session only matches the prediction created immediately after it
      const maxTimeWindowMinutes = 10;

      for (final prediction in _predictions) {
        final predDate = prediction['createdAt'];
        if (predDate != null) {
          DateTime? predDateTime;
          if (predDate is Timestamp) {
            predDateTime = predDate.toDate();
          } else if (predDate is DateTime) {
            predDateTime = predDate;
          }

          if (predDateTime != null) {
            // Check if prediction was created AFTER the assessment but within the time window
            final timeDiff = predDateTime.difference(assessmentDate);

            // Only match if: (1) prediction is after assessment AND (2) within 10 minutes
            if (timeDiff.inMinutes >= 0 &&
                timeDiff.inMinutes <= maxTimeWindowMinutes) {
              // Pick the closest prediction within the window
              if (bestMatch == null || timeDiff < smallestTimeDiff!) {
                bestMatch = prediction;
                bestMatchDate = predDateTime;
                smallestTimeDiff = timeDiff;
              }
            }
          }
        }
      }

      // Use the best matching prediction if found within the strict window
      if (bestMatch != null) {
        final savedRisk = bestMatch['riskPercentage'];
        if (savedRisk != null) {
          final riskValue = (savedRisk as num).toDouble().clamp(0.0, 100.0);
          print(
              '✅ Using saved prediction risk from Firebase: $riskValue% (assessment: ${assessmentDate.toString()}, prediction: ${bestMatchDate.toString()}, diff: ${smallestTimeDiff!.inMinutes} minutes)');
          return riskValue;
        }
      } else {
        print(
            '⚠️ No matching prediction found within 10-minute window for session: ${assessmentDate.toString()}');
        print('   Available predictions: ${_predictions.length}');
        for (var i = 0; i < _predictions.length && i < 3; i++) {
          final pred = _predictions[i];
          final predDate = pred['createdAt'];
          if (predDate != null) {
            DateTime? predDateTime;
            if (predDate is Timestamp) {
              predDateTime = predDate.toDate();
            } else if (predDate is DateTime) {
              predDateTime = predDate;
            }
            print(
                '   Prediction ${i + 1}: ${predDateTime?.toString()}, risk: ${pred['riskPercentage']}%');
          }
        }
      }
    }

    // If no saved prediction found, calculate it
    // Get assessment scores
    int gds = 0;
    int iadl = 0;
    int adl = 0;
    double myMindScore = 0.0;

    for (final assessment in assessments) {
      switch (assessment.assessment.kind) {
        case 'GDS':
          gds = assessment.assessment.score.toInt();
          break;
        case 'IADL':
          iadl = assessment.assessment.score.toInt();
          break;
        case 'ADL':
          adl = assessment.assessment.score.toInt();
          break;
        case 'MYMINDD':
          myMindScore = assessment.assessment.score;
          break;
      }
    }

    // Calculate cognitive score (estimated MMSE)
    int estimatedMMSE = 30;
    estimatedMMSE -= gds;
    estimatedMMSE -= (16 - iadl);
    estimatedMMSE -= (6 - adl);
    estimatedMMSE = estimatedMMSE.clamp(0, 30);

    // Calculate health risk score
    int healthRisk = 0;
    if (history?.hypertension == 'Yes') healthRisk++;
    if (history?.hyperlipidemia == 'Yes') healthRisk++;
    if (history?.diabetes == 'Yes') healthRisk++;
    if (lifestyle?.smokingStatus == 'Smoker') healthRisk++;
    if (lifestyle?.alcoholConsumption == 'Yes') healthRisk++;

    // Calculate risk percentage (similar to prediction page)
    double risk = 30.0; // Base risk
    risk += (30 - estimatedMMSE) * 1.5;
    risk += healthRisk * 5.0;
    risk += (11 - myMindScore) * 2.0;

    return risk.clamp(0.0, 100.0);
  }

  // Get risk color - matches prediction page thresholds
  // High (>= 65%) = Red, Moderate (35-64%) = Orange, Low (< 35%) = Green
  Color _getRiskColor(double percentage) {
    if (percentage >= 65) return Colors.red;
    if (percentage >= 35) return Colors.orange;
    return Colors.green;
  }

  // Get risk label - matches prediction page thresholds
  // High (>= 65%), Moderate (35-64%), Low (< 35%)
  String _getRiskLabel(double percentage) {
    final l10n = L10n.of();
    if (percentage >= 65) return l10n.highMciRisk;
    if (percentage >= 35) return l10n.moderateMciRisk;
    return l10n.lowMciRisk;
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

  // Build detail row for dialog
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87),
              textAlign: TextAlign.end,
              maxLines: 5,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }

  // Build test session buttons - group assessments by date/time (same session)
  // Each button represents a WHOLE TEST SESSION with all assessments
  List<Widget> _buildAssessmentButtons() {
    if (_assessments.isEmpty) return [];

    // Sort all assessments by date/time first
    final sortedAssessments = List<AssessmentWithBreakdown>.from(_assessments)
      ..sort(
          (a, b) => a.assessment.createdAt.compareTo(b.assessment.createdAt));

    // Group assessments by date and time window (tests within 15 minutes are same session)
    // This ensures each complete test flow (GDS, IADL, ADL, MYMINDD) is a separate session
    final List<List<AssessmentWithBreakdown>> sessions = [];
    const sessionTimeWindow =
        Duration(minutes: 15); // Reduced to 15 minutes to separate test flows

    for (final assessment in sortedAssessments) {
      final assessmentTime = assessment.assessment.createdAt;

      // Check if this assessment belongs to an existing session
      bool addedToSession = false;
      for (var session in sessions) {
        if (session.isEmpty) continue;

        // Check all assessments in the session, not just the last one
        for (var existingAssessment in session) {
          final existingTime = existingAssessment.assessment.createdAt;
          final timeDifference = assessmentTime.difference(existingTime);

          // If within time window and same day, add to this session
          if (timeDifference.abs() <= sessionTimeWindow &&
              assessmentTime.year == existingTime.year &&
              assessmentTime.month == existingTime.month &&
              assessmentTime.day == existingTime.day) {
            session.add(assessment);
            addedToSession = true;
            break;
          }
        }
        if (addedToSession) break;
      }

      // If not added to any session, create a new one
      if (!addedToSession) {
        sessions.add([assessment]);
      }
    }

    // Sort sessions by date (most recent first)
    sessions.sort((a, b) {
      if (a.isEmpty || b.isEmpty) return 0;
      return b.first.assessment.createdAt
          .compareTo(a.first.assessment.createdAt);
    });

    // Sort assessments within each session by time
    for (var session in sessions) {
      session.sort(
          (a, b) => a.assessment.createdAt.compareTo(b.assessment.createdAt));
    }

    // Debug: Print session information
    print('═══════════════════════════════════════');
    print('📊 Total Assessments: ${_assessments.length}');
    print('📋 Total Sessions: ${sessions.length}');
    for (int i = 0; i < sessions.length; i++) {
      final session = sessions[i];
      if (session.isNotEmpty) {
        final first = session.first.assessment;
        final last = session.last.assessment;
        print(
            '  Session ${i + 1}: ${first.createdAt} - ${last.createdAt} (${session.length} assessments)');
        print('    Tests: ${session.map((a) => a.assessment.kind).join(", ")}');
      }
    }
    print('═══════════════════════════════════════');

    return sessions.asMap().entries.map((entry) {
      final sessionIndex = entry.key;
      final assessmentsInSession = entry.value;
      final firstAssessment = assessmentsInSession.first.assessment;
      final date = firstAssessment.createdAt;

      // Get the latest assessment date in the session (most likely when prediction was made)
      final latestAssessmentDate = assessmentsInSession
          .map((a) => a.assessment.createdAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);

      // Calculate MCI risk for this entire session (all assessments together)
      // Use latest assessment date to find matching prediction
      final riskPercentage = _calculateMciRiskPercentage(
        assessmentsInSession,
        _demographic,
        _lifestyle,
        _history,
        latestAssessmentDate, // Use latest assessment date to find matching prediction
      );
      final riskColor = _getRiskColor(riskPercentage);
      final riskLabel = _getRiskLabel(riskPercentage);

      // Format date
      final dateStr = '${date.day}/${date.month}/${date.year}';

      // Count how many unique tests in this session (deduplicated)
      final uniqueTests = _getUniqueAssessments(assessmentsInSession);
      final testCount = uniqueTests.length;
      final testTypes = uniqueTests.map((a) => a.assessment.kind).join(', ');

      // Calculate test number (1 = most recent, 2 = second most recent, etc.)
      final testNumber = sessions.length - sessionIndex;

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              // Show ALL assessments from this session in the popup
              _showAssessmentDetails(context, assessmentsInSession, date,
                  riskPercentage, riskLabel, riskColor);
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    riskColor.withOpacity(0.15),
                    riskColor.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: riskColor.withOpacity(0.4),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: riskColor.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Test number badge
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade700,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '#$testNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 70,
                      maxWidth: 100,
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: riskColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${riskPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          riskLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${L10n.of().testSession} - $dateStr',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  letterSpacing: 0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.assessment,
                              size: 14,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '$testCount ${testCount > 1 ? L10n.of().tests : L10n.of().test}: $testTypes',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: riskColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: riskColor,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${L10n.of().mciRiskLabel}: $riskLabel (${riskPercentage.toStringAsFixed(1)}%)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: riskColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  // Show assessment details dialog - shows ALL assessments from the session
  void _showAssessmentDetails(
      BuildContext context,
      List<AssessmentWithBreakdown> assessments,
      DateTime date,
      double riskPercentage,
      String riskLabel,
      Color riskColor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.assessment, color: riskColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                L10n.of().assessmentDetails,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Session header
              Text(
                L10n.of().testSessionDetails,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 8),
              Text(
                '${L10n.of().dateLabel}: ${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 16),

              // MCI Risk for entire session
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: riskColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: riskColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${L10n.of().mciRiskLabel}:',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87),
                    ),
                    Flexible(
                      child: Text(
                        '$riskLabel (${riskPercentage.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ],
                ),
              ),

              // Show ALL assessments from this session (deduplicate - show each test type only once)
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Text(
                L10n.of().assessmentScores,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 12),
              // Deduplicate assessments - keep only latest of each kind
              ..._getUniqueAssessments(assessments).map((assessment) {
                final kind = assessment.assessment.kind;
                final score = assessment.assessment.score;
                // Force IADL maxScore to 16.0 for display
                final displayMaxScore =
                    (kind == 'IADL') ? 16.0 : assessment.assessment.maxScore;

                // Get test name and color
                String testName;
                Color testColor;
                IconData testIcon;

                final l10n = L10n.of();
                switch (kind) {
                  case 'GDS':
                    testName = l10n.gdsTest;
                    testColor = Colors.green;
                    testIcon = Icons.psychology;
                    break;
                  case 'IADL':
                    testName = l10n.iadlTest;
                    testColor = Colors.blue;
                    testIcon = Icons.handyman;
                    break;
                  case 'ADL':
                    testName = l10n.adlTest;
                    testColor = Colors.orange;
                    testIcon = Icons.accessibility_new;
                    break;
                  case 'MYMINDD':
                    testName = l10n.myMinddDiet;
                    testColor = Colors.purple;
                    testIcon = Icons.restaurant;
                    break;
                  default:
                    testName = kind;
                    testColor = Colors.grey;
                    testIcon = Icons.assessment;
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: testColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: testColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(testIcon, color: testColor, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          testName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        '${score.toStringAsFixed(1)} / ${displayMaxScore.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Show ALL information: Demographic, Lifestyle, History, Antropometri
              if (_demographic != null ||
                  _lifestyle != null ||
                  _history != null ||
                  _antropometri != null) ...[
                const SizedBox(height: 24),
                const Divider(),
              ],

              // Demographic Information
              if (_demographic != null) ...[
                const SizedBox(height: 16),
                Text(
                  L10n.of().demographicInfo,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 12),
                if (_demographic!.gender != null)
                  _buildDetailRow(L10n.of().genderLabel,
                      L10n.of().translateGender(_demographic!.gender)),
                if (_demographic!.race != null)
                  _buildDetailRow(L10n.of().raceLabel, _demographic!.race!),
                if (_demographic!.phoneNumber != null)
                  _buildDetailRow(
                      L10n.of().phoneNumberLabel, _demographic!.phoneNumber!),
                if (_demographic!.workingStatus != null)
                  _buildDetailRow(
                      L10n.of().workingStatusLabel,
                      L10n.of()
                          .translateWorkingStatus(_demographic!.workingStatus)),
                if (_demographic!.maritalStatus != null)
                  _buildDetailRow(
                      L10n.of().maritalStatusLabel,
                      L10n.of()
                          .translateMaritalStatus(_demographic!.maritalStatus)),
                if (_demographic!.educationLevel != null)
                  _buildDetailRow(
                      L10n.of().educationLabel,
                      L10n.of().translateEducationLevel(
                          _demographic!.educationLevel)),
                if (_demographic!.educationYears != null)
                  _buildDetailRow(L10n.of().educationYearsLabel,
                      '${_demographic!.educationYears}'),
                if (_demographic!.state != null)
                  _buildDetailRow(L10n.of().stateLabel, _demographic!.state!),
                if (_demographic!.district != null)
                  _buildDetailRow(
                      L10n.of().districtLabel, _demographic!.district!),
                if (_demographic!.householdIncome != null)
                  _buildDetailRow(L10n.of().householdIncomeLabel,
                      'RM ${_demographic!.householdIncome!.toStringAsFixed(0)}'),
              ],

              // Lifestyle Information
              if (_lifestyle != null) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  L10n.of().lifestyleInformation,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 12),
                if (_lifestyle!.smokingStatus != null)
                  _buildDetailRow(
                      L10n.of().smokingStatusLabel,
                      L10n.of()
                          .translateSmokingStatus(_lifestyle!.smokingStatus)),
                if (_lifestyle!.alcoholConsumption != null)
                  _buildDetailRow(
                      L10n.of().alcoholConsumptionLabel,
                      L10n.of().translateAlcoholConsumption(
                          _lifestyle!.alcoholConsumption)),
                if (_lifestyle!.physicalActivity != null)
                  _buildDetailRow(
                      L10n.of().physicalActivityLabel,
                      L10n.of().translateActivityLevel(
                          _lifestyle!.physicalActivity)),
                if (_lifestyle!.socialActivity != null)
                  _buildDetailRow(
                      L10n.of().socialActivityLabel,
                      L10n.of()
                          .translateActivityLevel(_lifestyle!.socialActivity)),
              ],

              // Health History
              if (_history != null) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  L10n.of().healthHistory,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 12),
                if (_history!.hypertension != null)
                  _buildDetailRow(
                      L10n.of().hypertensionLabel,
                      L10n.of()
                          .translateHealthCondition(_history!.hypertension)),
                if (_history!.hyperlipidemia != null)
                  _buildDetailRow(
                      L10n.of().hyperlipidemiaLabel,
                      L10n.of()
                          .translateHealthCondition(_history!.hyperlipidemia)),
                if (_history!.diabetes != null)
                  _buildDetailRow(L10n.of().diabetesLabel,
                      L10n.of().translateHealthCondition(_history!.diabetes)),
              ],

              // Physical Measurements
              if (_antropometri != null) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  L10n.of().physicalMeasurements,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 12),
                if (_antropometri!.bmi != null)
                  _buildDetailRow(L10n.of().bmiLabel,
                      '${_antropometri!.bmi!.toStringAsFixed(2)} (${L10n.of().translateBMICategory(_getBMICategory(_antropometri!.bmi!))})'),
                if (_antropometri!.weight != null)
                  _buildDetailRow(L10n.of().weightLabel,
                      '${_antropometri!.weight!.toStringAsFixed(1)} kg'),
                if (_antropometri!.height != null)
                  _buildDetailRow(L10n.of().heightLabel,
                      '${_antropometri!.height!.toStringAsFixed(1)} cm'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(L10n.of().close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          L10n.of().yourTestHistory,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.black87,
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title at the top with beautiful styling
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green.shade400, Colors.teal.shade600],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.trending_up,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            L10n.of().yourTestProgress,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            L10n.of().trackYourAssessmentHistory,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Assessment Data Display
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_assessments.isEmpty &&
                  _demographic == null &&
                  _lifestyle == null &&
                  _history == null &&
                  _antropometri == null)
                // Empty State
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.history,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        L10n.of().noHistoryYet,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        L10n.of().completeFirstAssessmentMessage,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                // Data Display - ONLY Assessment Buttons (no demographic/lifestyle/history sections)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Assessment History Buttons with MCI Risk - Single Column List
                    if (_assessments.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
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
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.assessment_outlined,
                                    color: Colors.green.shade700,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  L10n.of().assessmentHistory,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Show ALL tests as buttons in single column (no deduplication)
                            ..._buildAssessmentButtons(),
                          ],
                        ),
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.assessment_outlined,
                                  size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              Text(
                                L10n.of().noAssessmentsYet,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
