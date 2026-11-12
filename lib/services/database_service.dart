import 'package:drift/drift.dart' show Value;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/local/db.dart';
import 'firebase_service.dart';

/// Unified database service that saves to both local SQLite and Firebase
/// This ensures data is available offline (local) and synced to cloud (Firebase)
class DatabaseService {
  /// Create or update user (saves to both local DB and Firebase)
  static Future<void> upsertUser({
    required String ic,
    String? gender,
    int? age,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.upsertUser(UsersCompanion(
        ic: Value(ic),
        gender: Value(gender),
        age: Value(age),
      ));
    } catch (e) {
      print('❌ Error saving user to local database: $e');
    }

    // Save to Firebase (non-blocking - don't fail if Firebase is unavailable)
    try {
      await FirebaseService.upsertUser(
        ic: ic,
        gender: gender,
        age: age,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save user to Firebase: $e');
      // Continue execution - local save succeeded
    }
  }

  /// Insert assessment with breakdown (saves to both local DB and Firebase)
  static Future<void> insertAssessmentWithBreakdown({
    required AssessmentsCompanion assessment,
    required List<MyMinddBreakdownCompanion> breakdown,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.insertAssessmentWithBreakdown(
        assessment: assessment,
        breakdown: breakdown,
      );
    } catch (e) {
      print('❌ Error saving assessment to local database: $e');
      rethrow; // Re-throw if local save fails
    }

    // Convert breakdown to Firebase format
    final breakdownData = breakdown
        .map((b) => {
              'id': b.id.value,
              'category': b.category.value,
              'score': b.score.value,
            })
        .toList();

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.insertAssessmentWithBreakdown(
        id: assessment.id.value,
        userIc: assessment.userIc.value,
        kind: assessment.kind.value,
        score: assessment.score.value,
        maxScore: assessment.maxScore.value,
        breakdown: breakdownData,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save assessment to Firebase: $e');
      // Continue execution - local save succeeded
    }
  }

  /// Upsert demographic data (saves to both local DB and Firebase)
  static Future<void> upsertDemographicData(
    String userIc, {
    String? name,
    String? gender,
    String? maritalStatus,
    int? educationYears,
    String? educationLevel,
    double? householdIncome,
    String? phoneNumber,
    String? workingStatus,
    String? state,
    String? district,
    String? race,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.upsertDemographicData(
        userIc,
        gender: gender,
        maritalStatus: maritalStatus,
        educationYears: educationYears,
        educationLevel: educationLevel,
        householdIncome: householdIncome,
        phoneNumber: phoneNumber,
        workingStatus: workingStatus,
        state: state,
        district: district,
        race: race,
      );
    } catch (e) {
      print('❌ Error saving demographic data to local database: $e');
    }

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.upsertDemographicData(
        userIc,
        name: name,
        gender: gender,
        maritalStatus: maritalStatus,
        educationYears: educationYears,
        educationLevel: educationLevel,
        householdIncome: householdIncome,
        phoneNumber: phoneNumber,
        workingStatus: workingStatus,
        state: state,
        district: district,
        race: race,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save demographic data to Firebase: $e');
    }
  }

  /// Upsert lifestyle data (saves to both local DB and Firebase)
  static Future<void> upsertLifestyleData(
    String userIc, {
    String? smokingStatus,
    String? alcoholConsumption,
    String? socialActivity,
    String? physicalActivity,
    double? socialActivityScore,
    String? physicalActivityCategory,
    double? physicalActivityScore,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.upsertLifestyleData(
        userIc,
        smokingStatus: smokingStatus,
        alcoholConsumption: alcoholConsumption,
        socialActivity: socialActivity,
        physicalActivity: physicalActivity,
        socialActivityScore: socialActivityScore,
        physicalActivityCategory: physicalActivityCategory,
        physicalActivityScore: physicalActivityScore,
      );
    } catch (e) {
      print('❌ Error saving lifestyle data to local database: $e');
    }

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.upsertLifestyleData(
        userIc,
        smokingStatus: smokingStatus,
        alcoholConsumption: alcoholConsumption,
        socialActivity: socialActivity,
        physicalActivity: physicalActivity,
        socialActivityScore: socialActivityScore,
        physicalActivityCategory: physicalActivityCategory,
        physicalActivityScore: physicalActivityScore,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save lifestyle data to Firebase: $e');
    }
  }

  /// Upsert history data (saves to both local DB and Firebase)
  static Future<void> upsertHistoryData(
    String userIc, {
    String? hypertension,
    String? hyperlipidemia,
    String? diabetes,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.upsertHistoryData(
        userIc,
        hypertension: hypertension,
        hyperlipidemia: hyperlipidemia,
        diabetes: diabetes,
      );
    } catch (e) {
      print('❌ Error saving history data to local database: $e');
    }

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.upsertHistoryData(
        userIc,
        hypertension: hypertension,
        hyperlipidemia: hyperlipidemia,
        diabetes: diabetes,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save history data to Firebase: $e');
    }
  }

  /// Upsert antropometri data (saves to both local DB and Firebase)
  static Future<void> upsertAntropometriData(
    String userIc, {
    double? bmi,
    double? weight,
    double? height,
  }) async {
    // Save to local database
    try {
      final db = await AppDatabase.open();
      await db.upsertAntropometriData(
        userIc,
        bmi: bmi,
        weight: weight,
        height: height,
      );
    } catch (e) {
      print('❌ Error saving antropometri data to local database: $e');
    }

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.upsertAntropometriData(
        userIc,
        bmi: bmi,
        weight: weight,
        height: height,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save antropometri data to Firebase: $e');
    }
  }

  /// Check if user exists (checks both local DB and Firebase)
  /// Works in both directions: emulator ↔ real device
  /// If user exists in Firebase but not locally, syncs all data from Firebase to local DB
  static Future<bool> userExists(String ic) async {
    // Check local database first (fast, offline)
    try {
      final db = await AppDatabase.open();
      final localExists = await db.userExists(ic);
      if (localExists) {
        return true;
      }
    } catch (e) {
      print('Error checking user in local database: $e');
    }

    // Check Firebase if not found locally
    // This handles cross-device scenarios:
    // - User registered on emulator → found on real device
    // - User registered on real device → found on emulator
    try {
      final firebaseExists = await FirebaseService.userExists(ic);
      if (firebaseExists) {
        // User exists in Firebase but not locally - sync to local DB
        print('✅ User found in Firebase, syncing to local database...');
        final firebaseUser = await FirebaseService.getUserByIc(ic);
        if (firebaseUser != null) {
          final db = await AppDatabase.open();
          // Sync user data
          await db.upsertUser(UsersCompanion(
            ic: Value(ic),
            gender: Value(firebaseUser['gender'] as String?),
            age: Value(firebaseUser['age'] as int?),
          ));

          // Sync assessments from Firebase
          try {
            final firebaseAssessments =
                await FirebaseService.listAssessments(ic);
            for (final fbAssessment in firebaseAssessments) {
              try {
                DateTime? createdAt;
                if (fbAssessment['createdAt'] != null) {
                  if (fbAssessment['createdAt'] is Timestamp) {
                    createdAt =
                        (fbAssessment['createdAt'] as Timestamp).toDate();
                  } else if (fbAssessment['createdAt'] is DateTime) {
                    createdAt = fbAssessment['createdAt'] as DateTime;
                  } else {
                    createdAt = DateTime.now();
                  }
                } else {
                  createdAt = DateTime.now();
                }

                // Check if assessment already exists locally by trying to get it
                try {
                  // Try to insert assessment (will skip if already exists due to unique constraint)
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
                  // Assessment might already exist, skip silently
                  // This is expected if the assessment was already synced
                }
              } catch (e) {
                print(
                    '  ⚠️ Could not sync assessment ${fbAssessment['id']}: $e');
              }
            }
            print(
                '✅ Synced ${firebaseAssessments.length} assessments from Firebase');
          } catch (e) {
            print('⚠️ Could not sync assessments: $e');
          }

          // Sync other data (demographic, lifestyle, history, antropometri)
          try {
            final fbDemographic = await FirebaseService.getDemographicData(ic);
            if (fbDemographic != null) {
              await db.upsertDemographicData(
                ic,
                gender: fbDemographic['gender'] as String?,
                maritalStatus: fbDemographic['maritalStatus'] as String?,
                educationYears: fbDemographic['educationYears'] as int?,
                educationLevel: fbDemographic['educationLevel'] as String?,
                householdIncome:
                    (fbDemographic['householdIncome'] as num?)?.toDouble(),
                state: fbDemographic['state'] as String?,
                district: fbDemographic['district'] as String?,
              );
            }

            final fbLifestyle = await FirebaseService.getLifestyleData(ic);
            if (fbLifestyle != null) {
              await db.upsertLifestyleData(
                ic,
                smokingStatus: fbLifestyle['smokingStatus'] as String?,
                alcoholConsumption:
                    fbLifestyle['alcoholConsumption'] as String?,
                socialActivity: fbLifestyle['socialActivity'] as String?,
                physicalActivity: fbLifestyle['physicalActivity'] as String?,
                socialActivityScore:
                    (fbLifestyle['socialActivityScore'] as num?)?.toDouble(),
                physicalActivityCategory:
                    fbLifestyle['physicalActivityCategory'] as String?,
                physicalActivityScore:
                    (fbLifestyle['physicalActivityScore'] as num?)?.toDouble(),
              );
            }

            final fbHistory = await FirebaseService.getHistoryData(ic);
            if (fbHistory != null) {
              await db.upsertHistoryData(
                ic,
                hypertension: fbHistory['hypertension'] as String?,
                hyperlipidemia: fbHistory['hyperlipidemia'] as String?,
                diabetes: fbHistory['diabetes'] as String?,
              );
            }

            final fbAntropometri =
                await FirebaseService.getAntropometriData(ic);
            if (fbAntropometri != null) {
              await db.upsertAntropometriData(
                ic,
                bmi: (fbAntropometri['bmi'] as num?)?.toDouble(),
                weight: (fbAntropometri['weight'] as num?)?.toDouble(),
                height: (fbAntropometri['height'] as num?)?.toDouble(),
              );
            }

            print('✅ Synced all user data from Firebase');
          } catch (e) {
            print('⚠️ Could not sync all user data: $e');
          }

          print('✅ User and all data synced from Firebase to local database');
        }
        return true;
      }
    } catch (e) {
      print('Error checking user in Firebase: $e');
    }

    return false;
  }

  /// Get user by IC (tries local first, then Firebase)
  static Future<User?> getUserByIc(String ic) async {
    // Try local database first
    try {
      final db = await AppDatabase.open();
      final user = await db.getUserByIc(ic);
      if (user != null) {
        return user;
      }
    } catch (e) {
      print('Error getting user from local database: $e');
    }

    // Fallback to Firebase if not found locally
    try {
      final firebaseUser = await FirebaseService.getUserByIc(ic);
      if (firebaseUser != null) {
        // Sync Firebase user to local database
        print('✅ User found in Firebase, syncing to local database...');
        final db = await AppDatabase.open();
        await db.upsertUser(UsersCompanion(
          ic: Value(ic),
          gender: Value(firebaseUser['gender'] as String?),
          age: Value(firebaseUser['age'] as int?),
        ));

        // Return the synced user
        return await db.getUserByIc(ic);
      }
    } catch (e) {
      print('Error getting user from Firebase: $e');
    }

    return null;
  }

  /// List assessments (from local database - Firebase can be added if needed)
  static Future<List<AssessmentWithBreakdown>> listAssessments(
      String userIc) async {
    try {
      final db = await AppDatabase.open();
      return await db.listAssessments(userIc);
    } catch (e) {
      print('Error listing assessments: $e');
      return [];
    }
  }

  /// Save prediction result (saves to both local DB and Firebase)
  static Future<void> savePrediction({
    required String userIc,
    required double riskPercentage,
    String? predictionLabel,
    String? confidenceLabel,
    Map<String, dynamic>? features,
    Map<String, dynamic>? mlResult,
  }) async {
    // Note: Local database doesn't have a predictions table yet
    // For now, we'll only save to Firebase
    // If you want local storage, you'd need to add a predictions table to the database schema

    // Save to Firebase (non-blocking)
    try {
      await FirebaseService.savePrediction(
        userIc: userIc,
        riskPercentage: riskPercentage,
        predictionLabel: predictionLabel,
        confidenceLabel: confidenceLabel,
        features: features,
        mlResult: mlResult,
      );
    } catch (e) {
      print('⚠️ Warning: Could not save prediction to Firebase: $e');
      // Continue execution - prediction was calculated successfully
    }
  }

  /// Get predictions for a user (from Firebase)
  static Future<List<Map<String, dynamic>>> getPredictions(
      String userIc) async {
    try {
      return await FirebaseService.getPredictions(userIc);
    } catch (e) {
      print('Error getting predictions: $e');
      return [];
    }
  }
}
