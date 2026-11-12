import 'dart:async';
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'db.g.dart';

// Schema: Local offline cache mirroring the central Postgres tables

class Users extends Table {
  // IC number is the primary key for user identification
  TextColumn get ic => text()();
  TextColumn get gender => text().nullable()();
  IntColumn get age => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {ic};
}

class Assessments extends Table {
  TextColumn get id => text()();
  TextColumn get userIc => text()(); // Reference to Users.ic (foreign key)
  TextColumn get kind => text()(); // 'GDS' | 'IADL' | 'ADL' | 'MYMINDD'
  RealColumn get score => real()();
  RealColumn get maxScore => real()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class MyMinddBreakdown extends Table {
  TextColumn get id => text()();
  TextColumn get assessmentId => text()();
  TextColumn get category => text()();
  RealColumn get score => real()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class DemographicData extends Table {
  TextColumn get userIc => text()();
  TextColumn get gender => text().nullable()();
  TextColumn get maritalStatus => text().nullable()();
  IntColumn get educationYears => integer().nullable()();
  TextColumn get educationLevel => text().nullable()();
  RealColumn get householdIncome => real().nullable()();
  TextColumn get phoneNumber => text().nullable()();
  TextColumn get workingStatus => text().nullable()();
  TextColumn get state => text().nullable()();
  TextColumn get district => text().nullable()();
  TextColumn get race => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userIc};
}

class LifestyleData extends Table {
  TextColumn get userIc => text()();
  TextColumn get smokingStatus => text().nullable()();
  TextColumn get alcoholConsumption => text().nullable()();
  TextColumn get socialActivity => text().nullable()();
  TextColumn get physicalActivity => text().nullable()();
  RealColumn get socialActivityScore => real().nullable()();
  TextColumn get physicalActivityCategory => text().nullable()();
  RealColumn get physicalActivityScore => real().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userIc};
}

class HistoryData extends Table {
  TextColumn get userIc => text()();
  TextColumn get hypertension => text().nullable()();
  TextColumn get hyperlipidemia => text().nullable()();
  TextColumn get diabetes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userIc};
}

class AntropometriData extends Table {
  TextColumn get userIc => text()();
  RealColumn get bmi => real().nullable()();
  RealColumn get weight => real().nullable()();
  RealColumn get height => real().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userIc};
}

@DriftDatabase(tables: [Users, Assessments, MyMinddBreakdown, DemographicData, LifestyleData, HistoryData, AntropometriData])
class AppDatabase extends _$AppDatabase {
  AppDatabase._(QueryExecutor e) : super(e);

