import 'package:cloud_firestore/cloud_firestore.dart';

// Note: After running 'flutter pub get', these imports will resolve

/// Firebase service to sync data to Firestore
/// This service mirrors the local database operations and saves to Firebase
class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection names
  static const String _usersCollection = 'users';
  static const String _assessmentsCollection = 'assessments';
  static const String _breakdownCollection = 'mymindd_breakdown';
  static const String _demographicCollection = 'demographic_data';
  static const String _lifestyleCollection = 'lifestyle_data';
  static const String _historyCollection = 'history_data';
  static const String _antropometriCollection = 'antropometri_data';
  static const String _predictionsCollection = 'predictions';

  /// Check if user exists in Firebase
  static Future<bool> userExists(String ic) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(ic).get();
      return doc.exists;
    } catch (e) {
      print('Error checking user existence in Firebase: $e');
      return false;
    }
  }

  /// Get user by IC number
  static Future<Map<String, dynamic>?> getUserByIc(String ic) async {
    try {
      final doc = await _firestore.collection(_usersCollection).doc(ic).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting user from Firebase: $e');
      return null;
    }
  }

  /// Create or update user
  static Future<void> upsertUser({
    required String ic,
    String? gender,
    int? age,
  }) async {
    try {
      await _firestore.collection(_usersCollection).doc(ic).set({
        'ic': ic,
        'gender': gender,
        'age': age,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ User saved to Firebase: $ic');
    } catch (e) {
      print('❌ Error saving user to Firebase: $e');
      rethrow;
    }
  }

  /// Insert assessment with breakdown
  static Future<void> insertAssessmentWithBreakdown({
    required String id,
    required String userIc,
    required String kind,
    required double score,
    required double maxScore,
    List<Map<String, dynamic>> breakdown = const [],
  }) async {
    try {
      // Save assessment
      await _firestore.collection(_assessmentsCollection).doc(id).set({
        'id': id,
        'userIc': userIc,
        'kind': kind,
        'score': score,
        'maxScore': maxScore,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Save breakdown items
      if (breakdown.isNotEmpty) {
        final batch = _firestore.batch();
        for (final item in breakdown) {
          final breakdownId =
              item['id'] as String? ?? '${id}_${item['category']}';
          final breakdownRef =
              _firestore.collection(_breakdownCollection).doc(breakdownId);
          batch.set(breakdownRef, {
            'id': breakdownId,
            'assessmentId': id,
            'category': item['category'],
            'score': item['score'],
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        await batch.commit();
      }
      print('✅ Assessment saved to Firebase: $id');
    } catch (e) {
      print('❌ Error saving assessment to Firebase: $e');
      rethrow;
    }
  }

  /// List assessments for a user
  static Future<List<Map<String, dynamic>>> listAssessments(
      String userIc) async {
    try {
      // Query without orderBy first to avoid index requirement
      // We'll sort in memory instead
      final querySnapshot = await _firestore
          .collection(_assessmentsCollection)
          .where('userIc', isEqualTo: userIc)
          .get();

      final assessments = <Map<String, dynamic>>[];
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        // Get breakdown for this assessment
        final breakdownSnapshot = await _firestore
            .collection(_breakdownCollection)
            .where('assessmentId', isEqualTo: doc.id)
            .get();

        data['breakdown'] =
            breakdownSnapshot.docs.map((d) => d.data()).toList();

        assessments.add(data);
      }

      // Sort by createdAt in memory (descending - most recent first)
      assessments.sort((a, b) {
        DateTime? dateA;
        DateTime? dateB;

        if (a['createdAt'] is Timestamp) {
          dateA = (a['createdAt'] as Timestamp).toDate();
        } else if (a['createdAt'] is DateTime) {
          dateA = a['createdAt'] as DateTime;
        }

        if (b['createdAt'] is Timestamp) {
          dateB = (b['createdAt'] as Timestamp).toDate();
        } else if (b['createdAt'] is DateTime) {
          dateB = b['createdAt'] as DateTime;
        }

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA); // Descending order
      });

      return assessments;
    } catch (e) {
      print('❌ Error listing assessments from Firebase: $e');
      // If the error is about index, provide helpful message
      if (e.toString().contains('index')) {
        print(
            '💡 Tip: If you see an index error, you can create the index in Firebase Console');
        print(
            '   Or the query has been modified to work without an index (sorting in memory)');
      }
      return [];
    }
  }

  /// Upsert demographic data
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
    try {
      await _firestore.collection(_demographicCollection).doc(userIc).set({
        'userIc': userIc,
        'name': name,
        'gender': gender,
        'maritalStatus': maritalStatus,
        'educationYears': educationYears,
        'educationLevel': educationLevel,
        'householdIncome': householdIncome,
        'phoneNumber': phoneNumber,
        'workingStatus': workingStatus,
        'state': state,
        'district': district,
        'race': race,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ Demographic data saved to Firebase: $userIc');
    } catch (e) {
      print('❌ Error saving demographic data to Firebase: $e');
      rethrow;
    }
  }

  /// Get demographic data
  static Future<Map<String, dynamic>?> getDemographicData(String userIc) async {
    try {
      final doc =
          await _firestore.collection(_demographicCollection).doc(userIc).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting demographic data from Firebase: $e');
      return null;
    }
  }

  /// Upsert lifestyle data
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
    try {
      await _firestore.collection(_lifestyleCollection).doc(userIc).set({
        'userIc': userIc,
        'smokingStatus': smokingStatus,
        'alcoholConsumption': alcoholConsumption,
        'socialActivity': socialActivity,
        'physicalActivity': physicalActivity,
        'socialActivityScore': socialActivityScore,
        'physicalActivityCategory': physicalActivityCategory,
        'physicalActivityScore': physicalActivityScore,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ Lifestyle data saved to Firebase: $userIc');
    } catch (e) {
      print('❌ Error saving lifestyle data to Firebase: $e');
      rethrow;
    }
  }

  /// Get lifestyle data
  static Future<Map<String, dynamic>?> getLifestyleData(String userIc) async {
    try {
      final doc =
          await _firestore.collection(_lifestyleCollection).doc(userIc).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting lifestyle data from Firebase: $e');
      return null;
    }
  }

  /// Upsert history data
  static Future<void> upsertHistoryData(
    String userIc, {
    String? hypertension,
    String? hyperlipidemia,
    String? diabetes,
  }) async {
    try {
      await _firestore.collection(_historyCollection).doc(userIc).set({
        'userIc': userIc,
        'hypertension': hypertension,
        'hyperlipidemia': hyperlipidemia,
        'diabetes': diabetes,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ History data saved to Firebase: $userIc');
    } catch (e) {
      print('❌ Error saving history data to Firebase: $e');
      rethrow;
    }
  }

  /// Get history data
  static Future<Map<String, dynamic>?> getHistoryData(String userIc) async {
    try {
      final doc =
          await _firestore.collection(_historyCollection).doc(userIc).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting history data from Firebase: $e');
      return null;
    }
  }

  /// Upsert antropometri data
  static Future<void> upsertAntropometriData(
    String userIc, {
    double? bmi,
    double? weight,
    double? height,
  }) async {
    try {
      await _firestore.collection(_antropometriCollection).doc(userIc).set({
        'userIc': userIc,
        'bmi': bmi,
        'weight': weight,
        'height': height,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      print('✅ Antropometri data saved to Firebase: $userIc');
    } catch (e) {
      print('❌ Error saving antropometri data to Firebase: $e');
      rethrow;
    }
  }

  /// Get antropometri data
  static Future<Map<String, dynamic>?> getAntropometriData(
      String userIc) async {
    try {
      final doc = await _firestore
          .collection(_antropometriCollection)
          .doc(userIc)
          .get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('❌ Error getting antropometri data from Firebase: $e');
      return null;
    }
  }

  /// Save prediction result to Firebase
  static Future<void> savePrediction({
    required String userIc,
    required double riskPercentage,
    String? predictionLabel,
    String? confidenceLabel,
    Map<String, dynamic>? features,
    Map<String, dynamic>? mlResult,
  }) async {
    try {
      final predictionId = '${userIc}_${DateTime.now().millisecondsSinceEpoch}';
      await _firestore
          .collection(_predictionsCollection)
          .doc(predictionId)
          .set({
        'id': predictionId,
        'userIc': userIc,
        'riskPercentage': riskPercentage,
        'predictionLabel': predictionLabel,
        'confidenceLabel': confidenceLabel,
        'features': features,
        'mlResult': mlResult,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Prediction saved to Firebase: $predictionId');
    } catch (e) {
      print('❌ Error saving prediction to Firebase: $e');
      rethrow;
    }
  }

  /// Get predictions for a user
  static Future<List<Map<String, dynamic>>> getPredictions(
      String userIc) async {
    try {
      // Query without orderBy first to avoid index requirement
      // We'll sort in memory instead
      final querySnapshot = await _firestore
          .collection(_predictionsCollection)
          .where('userIc', isEqualTo: userIc)
          .get();

      // Convert to list and sort by createdAt in descending order
      final predictions = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Sort by createdAt in memory (descending - most recent first)
      predictions.sort((a, b) {
        DateTime? dateA;
        DateTime? dateB;

        if (a['createdAt'] is Timestamp) {
          dateA = (a['createdAt'] as Timestamp).toDate();
        } else if (a['createdAt'] is DateTime) {
          dateA = a['createdAt'] as DateTime;
        }

        if (b['createdAt'] is Timestamp) {
          dateB = (b['createdAt'] as Timestamp).toDate();
        } else if (b['createdAt'] is DateTime) {
          dateB = b['createdAt'] as DateTime;
        }

        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;

        return dateB.compareTo(dateA); // Descending order
      });

      return predictions;
    } catch (e) {
      print('❌ Error getting predictions from Firebase: $e');
      // If the error is about index, provide helpful message
      if (e.toString().contains('index')) {
        print(
            '💡 Tip: If you see an index error, you can create the index in Firebase Console');
        print(
            '   Or the query has been modified to work without an index (sorting in memory)');
      }
      return [];
    }
  }

  /// Delete all data for a user (for testing/cleanup)
  static Future<void> deleteUserData(String userIc) async {
    try {
      final batch = _firestore.batch();

      // Delete user
      batch.delete(_firestore.collection(_usersCollection).doc(userIc));

      // Delete assessments and their breakdowns
      final assessmentsSnapshot = await _firestore
          .collection(_assessmentsCollection)
          .where('userIc', isEqualTo: userIc)
          .get();

      for (final assessment in assessmentsSnapshot.docs) {
        batch.delete(assessment.reference);

        // Delete breakdowns
        final breakdownSnapshot = await _firestore
            .collection(_breakdownCollection)
            .where('assessmentId', isEqualTo: assessment.id)
            .get();

        for (final breakdown in breakdownSnapshot.docs) {
          batch.delete(breakdown.reference);
        }
      }

      // Delete other data
      batch.delete(_firestore.collection(_demographicCollection).doc(userIc));
      batch.delete(_firestore.collection(_lifestyleCollection).doc(userIc));
      batch.delete(_firestore.collection(_historyCollection).doc(userIc));
      batch.delete(_firestore.collection(_antropometriCollection).doc(userIc));

      await batch.commit();
      print('✅ User data deleted from Firebase: $userIc');
    } catch (e) {
      print('❌ Error deleting user data from Firebase: $e');
      rethrow;
    }
  }
}