  static Future<AppDatabase> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'minddcare.db');
    
    // DEBUG: Print database location for easy access
    print('═══════════════════════════════════════');
    print('📁 SQLite Database Location:');
    print('   $path');
    print('═══════════════════════════════════════');
    
    final executor = SqfliteQueryExecutor(path: path);
    return AppDatabase._(executor);
  }

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onUpgrade: (migrator, from, to) async {
        if (from < 2) {

          await migrator.deleteTable('users');
          await migrator.deleteTable('assessments');
          await migrator.deleteTable('mymindd_breakdown');
          await migrator.createTable(users);
          await migrator.createTable(assessments);
          await migrator.createTable(myMinddBreakdown);
        }
        if (from < 3) {
          // Migration from version 2 to 3: add new assessment data tables
          await migrator.createTable(demographicData);
          await migrator.createTable(lifestyleData);
          await migrator.createTable(historyData);
          await migrator.createTable(antropometriData);
        }
        if (from < 4) {
          // Migration from version 3 to 4: add race field to demographic_data
          await migrator.addColumn(demographicData, demographicData.race);
        }
        if (from < 5) {
          // Migration from version 4 to 5: add phone and working status
          await migrator.addColumn(demographicData, demographicData.phoneNumber);
          await migrator.addColumn(demographicData, demographicData.workingStatus);
        }
      },
    );
  }


  Future<bool> userExists(String ic) async {
    final user = await (select(users)..where((t) => t.ic.equals(ic))).getSingleOrNull();
    return user != null;
  }


  Future<User?> getUserByIc(String ic) async {
    return await (select(users)..where((t) => t.ic.equals(ic))).getSingleOrNull();
  }

  
  Future<void> createUser({
    required String ic,
    String? gender,
    int? age,
  }) async {
    await into(users).insert(UsersCompanion.insert(
      ic: ic,
      gender: Value(gender),
      age: Value(age),
    ));
  }


  Future<void> updateUser(UsersCompanion user) async {
    await into(users).insertOnConflictUpdate(user);
  }


  Future<void> upsertUser(UsersCompanion user) async {
    await into(users).insertOnConflictUpdate(user);
  }

  Future<void> insertAssessmentWithBreakdown({
    required AssessmentsCompanion assessment,
    required List<MyMinddBreakdownCompanion> breakdown,
  }) async {
    await transaction(() async {
      try {
        // Use insert mode to prevent overwriting existing assessments
        // This ensures all test sessions are preserved
        await into(assessments)
            .insert(assessment, mode: InsertMode.insert);
      } catch (e) {
        // If assessment with same ID already exists, use insertOrReplace as fallback
        // This handles edge cases where IDs might collide
        print('Warning: Assessment ${assessment.id} might already exist, using insertOrReplace: $e');
      await into(assessments)
          .insert(assessment, mode: InsertMode.insertOrReplace);
      }
      
      if (breakdown.isNotEmpty) {
        // Clear existing breakdown for this assessment before inserting new ones
        final assessmentId = assessment.id.value;
        await (delete(myMinddBreakdown)
              ..where((t) => t.assessmentId.equals(assessmentId)))
            .go();
        await batch((b) => b.insertAll(myMinddBreakdown, breakdown));
      }
    });
  }

  Future<List<AssessmentWithBreakdown>> listAssessments(String userIc) async {
    final a = await (select(assessments)
          ..where((t) => t.userIc.equals(userIc))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    final result = <AssessmentWithBreakdown>[];
    for (final row in a) {
      final parts = await (select(myMinddBreakdown)
            ..where((t) => t.assessmentId.equals(row.id)))
          .get();
      result.add(AssessmentWithBreakdown(row, parts));
    }
    print('🔍 Database query for IC $userIc returned ${a.length} assessments');
    return result;
  }

  Future<bool> hasCompletedAllAssessments(String userIc) async {
    final userAssessments = await listAssessments(userIc);
    final assessmentKinds = userAssessments.map((a) => a.assessment.kind).toSet();
    
    final requiredAssessments = {'GDS', 'IADL', 'ADL', 'MYMINDD'};
    final hasAllTests = requiredAssessments.every((kind) => assessmentKinds.contains(kind));
    
    final user = await getUserByIc(userIc);
    final hasDemographicData = user?.gender != null;
    
    return hasAllTests && hasDemographicData;
  }

  Future<void> upsertDemographicData(String userIc, {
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
    await into(demographicData).insertOnConflictUpdate(
      DemographicDataCompanion.insert(
        userIc: userIc,
        gender: Value(gender),
        maritalStatus: Value(maritalStatus),
        educationYears: Value(educationYears),
        educationLevel: Value(educationLevel),
        householdIncome: Value(householdIncome),
        phoneNumber: Value(phoneNumber),
        workingStatus: Value(workingStatus),
        state: Value(state),
        district: Value(district),
        race: Value(race),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<DemographicDataData?> getDemographicData(String userIc) async {
    return await (select(demographicData)..where((t) => t.userIc.equals(userIc))).getSingleOrNull();
  }


  Future<void> upsertLifestyleData(String userIc, {
    String? smokingStatus,
    String? alcoholConsumption,
    String? socialActivity,
    String? physicalActivity,
    double? socialActivityScore,
    String? physicalActivityCategory,
    double? physicalActivityScore,
  }) async {
    await into(lifestyleData).insertOnConflictUpdate(
      LifestyleDataCompanion.insert(
        userIc: userIc,
        smokingStatus: Value(smokingStatus),
        alcoholConsumption: Value(alcoholConsumption),
        socialActivity: Value(socialActivity),
        physicalActivity: Value(physicalActivity),
        socialActivityScore: Value(socialActivityScore),
        physicalActivityCategory: Value(physicalActivityCategory),
        physicalActivityScore: Value(physicalActivityScore),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }


  Future<LifestyleDataData?> getLifestyleData(String userIc) async {
    return await (select(lifestyleData)..where((t) => t.userIc.equals(userIc))).getSingleOrNull();
  }


  Future<void> upsertHistoryData(String userIc, {
    String? hypertension,
    String? hyperlipidemia,
    String? diabetes,
  }) async {
    await into(historyData).insertOnConflictUpdate(
      HistoryDataCompanion.insert(
        userIc: userIc,
        hypertension: Value(hypertension),
        hyperlipidemia: Value(hyperlipidemia),
        diabetes: Value(diabetes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }


  Future<HistoryDataData?> getHistoryData(String userIc) async {
    return await (select(historyData)..where((t) => t.userIc.equals(userIc))).getSingleOrNull();
  }


  Future<void> upsertAntropometriData(String userIc, {
    double? bmi,
    double? weight,
    double? height,
  }) async {
    await into(antropometriData).insertOnConflictUpdate(
      AntropometriDataCompanion.insert(
        userIc: userIc,
        bmi: Value(bmi),
        weight: Value(weight),
        height: Value(height),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<AntropometriDataData?> getAntropometriData(String userIc) async {
    return await (select(antropometriData)..where((t) => t.userIc.equals(userIc))).getSingleOrNull();
  }


  Future<void> deleteAllData() async {
    await transaction(() async {
      await delete(myMinddBreakdown).go();
      await delete(assessments).go();
      await delete(antropometriData).go();
      await delete(historyData).go();
      await delete(lifestyleData).go();
      await delete(demographicData).go();
      await delete(users).go();
    });
  }
}

class AssessmentWithBreakdown {
  final Assessment assessment;
  final List<MyMinddBreakdownData> breakdown;
  AssessmentWithBreakdown(this.assessment, this.breakdown);
}
