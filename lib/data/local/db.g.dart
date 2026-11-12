// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _icMeta = const VerificationMeta('ic');
  @override
  late final GeneratedColumn<String> ic = GeneratedColumn<String>(
      'ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
      'gender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
      'age', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
      'synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [ic, gender, age, createdAt, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<User> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ic')) {
      context.handle(_icMeta, ic.isAcceptableOrUnknown(data['ic']!, _icMeta));
    } else if (isInserting) {
      context.missing(_icMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta,
          gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('age')) {
      context.handle(
          _ageMeta, age.isAcceptableOrUnknown(data['age']!, _ageMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta,
          synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ic};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      ic: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ic'])!,
      gender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gender']),
      age: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}age']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      synced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String ic;
  final String? gender;
  final int? age;
  final DateTime createdAt;
  final bool synced;
  const User(
      {required this.ic,
      this.gender,
      this.age,
      required this.createdAt,
      required this.synced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ic'] = Variable<String>(ic);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<int>(age);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      ic: Value(ic),
      gender:
          gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory User.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      ic: serializer.fromJson<String>(json['ic']),
      gender: serializer.fromJson<String?>(json['gender']),
      age: serializer.fromJson<int?>(json['age']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ic': serializer.toJson<String>(ic),
      'gender': serializer.toJson<String?>(gender),
      'age': serializer.toJson<int?>(age),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  User copyWith(
          {String? ic,
          Value<String?> gender = const Value.absent(),
          Value<int?> age = const Value.absent(),
          DateTime? createdAt,
          bool? synced}) =>
      User(
        ic: ic ?? this.ic,
        gender: gender.present ? gender.value : this.gender,
        age: age.present ? age.value : this.age,
        createdAt: createdAt ?? this.createdAt,
        synced: synced ?? this.synced,
      );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      ic: data.ic.present ? data.ic.value : this.ic,
      gender: data.gender.present ? data.gender.value : this.gender,
      age: data.age.present ? data.age.value : this.age,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('ic: $ic, ')
          ..write('gender: $gender, ')
          ..write('age: $age, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ic, gender, age, createdAt, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.ic == this.ic &&
          other.gender == this.gender &&
          other.age == this.age &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> ic;
  final Value<String?> gender;
  final Value<int?> age;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const UsersCompanion({
    this.ic = const Value.absent(),
    this.gender = const Value.absent(),
    this.age = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String ic,
    this.gender = const Value.absent(),
    this.age = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ic = Value(ic);
  static Insertable<User> custom({
    Expression<String>? ic,
    Expression<String>? gender,
    Expression<int>? age,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ic != null) 'ic': ic,
      if (gender != null) 'gender': gender,
      if (age != null) 'age': age,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? ic,
      Value<String?>? gender,
      Value<int?>? age,
      Value<DateTime>? createdAt,
      Value<bool>? synced,
      Value<int>? rowid}) {
    return UsersCompanion(
      ic: ic ?? this.ic,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ic.present) {
      map['ic'] = Variable<String>(ic.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('ic: $ic, ')
          ..write('gender: $gender, ')
          ..write('age: $age, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssessmentsTable extends Assessments
    with TableInfo<$AssessmentsTable, Assessment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssessmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIcMeta = const VerificationMeta('userIc');
  @override
  late final GeneratedColumn<String> userIc = GeneratedColumn<String>(
      'user_ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
      'score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _maxScoreMeta =
      const VerificationMeta('maxScore');
  @override
  late final GeneratedColumn<double> maxScore = GeneratedColumn<double>(
      'max_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
      'synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, userIc, kind, score, maxScore, createdAt, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assessments';
  @override
  VerificationContext validateIntegrity(Insertable<Assessment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_ic')) {
      context.handle(_userIcMeta,
          userIc.isAcceptableOrUnknown(data['user_ic']!, _userIcMeta));
    } else if (isInserting) {
      context.missing(_userIcMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('max_score')) {
      context.handle(_maxScoreMeta,
          maxScore.isAcceptableOrUnknown(data['max_score']!, _maxScoreMeta));
    } else if (isInserting) {
      context.missing(_maxScoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta,
          synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Assessment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Assessment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userIc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_ic'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}score'])!,
      maxScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}max_score'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      synced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $AssessmentsTable createAlias(String alias) {
    return $AssessmentsTable(attachedDatabase, alias);
  }
}

class Assessment extends DataClass implements Insertable<Assessment> {
  final String id;
  final String userIc;
  final String kind;
  final double score;
  final double maxScore;
  final DateTime createdAt;
  final bool synced;
  const Assessment(
      {required this.id,
      required this.userIc,
      required this.kind,
      required this.score,
      required this.maxScore,
      required this.createdAt,
      required this.synced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_ic'] = Variable<String>(userIc);
    map['kind'] = Variable<String>(kind);
    map['score'] = Variable<double>(score);
    map['max_score'] = Variable<double>(maxScore);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  AssessmentsCompanion toCompanion(bool nullToAbsent) {
    return AssessmentsCompanion(
      id: Value(id),
      userIc: Value(userIc),
      kind: Value(kind),
      score: Value(score),
      maxScore: Value(maxScore),
      createdAt: Value(createdAt),
      synced: Value(synced),
    );
  }

  factory Assessment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Assessment(
      id: serializer.fromJson<String>(json['id']),
      userIc: serializer.fromJson<String>(json['userIc']),
      kind: serializer.fromJson<String>(json['kind']),
      score: serializer.fromJson<double>(json['score']),
      maxScore: serializer.fromJson<double>(json['maxScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userIc': serializer.toJson<String>(userIc),
      'kind': serializer.toJson<String>(kind),
      'score': serializer.toJson<double>(score),
      'maxScore': serializer.toJson<double>(maxScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  Assessment copyWith(
          {String? id,
          String? userIc,
          String? kind,
          double? score,
          double? maxScore,
          DateTime? createdAt,
          bool? synced}) =>
      Assessment(
        id: id ?? this.id,
        userIc: userIc ?? this.userIc,
        kind: kind ?? this.kind,
        score: score ?? this.score,
        maxScore: maxScore ?? this.maxScore,
        createdAt: createdAt ?? this.createdAt,
        synced: synced ?? this.synced,
      );
  Assessment copyWithCompanion(AssessmentsCompanion data) {
    return Assessment(
      id: data.id.present ? data.id.value : this.id,
      userIc: data.userIc.present ? data.userIc.value : this.userIc,
      kind: data.kind.present ? data.kind.value : this.kind,
      score: data.score.present ? data.score.value : this.score,
      maxScore: data.maxScore.present ? data.maxScore.value : this.maxScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Assessment(')
          ..write('id: $id, ')
          ..write('userIc: $userIc, ')
          ..write('kind: $kind, ')
          ..write('score: $score, ')
          ..write('maxScore: $maxScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userIc, kind, score, maxScore, createdAt, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Assessment &&
          other.id == this.id &&
          other.userIc == this.userIc &&
          other.kind == this.kind &&
          other.score == this.score &&
          other.maxScore == this.maxScore &&
          other.createdAt == this.createdAt &&
          other.synced == this.synced);
}

class AssessmentsCompanion extends UpdateCompanion<Assessment> {
  final Value<String> id;
  final Value<String> userIc;
  final Value<String> kind;
  final Value<double> score;
  final Value<double> maxScore;
  final Value<DateTime> createdAt;
  final Value<bool> synced;
  final Value<int> rowid;
  const AssessmentsCompanion({
    this.id = const Value.absent(),
    this.userIc = const Value.absent(),
    this.kind = const Value.absent(),
    this.score = const Value.absent(),
    this.maxScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssessmentsCompanion.insert({
    required String id,
    required String userIc,
    required String kind,
    required double score,
    required double maxScore,
    this.createdAt = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userIc = Value(userIc),
        kind = Value(kind),
        score = Value(score),
        maxScore = Value(maxScore);
  static Insertable<Assessment> custom({
    Expression<String>? id,
    Expression<String>? userIc,
    Expression<String>? kind,
    Expression<double>? score,
    Expression<double>? maxScore,
    Expression<DateTime>? createdAt,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userIc != null) 'user_ic': userIc,
      if (kind != null) 'kind': kind,
      if (score != null) 'score': score,
      if (maxScore != null) 'max_score': maxScore,
      if (createdAt != null) 'created_at': createdAt,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssessmentsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userIc,
      Value<String>? kind,
      Value<double>? score,
      Value<double>? maxScore,
      Value<DateTime>? createdAt,
      Value<bool>? synced,
      Value<int>? rowid}) {
    return AssessmentsCompanion(
      id: id ?? this.id,
      userIc: userIc ?? this.userIc,
      kind: kind ?? this.kind,
      score: score ?? this.score,
      maxScore: maxScore ?? this.maxScore,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userIc.present) {
      map['user_ic'] = Variable<String>(userIc.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (maxScore.present) {
      map['max_score'] = Variable<double>(maxScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssessmentsCompanion(')
          ..write('id: $id, ')
          ..write('userIc: $userIc, ')
          ..write('kind: $kind, ')
          ..write('score: $score, ')
          ..write('maxScore: $maxScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MyMinddBreakdownTable extends MyMinddBreakdown
    with TableInfo<$MyMinddBreakdownTable, MyMinddBreakdownData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MyMinddBreakdownTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assessmentIdMeta =
      const VerificationMeta('assessmentId');
  @override
  late final GeneratedColumn<String> assessmentId = GeneratedColumn<String>(
      'assessment_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
      'score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
      'synced', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("synced" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, assessmentId, category, score, synced];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'my_mindd_breakdown';
  @override
  VerificationContext validateIntegrity(
      Insertable<MyMinddBreakdownData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('assessment_id')) {
      context.handle(
          _assessmentIdMeta,
          assessmentId.isAcceptableOrUnknown(
              data['assessment_id']!, _assessmentIdMeta));
    } else if (isInserting) {
      context.missing(_assessmentIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    } else if (isInserting) {
      context.missing(_scoreMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(_syncedMeta,
          synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MyMinddBreakdownData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MyMinddBreakdownData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      assessmentId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}assessment_id'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}score'])!,
      synced: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}synced'])!,
    );
  }

  @override
  $MyMinddBreakdownTable createAlias(String alias) {
    return $MyMinddBreakdownTable(attachedDatabase, alias);
  }
}

class MyMinddBreakdownData extends DataClass
    implements Insertable<MyMinddBreakdownData> {
  final String id;
  final String assessmentId;
  final String category;
  final double score;
  final bool synced;
  const MyMinddBreakdownData(
      {required this.id,
      required this.assessmentId,
      required this.category,
      required this.score,
      required this.synced});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['assessment_id'] = Variable<String>(assessmentId);
    map['category'] = Variable<String>(category);
    map['score'] = Variable<double>(score);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  MyMinddBreakdownCompanion toCompanion(bool nullToAbsent) {
    return MyMinddBreakdownCompanion(
      id: Value(id),
      assessmentId: Value(assessmentId),
      category: Value(category),
      score: Value(score),
      synced: Value(synced),
    );
  }

  factory MyMinddBreakdownData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MyMinddBreakdownData(
      id: serializer.fromJson<String>(json['id']),
      assessmentId: serializer.fromJson<String>(json['assessmentId']),
      category: serializer.fromJson<String>(json['category']),
      score: serializer.fromJson<double>(json['score']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assessmentId': serializer.toJson<String>(assessmentId),
      'category': serializer.toJson<String>(category),
      'score': serializer.toJson<double>(score),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  MyMinddBreakdownData copyWith(
          {String? id,
          String? assessmentId,
          String? category,
          double? score,
          bool? synced}) =>
      MyMinddBreakdownData(
        id: id ?? this.id,
        assessmentId: assessmentId ?? this.assessmentId,
        category: category ?? this.category,
        score: score ?? this.score,
        synced: synced ?? this.synced,
      );
  MyMinddBreakdownData copyWithCompanion(MyMinddBreakdownCompanion data) {
    return MyMinddBreakdownData(
      id: data.id.present ? data.id.value : this.id,
      assessmentId: data.assessmentId.present
          ? data.assessmentId.value
          : this.assessmentId,
      category: data.category.present ? data.category.value : this.category,
      score: data.score.present ? data.score.value : this.score,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MyMinddBreakdownData(')
          ..write('id: $id, ')
          ..write('assessmentId: $assessmentId, ')
          ..write('category: $category, ')
          ..write('score: $score, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, assessmentId, category, score, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MyMinddBreakdownData &&
          other.id == this.id &&
          other.assessmentId == this.assessmentId &&
          other.category == this.category &&
          other.score == this.score &&
          other.synced == this.synced);
}

class MyMinddBreakdownCompanion extends UpdateCompanion<MyMinddBreakdownData> {
  final Value<String> id;
  final Value<String> assessmentId;
  final Value<String> category;
  final Value<double> score;
  final Value<bool> synced;
  final Value<int> rowid;
  const MyMinddBreakdownCompanion({
    this.id = const Value.absent(),
    this.assessmentId = const Value.absent(),
    this.category = const Value.absent(),
    this.score = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MyMinddBreakdownCompanion.insert({
    required String id,
    required String assessmentId,
    required String category,
    required double score,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        assessmentId = Value(assessmentId),
        category = Value(category),
        score = Value(score);
  static Insertable<MyMinddBreakdownData> custom({
    Expression<String>? id,
    Expression<String>? assessmentId,
    Expression<String>? category,
    Expression<double>? score,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assessmentId != null) 'assessment_id': assessmentId,
      if (category != null) 'category': category,
      if (score != null) 'score': score,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MyMinddBreakdownCompanion copyWith(
      {Value<String>? id,
      Value<String>? assessmentId,
      Value<String>? category,
      Value<double>? score,
      Value<bool>? synced,
      Value<int>? rowid}) {
    return MyMinddBreakdownCompanion(
      id: id ?? this.id,
      assessmentId: assessmentId ?? this.assessmentId,
      category: category ?? this.category,
      score: score ?? this.score,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assessmentId.present) {
      map['assessment_id'] = Variable<String>(assessmentId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MyMinddBreakdownCompanion(')
          ..write('id: $id, ')
          ..write('assessmentId: $assessmentId, ')
          ..write('category: $category, ')
          ..write('score: $score, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DemographicDataTable extends DemographicData
    with TableInfo<$DemographicDataTable, DemographicDataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DemographicDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIcMeta = const VerificationMeta('userIc');
  @override
  late final GeneratedColumn<String> userIc = GeneratedColumn<String>(
      'user_ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
      'gender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _maritalStatusMeta =
      const VerificationMeta('maritalStatus');
  @override
  late final GeneratedColumn<String> maritalStatus = GeneratedColumn<String>(
      'marital_status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _educationYearsMeta =
      const VerificationMeta('educationYears');
  @override
  late final GeneratedColumn<int> educationYears = GeneratedColumn<int>(
      'education_years', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _educationLevelMeta =
      const VerificationMeta('educationLevel');
  @override
  late final GeneratedColumn<String> educationLevel = GeneratedColumn<String>(
      'education_level', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _householdIncomeMeta =
      const VerificationMeta('householdIncome');
  @override
  late final GeneratedColumn<double> householdIncome = GeneratedColumn<double>(
      'household_income', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _workingStatusMeta =
      const VerificationMeta('workingStatus');
  @override
  late final GeneratedColumn<String> workingStatus = GeneratedColumn<String>(
      'working_status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _districtMeta =
      const VerificationMeta('district');
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
      'district', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _raceMeta = const VerificationMeta('race');
  @override
  late final GeneratedColumn<String> race = GeneratedColumn<String>(
      'race', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        userIc,
        gender,
        maritalStatus,
        educationYears,
        educationLevel,
        householdIncome,
        phoneNumber,
        workingStatus,
        state,
        district,
        race,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'demographic_data';
  @override
  VerificationContext validateIntegrity(
      Insertable<DemographicDataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_ic')) {
      context.handle(_userIcMeta,
          userIc.isAcceptableOrUnknown(data['user_ic']!, _userIcMeta));
    } else if (isInserting) {
      context.missing(_userIcMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta,
          gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    }
    if (data.containsKey('marital_status')) {
      context.handle(
          _maritalStatusMeta,
          maritalStatus.isAcceptableOrUnknown(
              data['marital_status']!, _maritalStatusMeta));
    }
    if (data.containsKey('education_years')) {
      context.handle(
          _educationYearsMeta,
          educationYears.isAcceptableOrUnknown(
              data['education_years']!, _educationYearsMeta));
    }
    if (data.containsKey('education_level')) {
      context.handle(
          _educationLevelMeta,
          educationLevel.isAcceptableOrUnknown(
              data['education_level']!, _educationLevelMeta));
    }
    if (data.containsKey('household_income')) {
      context.handle(
          _householdIncomeMeta,
          householdIncome.isAcceptableOrUnknown(
              data['household_income']!, _householdIncomeMeta));
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('working_status')) {
      context.handle(
          _workingStatusMeta,
          workingStatus.isAcceptableOrUnknown(
              data['working_status']!, _workingStatusMeta));
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('district')) {
      context.handle(_districtMeta,
          district.isAcceptableOrUnknown(data['district']!, _districtMeta));
    }
    if (data.containsKey('race')) {
      context.handle(
          _raceMeta, race.isAcceptableOrUnknown(data['race']!, _raceMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userIc};
  @override
  DemographicDataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DemographicDataData(
      userIc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_ic'])!,
      gender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gender']),
      maritalStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}marital_status']),
      educationYears: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}education_years']),
      educationLevel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}education_level']),
      householdIncome: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}household_income']),
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      workingStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}working_status']),
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state']),
      district: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}district']),
      race: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}race']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $DemographicDataTable createAlias(String alias) {
    return $DemographicDataTable(attachedDatabase, alias);
  }
}

class DemographicDataData extends DataClass
    implements Insertable<DemographicDataData> {
  final String userIc;
  final String? gender;
  final String? maritalStatus;
  final int? educationYears;
  final String? educationLevel;
  final double? householdIncome;
  final String? phoneNumber;
  final String? workingStatus;
  final String? state;
  final String? district;
  final String? race;
  final DateTime createdAt;
  final DateTime updatedAt;
  const DemographicDataData(
      {required this.userIc,
      this.gender,
      this.maritalStatus,
      this.educationYears,
      this.educationLevel,
      this.householdIncome,
      this.phoneNumber,
      this.workingStatus,
      this.state,
      this.district,
      this.race,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_ic'] = Variable<String>(userIc);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || maritalStatus != null) {
      map['marital_status'] = Variable<String>(maritalStatus);
    }
    if (!nullToAbsent || educationYears != null) {
      map['education_years'] = Variable<int>(educationYears);
    }
    if (!nullToAbsent || educationLevel != null) {
      map['education_level'] = Variable<String>(educationLevel);
    }
    if (!nullToAbsent || householdIncome != null) {
      map['household_income'] = Variable<double>(householdIncome);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || workingStatus != null) {
      map['working_status'] = Variable<String>(workingStatus);
    }
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || district != null) {
      map['district'] = Variable<String>(district);
    }
    if (!nullToAbsent || race != null) {
      map['race'] = Variable<String>(race);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DemographicDataCompanion toCompanion(bool nullToAbsent) {
    return DemographicDataCompanion(
      userIc: Value(userIc),
      gender:
          gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      maritalStatus: maritalStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(maritalStatus),
      educationYears: educationYears == null && nullToAbsent
          ? const Value.absent()
          : Value(educationYears),
      educationLevel: educationLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(educationLevel),
      householdIncome: householdIncome == null && nullToAbsent
          ? const Value.absent()
          : Value(householdIncome),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      workingStatus: workingStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(workingStatus),
      state:
          state == null && nullToAbsent ? const Value.absent() : Value(state),
      district: district == null && nullToAbsent
          ? const Value.absent()
          : Value(district),
      race: race == null && nullToAbsent ? const Value.absent() : Value(race),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DemographicDataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DemographicDataData(
      userIc: serializer.fromJson<String>(json['userIc']),
      gender: serializer.fromJson<String?>(json['gender']),
      maritalStatus: serializer.fromJson<String?>(json['maritalStatus']),
      educationYears: serializer.fromJson<int?>(json['educationYears']),
      educationLevel: serializer.fromJson<String?>(json['educationLevel']),
      householdIncome: serializer.fromJson<double?>(json['householdIncome']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      workingStatus: serializer.fromJson<String?>(json['workingStatus']),
      state: serializer.fromJson<String?>(json['state']),
      district: serializer.fromJson<String?>(json['district']),
      race: serializer.fromJson<String?>(json['race']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userIc': serializer.toJson<String>(userIc),
      'gender': serializer.toJson<String?>(gender),
      'maritalStatus': serializer.toJson<String?>(maritalStatus),
      'educationYears': serializer.toJson<int?>(educationYears),
      'educationLevel': serializer.toJson<String?>(educationLevel),
      'householdIncome': serializer.toJson<double?>(householdIncome),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'workingStatus': serializer.toJson<String?>(workingStatus),
      'state': serializer.toJson<String?>(state),
      'district': serializer.toJson<String?>(district),
      'race': serializer.toJson<String?>(race),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DemographicDataData copyWith(
          {String? userIc,
          Value<String?> gender = const Value.absent(),
          Value<String?> maritalStatus = const Value.absent(),
          Value<int?> educationYears = const Value.absent(),
          Value<String?> educationLevel = const Value.absent(),
          Value<double?> householdIncome = const Value.absent(),
          Value<String?> phoneNumber = const Value.absent(),
          Value<String?> workingStatus = const Value.absent(),
          Value<String?> state = const Value.absent(),
          Value<String?> district = const Value.absent(),
          Value<String?> race = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      DemographicDataData(
        userIc: userIc ?? this.userIc,
        gender: gender.present ? gender.value : this.gender,
        maritalStatus:
            maritalStatus.present ? maritalStatus.value : this.maritalStatus,
        educationYears:
            educationYears.present ? educationYears.value : this.educationYears,
        educationLevel:
            educationLevel.present ? educationLevel.value : this.educationLevel,
        householdIncome: householdIncome.present
            ? householdIncome.value
            : this.householdIncome,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        workingStatus:
            workingStatus.present ? workingStatus.value : this.workingStatus,
        state: state.present ? state.value : this.state,
        district: district.present ? district.value : this.district,
        race: race.present ? race.value : this.race,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DemographicDataData copyWithCompanion(DemographicDataCompanion data) {
    return DemographicDataData(
      userIc: data.userIc.present ? data.userIc.value : this.userIc,
      gender: data.gender.present ? data.gender.value : this.gender,
      maritalStatus: data.maritalStatus.present
          ? data.maritalStatus.value
          : this.maritalStatus,
      educationYears: data.educationYears.present
          ? data.educationYears.value
          : this.educationYears,
      educationLevel: data.educationLevel.present
          ? data.educationLevel.value
          : this.educationLevel,
      householdIncome: data.householdIncome.present
          ? data.householdIncome.value
          : this.householdIncome,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      workingStatus: data.workingStatus.present
          ? data.workingStatus.value
          : this.workingStatus,
      state: data.state.present ? data.state.value : this.state,
      district: data.district.present ? data.district.value : this.district,
      race: data.race.present ? data.race.value : this.race,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DemographicDataData(')
          ..write('userIc: $userIc, ')
          ..write('gender: $gender, ')
          ..write('maritalStatus: $maritalStatus, ')
          ..write('educationYears: $educationYears, ')
          ..write('educationLevel: $educationLevel, ')
          ..write('householdIncome: $householdIncome, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('workingStatus: $workingStatus, ')
          ..write('state: $state, ')
          ..write('district: $district, ')
          ..write('race: $race, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userIc,
      gender,
      maritalStatus,
      educationYears,
      educationLevel,
      householdIncome,
      phoneNumber,
      workingStatus,
      state,
      district,
      race,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DemographicDataData &&
          other.userIc == this.userIc &&
          other.gender == this.gender &&
          other.maritalStatus == this.maritalStatus &&
          other.educationYears == this.educationYears &&
          other.educationLevel == this.educationLevel &&
          other.householdIncome == this.householdIncome &&
          other.phoneNumber == this.phoneNumber &&
          other.workingStatus == this.workingStatus &&
          other.state == this.state &&
          other.district == this.district &&
          other.race == this.race &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DemographicDataCompanion extends UpdateCompanion<DemographicDataData> {
  final Value<String> userIc;
  final Value<String?> gender;
  final Value<String?> maritalStatus;
  final Value<int?> educationYears;
  final Value<String?> educationLevel;
  final Value<double?> householdIncome;
  final Value<String?> phoneNumber;
  final Value<String?> workingStatus;
  final Value<String?> state;
  final Value<String?> district;
  final Value<String?> race;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DemographicDataCompanion({
    this.userIc = const Value.absent(),
    this.gender = const Value.absent(),
    this.maritalStatus = const Value.absent(),
    this.educationYears = const Value.absent(),
    this.educationLevel = const Value.absent(),
    this.householdIncome = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.workingStatus = const Value.absent(),
    this.state = const Value.absent(),
    this.district = const Value.absent(),
    this.race = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DemographicDataCompanion.insert({
    required String userIc,
    this.gender = const Value.absent(),
    this.maritalStatus = const Value.absent(),
    this.educationYears = const Value.absent(),
    this.educationLevel = const Value.absent(),
    this.householdIncome = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.workingStatus = const Value.absent(),
    this.state = const Value.absent(),
    this.district = const Value.absent(),
    this.race = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userIc = Value(userIc);
  static Insertable<DemographicDataData> custom({
    Expression<String>? userIc,
    Expression<String>? gender,
    Expression<String>? maritalStatus,
    Expression<int>? educationYears,
    Expression<String>? educationLevel,
    Expression<double>? householdIncome,
    Expression<String>? phoneNumber,
    Expression<String>? workingStatus,
    Expression<String>? state,
    Expression<String>? district,
    Expression<String>? race,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userIc != null) 'user_ic': userIc,
      if (gender != null) 'gender': gender,
      if (maritalStatus != null) 'marital_status': maritalStatus,
      if (educationYears != null) 'education_years': educationYears,
      if (educationLevel != null) 'education_level': educationLevel,
      if (householdIncome != null) 'household_income': householdIncome,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (workingStatus != null) 'working_status': workingStatus,
      if (state != null) 'state': state,
      if (district != null) 'district': district,
      if (race != null) 'race': race,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DemographicDataCompanion copyWith(
      {Value<String>? userIc,
      Value<String?>? gender,
      Value<String?>? maritalStatus,
      Value<int?>? educationYears,
      Value<String?>? educationLevel,
      Value<double?>? householdIncome,
      Value<String?>? phoneNumber,
      Value<String?>? workingStatus,
      Value<String?>? state,
      Value<String?>? district,
      Value<String?>? race,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return DemographicDataCompanion(
      userIc: userIc ?? this.userIc,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      educationYears: educationYears ?? this.educationYears,
      educationLevel: educationLevel ?? this.educationLevel,
      householdIncome: householdIncome ?? this.householdIncome,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      workingStatus: workingStatus ?? this.workingStatus,
      state: state ?? this.state,
      district: district ?? this.district,
      race: race ?? this.race,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userIc.present) {
      map['user_ic'] = Variable<String>(userIc.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (maritalStatus.present) {
      map['marital_status'] = Variable<String>(maritalStatus.value);
    }
    if (educationYears.present) {
      map['education_years'] = Variable<int>(educationYears.value);
    }
    if (educationLevel.present) {
      map['education_level'] = Variable<String>(educationLevel.value);
    }
    if (householdIncome.present) {
      map['household_income'] = Variable<double>(householdIncome.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (workingStatus.present) {
      map['working_status'] = Variable<String>(workingStatus.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (race.present) {
      map['race'] = Variable<String>(race.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DemographicDataCompanion(')
          ..write('userIc: $userIc, ')
          ..write('gender: $gender, ')
          ..write('maritalStatus: $maritalStatus, ')
          ..write('educationYears: $educationYears, ')
          ..write('educationLevel: $educationLevel, ')
          ..write('householdIncome: $householdIncome, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('workingStatus: $workingStatus, ')
          ..write('state: $state, ')
          ..write('district: $district, ')
          ..write('race: $race, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LifestyleDataTable extends LifestyleData
    with TableInfo<$LifestyleDataTable, LifestyleDataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifestyleDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIcMeta = const VerificationMeta('userIc');
  @override
  late final GeneratedColumn<String> userIc = GeneratedColumn<String>(
      'user_ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _smokingStatusMeta =
      const VerificationMeta('smokingStatus');
  @override
  late final GeneratedColumn<String> smokingStatus = GeneratedColumn<String>(
      'smoking_status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _alcoholConsumptionMeta =
      const VerificationMeta('alcoholConsumption');
  @override
  late final GeneratedColumn<String> alcoholConsumption =
      GeneratedColumn<String>('alcohol_consumption', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _socialActivityMeta =
      const VerificationMeta('socialActivity');
  @override
  late final GeneratedColumn<String> socialActivity = GeneratedColumn<String>(
      'social_activity', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _physicalActivityMeta =
      const VerificationMeta('physicalActivity');
  @override
  late final GeneratedColumn<String> physicalActivity = GeneratedColumn<String>(
      'physical_activity', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _socialActivityScoreMeta =
      const VerificationMeta('socialActivityScore');
  @override
  late final GeneratedColumn<double> socialActivityScore =
      GeneratedColumn<double>('social_activity_score', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _physicalActivityCategoryMeta =
      const VerificationMeta('physicalActivityCategory');
  @override
  late final GeneratedColumn<String> physicalActivityCategory =
      GeneratedColumn<String>('physical_activity_category', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _physicalActivityScoreMeta =
      const VerificationMeta('physicalActivityScore');
  @override
  late final GeneratedColumn<double> physicalActivityScore =
      GeneratedColumn<double>('physical_activity_score', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        userIc,
        smokingStatus,
        alcoholConsumption,
        socialActivity,
        physicalActivity,
        socialActivityScore,
        physicalActivityCategory,
        physicalActivityScore,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lifestyle_data';
  @override
  VerificationContext validateIntegrity(Insertable<LifestyleDataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_ic')) {
      context.handle(_userIcMeta,
          userIc.isAcceptableOrUnknown(data['user_ic']!, _userIcMeta));
    } else if (isInserting) {
      context.missing(_userIcMeta);
    }
    if (data.containsKey('smoking_status')) {
      context.handle(
          _smokingStatusMeta,
          smokingStatus.isAcceptableOrUnknown(
              data['smoking_status']!, _smokingStatusMeta));
    }
    if (data.containsKey('alcohol_consumption')) {
      context.handle(
          _alcoholConsumptionMeta,
          alcoholConsumption.isAcceptableOrUnknown(
              data['alcohol_consumption']!, _alcoholConsumptionMeta));
    }
    if (data.containsKey('social_activity')) {
      context.handle(
          _socialActivityMeta,
          socialActivity.isAcceptableOrUnknown(
              data['social_activity']!, _socialActivityMeta));
    }
    if (data.containsKey('physical_activity')) {
      context.handle(
          _physicalActivityMeta,
          physicalActivity.isAcceptableOrUnknown(
              data['physical_activity']!, _physicalActivityMeta));
    }
    if (data.containsKey('social_activity_score')) {
      context.handle(
          _socialActivityScoreMeta,
          socialActivityScore.isAcceptableOrUnknown(
              data['social_activity_score']!, _socialActivityScoreMeta));
    }
    if (data.containsKey('physical_activity_category')) {
      context.handle(
          _physicalActivityCategoryMeta,
          physicalActivityCategory.isAcceptableOrUnknown(
              data['physical_activity_category']!,
              _physicalActivityCategoryMeta));
    }
    if (data.containsKey('physical_activity_score')) {
      context.handle(
          _physicalActivityScoreMeta,
          physicalActivityScore.isAcceptableOrUnknown(
              data['physical_activity_score']!, _physicalActivityScoreMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userIc};
  @override
  LifestyleDataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifestyleDataData(
      userIc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_ic'])!,
      smokingStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}smoking_status']),
      alcoholConsumption: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}alcohol_consumption']),
      socialActivity: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}social_activity']),
      physicalActivity: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}physical_activity']),
      socialActivityScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}social_activity_score']),
      physicalActivityCategory: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}physical_activity_category']),
      physicalActivityScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}physical_activity_score']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $LifestyleDataTable createAlias(String alias) {
    return $LifestyleDataTable(attachedDatabase, alias);
  }
}

class LifestyleDataData extends DataClass
    implements Insertable<LifestyleDataData> {
  final String userIc;
  final String? smokingStatus;
  final String? alcoholConsumption;
  final String? socialActivity;
  final String? physicalActivity;
  final double? socialActivityScore;
  final String? physicalActivityCategory;
  final double? physicalActivityScore;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LifestyleDataData(
      {required this.userIc,
      this.smokingStatus,
      this.alcoholConsumption,
      this.socialActivity,
      this.physicalActivity,
      this.socialActivityScore,
      this.physicalActivityCategory,
      this.physicalActivityScore,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_ic'] = Variable<String>(userIc);
    if (!nullToAbsent || smokingStatus != null) {
      map['smoking_status'] = Variable<String>(smokingStatus);
    }
    if (!nullToAbsent || alcoholConsumption != null) {
      map['alcohol_consumption'] = Variable<String>(alcoholConsumption);
    }
    if (!nullToAbsent || socialActivity != null) {
      map['social_activity'] = Variable<String>(socialActivity);
    }
    if (!nullToAbsent || physicalActivity != null) {
      map['physical_activity'] = Variable<String>(physicalActivity);
    }
    if (!nullToAbsent || socialActivityScore != null) {
      map['social_activity_score'] = Variable<double>(socialActivityScore);
    }
    if (!nullToAbsent || physicalActivityCategory != null) {
      map['physical_activity_category'] =
          Variable<String>(physicalActivityCategory);
    }
    if (!nullToAbsent || physicalActivityScore != null) {
      map['physical_activity_score'] = Variable<double>(physicalActivityScore);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LifestyleDataCompanion toCompanion(bool nullToAbsent) {
    return LifestyleDataCompanion(
      userIc: Value(userIc),
      smokingStatus: smokingStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(smokingStatus),
      alcoholConsumption: alcoholConsumption == null && nullToAbsent
          ? const Value.absent()
          : Value(alcoholConsumption),
      socialActivity: socialActivity == null && nullToAbsent
          ? const Value.absent()
          : Value(socialActivity),
      physicalActivity: physicalActivity == null && nullToAbsent
          ? const Value.absent()
          : Value(physicalActivity),
      socialActivityScore: socialActivityScore == null && nullToAbsent
          ? const Value.absent()
          : Value(socialActivityScore),
      physicalActivityCategory: physicalActivityCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(physicalActivityCategory),
      physicalActivityScore: physicalActivityScore == null && nullToAbsent
          ? const Value.absent()
          : Value(physicalActivityScore),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LifestyleDataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifestyleDataData(
      userIc: serializer.fromJson<String>(json['userIc']),
      smokingStatus: serializer.fromJson<String?>(json['smokingStatus']),
      alcoholConsumption:
          serializer.fromJson<String?>(json['alcoholConsumption']),
      socialActivity: serializer.fromJson<String?>(json['socialActivity']),
      physicalActivity: serializer.fromJson<String?>(json['physicalActivity']),
      socialActivityScore:
          serializer.fromJson<double?>(json['socialActivityScore']),
      physicalActivityCategory:
          serializer.fromJson<String?>(json['physicalActivityCategory']),
      physicalActivityScore:
          serializer.fromJson<double?>(json['physicalActivityScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userIc': serializer.toJson<String>(userIc),
      'smokingStatus': serializer.toJson<String?>(smokingStatus),
      'alcoholConsumption': serializer.toJson<String?>(alcoholConsumption),
      'socialActivity': serializer.toJson<String?>(socialActivity),
      'physicalActivity': serializer.toJson<String?>(physicalActivity),
      'socialActivityScore': serializer.toJson<double?>(socialActivityScore),
      'physicalActivityCategory':
          serializer.toJson<String?>(physicalActivityCategory),
      'physicalActivityScore':
          serializer.toJson<double?>(physicalActivityScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LifestyleDataData copyWith(
          {String? userIc,
          Value<String?> smokingStatus = const Value.absent(),
          Value<String?> alcoholConsumption = const Value.absent(),
          Value<String?> socialActivity = const Value.absent(),
          Value<String?> physicalActivity = const Value.absent(),
          Value<double?> socialActivityScore = const Value.absent(),
          Value<String?> physicalActivityCategory = const Value.absent(),
          Value<double?> physicalActivityScore = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      LifestyleDataData(
        userIc: userIc ?? this.userIc,
        smokingStatus:
            smokingStatus.present ? smokingStatus.value : this.smokingStatus,
        alcoholConsumption: alcoholConsumption.present
            ? alcoholConsumption.value
            : this.alcoholConsumption,
        socialActivity:
            socialActivity.present ? socialActivity.value : this.socialActivity,
        physicalActivity: physicalActivity.present
            ? physicalActivity.value
            : this.physicalActivity,
        socialActivityScore: socialActivityScore.present
            ? socialActivityScore.value
            : this.socialActivityScore,
        physicalActivityCategory: physicalActivityCategory.present
            ? physicalActivityCategory.value
            : this.physicalActivityCategory,
        physicalActivityScore: physicalActivityScore.present
            ? physicalActivityScore.value
            : this.physicalActivityScore,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LifestyleDataData copyWithCompanion(LifestyleDataCompanion data) {
    return LifestyleDataData(
      userIc: data.userIc.present ? data.userIc.value : this.userIc,
      smokingStatus: data.smokingStatus.present
          ? data.smokingStatus.value
          : this.smokingStatus,
      alcoholConsumption: data.alcoholConsumption.present
          ? data.alcoholConsumption.value
          : this.alcoholConsumption,
      socialActivity: data.socialActivity.present
          ? data.socialActivity.value
          : this.socialActivity,
      physicalActivity: data.physicalActivity.present
          ? data.physicalActivity.value
          : this.physicalActivity,
      socialActivityScore: data.socialActivityScore.present
          ? data.socialActivityScore.value
          : this.socialActivityScore,
      physicalActivityCategory: data.physicalActivityCategory.present
          ? data.physicalActivityCategory.value
          : this.physicalActivityCategory,
      physicalActivityScore: data.physicalActivityScore.present
          ? data.physicalActivityScore.value
          : this.physicalActivityScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifestyleDataData(')
          ..write('userIc: $userIc, ')
          ..write('smokingStatus: $smokingStatus, ')
          ..write('alcoholConsumption: $alcoholConsumption, ')
          ..write('socialActivity: $socialActivity, ')
          ..write('physicalActivity: $physicalActivity, ')
          ..write('socialActivityScore: $socialActivityScore, ')
          ..write('physicalActivityCategory: $physicalActivityCategory, ')
          ..write('physicalActivityScore: $physicalActivityScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userIc,
      smokingStatus,
      alcoholConsumption,
      socialActivity,
      physicalActivity,
      socialActivityScore,
      physicalActivityCategory,
      physicalActivityScore,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifestyleDataData &&
          other.userIc == this.userIc &&
          other.smokingStatus == this.smokingStatus &&
          other.alcoholConsumption == this.alcoholConsumption &&
          other.socialActivity == this.socialActivity &&
          other.physicalActivity == this.physicalActivity &&
          other.socialActivityScore == this.socialActivityScore &&
          other.physicalActivityCategory == this.physicalActivityCategory &&
          other.physicalActivityScore == this.physicalActivityScore &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class LifestyleDataCompanion extends UpdateCompanion<LifestyleDataData> {
  final Value<String> userIc;
  final Value<String?> smokingStatus;
  final Value<String?> alcoholConsumption;
  final Value<String?> socialActivity;
  final Value<String?> physicalActivity;
  final Value<double?> socialActivityScore;
  final Value<String?> physicalActivityCategory;
  final Value<double?> physicalActivityScore;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LifestyleDataCompanion({
    this.userIc = const Value.absent(),
    this.smokingStatus = const Value.absent(),
    this.alcoholConsumption = const Value.absent(),
    this.socialActivity = const Value.absent(),
    this.physicalActivity = const Value.absent(),
    this.socialActivityScore = const Value.absent(),
    this.physicalActivityCategory = const Value.absent(),
    this.physicalActivityScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LifestyleDataCompanion.insert({
    required String userIc,
    this.smokingStatus = const Value.absent(),
    this.alcoholConsumption = const Value.absent(),
    this.socialActivity = const Value.absent(),
    this.physicalActivity = const Value.absent(),
    this.socialActivityScore = const Value.absent(),
    this.physicalActivityCategory = const Value.absent(),
    this.physicalActivityScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userIc = Value(userIc);
  static Insertable<LifestyleDataData> custom({
    Expression<String>? userIc,
    Expression<String>? smokingStatus,
    Expression<String>? alcoholConsumption,
    Expression<String>? socialActivity,
    Expression<String>? physicalActivity,
    Expression<double>? socialActivityScore,
    Expression<String>? physicalActivityCategory,
    Expression<double>? physicalActivityScore,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userIc != null) 'user_ic': userIc,
      if (smokingStatus != null) 'smoking_status': smokingStatus,
      if (alcoholConsumption != null) 'alcohol_consumption': alcoholConsumption,
      if (socialActivity != null) 'social_activity': socialActivity,
      if (physicalActivity != null) 'physical_activity': physicalActivity,
      if (socialActivityScore != null)
        'social_activity_score': socialActivityScore,
      if (physicalActivityCategory != null)
        'physical_activity_category': physicalActivityCategory,
      if (physicalActivityScore != null)
        'physical_activity_score': physicalActivityScore,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LifestyleDataCompanion copyWith(
      {Value<String>? userIc,
      Value<String?>? smokingStatus,
      Value<String?>? alcoholConsumption,
      Value<String?>? socialActivity,
      Value<String?>? physicalActivity,
      Value<double?>? socialActivityScore,
      Value<String?>? physicalActivityCategory,
      Value<double?>? physicalActivityScore,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return LifestyleDataCompanion(
      userIc: userIc ?? this.userIc,
      smokingStatus: smokingStatus ?? this.smokingStatus,
      alcoholConsumption: alcoholConsumption ?? this.alcoholConsumption,
      socialActivity: socialActivity ?? this.socialActivity,
      physicalActivity: physicalActivity ?? this.physicalActivity,
      socialActivityScore: socialActivityScore ?? this.socialActivityScore,
      physicalActivityCategory:
          physicalActivityCategory ?? this.physicalActivityCategory,
      physicalActivityScore:
          physicalActivityScore ?? this.physicalActivityScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userIc.present) {
      map['user_ic'] = Variable<String>(userIc.value);
    }
    if (smokingStatus.present) {
      map['smoking_status'] = Variable<String>(smokingStatus.value);
    }
    if (alcoholConsumption.present) {
      map['alcohol_consumption'] = Variable<String>(alcoholConsumption.value);
    }
    if (socialActivity.present) {
      map['social_activity'] = Variable<String>(socialActivity.value);
    }
    if (physicalActivity.present) {
      map['physical_activity'] = Variable<String>(physicalActivity.value);
    }
    if (socialActivityScore.present) {
      map['social_activity_score'] =
          Variable<double>(socialActivityScore.value);
    }
    if (physicalActivityCategory.present) {
      map['physical_activity_category'] =
          Variable<String>(physicalActivityCategory.value);
    }
    if (physicalActivityScore.present) {
      map['physical_activity_score'] =
          Variable<double>(physicalActivityScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifestyleDataCompanion(')
          ..write('userIc: $userIc, ')
          ..write('smokingStatus: $smokingStatus, ')
          ..write('alcoholConsumption: $alcoholConsumption, ')
          ..write('socialActivity: $socialActivity, ')
          ..write('physicalActivity: $physicalActivity, ')
          ..write('socialActivityScore: $socialActivityScore, ')
          ..write('physicalActivityCategory: $physicalActivityCategory, ')
          ..write('physicalActivityScore: $physicalActivityScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryDataTable extends HistoryData
    with TableInfo<$HistoryDataTable, HistoryDataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIcMeta = const VerificationMeta('userIc');
  @override
  late final GeneratedColumn<String> userIc = GeneratedColumn<String>(
      'user_ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hypertensionMeta =
      const VerificationMeta('hypertension');
  @override
  late final GeneratedColumn<String> hypertension = GeneratedColumn<String>(
      'hypertension', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hyperlipidemiaMeta =
      const VerificationMeta('hyperlipidemia');
  @override
  late final GeneratedColumn<String> hyperlipidemia = GeneratedColumn<String>(
      'hyperlipidemia', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _diabetesMeta =
      const VerificationMeta('diabetes');
  @override
  late final GeneratedColumn<String> diabetes = GeneratedColumn<String>(
      'diabetes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [userIc, hypertension, hyperlipidemia, diabetes, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_data';
  @override
  VerificationContext validateIntegrity(Insertable<HistoryDataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_ic')) {
      context.handle(_userIcMeta,
          userIc.isAcceptableOrUnknown(data['user_ic']!, _userIcMeta));
    } else if (isInserting) {
      context.missing(_userIcMeta);
    }
    if (data.containsKey('hypertension')) {
      context.handle(
          _hypertensionMeta,
          hypertension.isAcceptableOrUnknown(
              data['hypertension']!, _hypertensionMeta));
    }
    if (data.containsKey('hyperlipidemia')) {
      context.handle(
          _hyperlipidemiaMeta,
          hyperlipidemia.isAcceptableOrUnknown(
              data['hyperlipidemia']!, _hyperlipidemiaMeta));
    }
    if (data.containsKey('diabetes')) {
      context.handle(_diabetesMeta,
          diabetes.isAcceptableOrUnknown(data['diabetes']!, _diabetesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userIc};
  @override
  HistoryDataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryDataData(
      userIc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_ic'])!,
      hypertension: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hypertension']),
      hyperlipidemia: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}hyperlipidemia']),
      diabetes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}diabetes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $HistoryDataTable createAlias(String alias) {
    return $HistoryDataTable(attachedDatabase, alias);
  }
}

class HistoryDataData extends DataClass implements Insertable<HistoryDataData> {
  final String userIc;
  final String? hypertension;
  final String? hyperlipidemia;
  final String? diabetes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const HistoryDataData(
      {required this.userIc,
      this.hypertension,
      this.hyperlipidemia,
      this.diabetes,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_ic'] = Variable<String>(userIc);
    if (!nullToAbsent || hypertension != null) {
      map['hypertension'] = Variable<String>(hypertension);
    }
    if (!nullToAbsent || hyperlipidemia != null) {
      map['hyperlipidemia'] = Variable<String>(hyperlipidemia);
    }
    if (!nullToAbsent || diabetes != null) {
      map['diabetes'] = Variable<String>(diabetes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  HistoryDataCompanion toCompanion(bool nullToAbsent) {
    return HistoryDataCompanion(
      userIc: Value(userIc),
      hypertension: hypertension == null && nullToAbsent
          ? const Value.absent()
          : Value(hypertension),
      hyperlipidemia: hyperlipidemia == null && nullToAbsent
          ? const Value.absent()
          : Value(hyperlipidemia),
      diabetes: diabetes == null && nullToAbsent
          ? const Value.absent()
          : Value(diabetes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory HistoryDataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryDataData(
      userIc: serializer.fromJson<String>(json['userIc']),
      hypertension: serializer.fromJson<String?>(json['hypertension']),
      hyperlipidemia: serializer.fromJson<String?>(json['hyperlipidemia']),
      diabetes: serializer.fromJson<String?>(json['diabetes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userIc': serializer.toJson<String>(userIc),
      'hypertension': serializer.toJson<String?>(hypertension),
      'hyperlipidemia': serializer.toJson<String?>(hyperlipidemia),
      'diabetes': serializer.toJson<String?>(diabetes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  HistoryDataData copyWith(
          {String? userIc,
          Value<String?> hypertension = const Value.absent(),
          Value<String?> hyperlipidemia = const Value.absent(),
          Value<String?> diabetes = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      HistoryDataData(
        userIc: userIc ?? this.userIc,
        hypertension:
            hypertension.present ? hypertension.value : this.hypertension,
        hyperlipidemia:
            hyperlipidemia.present ? hyperlipidemia.value : this.hyperlipidemia,
        diabetes: diabetes.present ? diabetes.value : this.diabetes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  HistoryDataData copyWithCompanion(HistoryDataCompanion data) {
    return HistoryDataData(
      userIc: data.userIc.present ? data.userIc.value : this.userIc,
      hypertension: data.hypertension.present
          ? data.hypertension.value
          : this.hypertension,
      hyperlipidemia: data.hyperlipidemia.present
          ? data.hyperlipidemia.value
          : this.hyperlipidemia,
      diabetes: data.diabetes.present ? data.diabetes.value : this.diabetes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryDataData(')
          ..write('userIc: $userIc, ')
          ..write('hypertension: $hypertension, ')
          ..write('hyperlipidemia: $hyperlipidemia, ')
          ..write('diabetes: $diabetes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userIc, hypertension, hyperlipidemia, diabetes, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryDataData &&
          other.userIc == this.userIc &&
          other.hypertension == this.hypertension &&
          other.hyperlipidemia == this.hyperlipidemia &&
          other.diabetes == this.diabetes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class HistoryDataCompanion extends UpdateCompanion<HistoryDataData> {
  final Value<String> userIc;
  final Value<String?> hypertension;
  final Value<String?> hyperlipidemia;
  final Value<String?> diabetes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const HistoryDataCompanion({
    this.userIc = const Value.absent(),
    this.hypertension = const Value.absent(),
    this.hyperlipidemia = const Value.absent(),
    this.diabetes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryDataCompanion.insert({
    required String userIc,
    this.hypertension = const Value.absent(),
    this.hyperlipidemia = const Value.absent(),
    this.diabetes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userIc = Value(userIc);
  static Insertable<HistoryDataData> custom({
    Expression<String>? userIc,
    Expression<String>? hypertension,
    Expression<String>? hyperlipidemia,
    Expression<String>? diabetes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userIc != null) 'user_ic': userIc,
      if (hypertension != null) 'hypertension': hypertension,
      if (hyperlipidemia != null) 'hyperlipidemia': hyperlipidemia,
      if (diabetes != null) 'diabetes': diabetes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryDataCompanion copyWith(
      {Value<String>? userIc,
      Value<String?>? hypertension,
      Value<String?>? hyperlipidemia,
      Value<String?>? diabetes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return HistoryDataCompanion(
      userIc: userIc ?? this.userIc,
      hypertension: hypertension ?? this.hypertension,
      hyperlipidemia: hyperlipidemia ?? this.hyperlipidemia,
      diabetes: diabetes ?? this.diabetes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userIc.present) {
      map['user_ic'] = Variable<String>(userIc.value);
    }
    if (hypertension.present) {
      map['hypertension'] = Variable<String>(hypertension.value);
    }
    if (hyperlipidemia.present) {
      map['hyperlipidemia'] = Variable<String>(hyperlipidemia.value);
    }
    if (diabetes.present) {
      map['diabetes'] = Variable<String>(diabetes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryDataCompanion(')
          ..write('userIc: $userIc, ')
          ..write('hypertension: $hypertension, ')
          ..write('hyperlipidemia: $hyperlipidemia, ')
          ..write('diabetes: $diabetes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AntropometriDataTable extends AntropometriData
    with TableInfo<$AntropometriDataTable, AntropometriDataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AntropometriDataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIcMeta = const VerificationMeta('userIc');
  @override
  late final GeneratedColumn<String> userIc = GeneratedColumn<String>(
      'user_ic', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bmiMeta = const VerificationMeta('bmi');
  @override
  late final GeneratedColumn<double> bmi = GeneratedColumn<double>(
      'bmi', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
      'weight', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
      'height', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [userIc, bmi, weight, height, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'antropometri_data';
  @override
  VerificationContext validateIntegrity(
      Insertable<AntropometriDataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_ic')) {
      context.handle(_userIcMeta,
          userIc.isAcceptableOrUnknown(data['user_ic']!, _userIcMeta));
    } else if (isInserting) {
      context.missing(_userIcMeta);
    }
    if (data.containsKey('bmi')) {
      context.handle(
          _bmiMeta, bmi.isAcceptableOrUnknown(data['bmi']!, _bmiMeta));
    }
    if (data.containsKey('weight')) {
      context.handle(_weightMeta,
          weight.isAcceptableOrUnknown(data['weight']!, _weightMeta));
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta,
          height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userIc};
  @override
  AntropometriDataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AntropometriDataData(
      userIc: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_ic'])!,
      bmi: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}bmi']),
      weight: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight']),
      height: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}height']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AntropometriDataTable createAlias(String alias) {
    return $AntropometriDataTable(attachedDatabase, alias);
  }
}

class AntropometriDataData extends DataClass
    implements Insertable<AntropometriDataData> {
  final String userIc;
  final double? bmi;
  final double? weight;
  final double? height;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AntropometriDataData(
      {required this.userIc,
      this.bmi,
      this.weight,
      this.height,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_ic'] = Variable<String>(userIc);
    if (!nullToAbsent || bmi != null) {
      map['bmi'] = Variable<double>(bmi);
    }
    if (!nullToAbsent || weight != null) {
      map['weight'] = Variable<double>(weight);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<double>(height);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AntropometriDataCompanion toCompanion(bool nullToAbsent) {
    return AntropometriDataCompanion(
      userIc: Value(userIc),
      bmi: bmi == null && nullToAbsent ? const Value.absent() : Value(bmi),
      weight:
          weight == null && nullToAbsent ? const Value.absent() : Value(weight),
      height:
          height == null && nullToAbsent ? const Value.absent() : Value(height),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AntropometriDataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AntropometriDataData(
      userIc: serializer.fromJson<String>(json['userIc']),
      bmi: serializer.fromJson<double?>(json['bmi']),
      weight: serializer.fromJson<double?>(json['weight']),
      height: serializer.fromJson<double?>(json['height']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userIc': serializer.toJson<String>(userIc),
      'bmi': serializer.toJson<double?>(bmi),
      'weight': serializer.toJson<double?>(weight),
      'height': serializer.toJson<double?>(height),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AntropometriDataData copyWith(
          {String? userIc,
          Value<double?> bmi = const Value.absent(),
          Value<double?> weight = const Value.absent(),
          Value<double?> height = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      AntropometriDataData(
        userIc: userIc ?? this.userIc,
        bmi: bmi.present ? bmi.value : this.bmi,
        weight: weight.present ? weight.value : this.weight,
        height: height.present ? height.value : this.height,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AntropometriDataData copyWithCompanion(AntropometriDataCompanion data) {
    return AntropometriDataData(
      userIc: data.userIc.present ? data.userIc.value : this.userIc,
      bmi: data.bmi.present ? data.bmi.value : this.bmi,
      weight: data.weight.present ? data.weight.value : this.weight,
      height: data.height.present ? data.height.value : this.height,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AntropometriDataData(')
          ..write('userIc: $userIc, ')
          ..write('bmi: $bmi, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userIc, bmi, weight, height, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AntropometriDataData &&
          other.userIc == this.userIc &&
          other.bmi == this.bmi &&
          other.weight == this.weight &&
          other.height == this.height &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AntropometriDataCompanion extends UpdateCompanion<AntropometriDataData> {
  final Value<String> userIc;
  final Value<double?> bmi;
  final Value<double?> weight;
  final Value<double?> height;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AntropometriDataCompanion({
    this.userIc = const Value.absent(),
    this.bmi = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AntropometriDataCompanion.insert({
    required String userIc,
    this.bmi = const Value.absent(),
    this.weight = const Value.absent(),
    this.height = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userIc = Value(userIc);
  static Insertable<AntropometriDataData> custom({
    Expression<String>? userIc,
    Expression<double>? bmi,
    Expression<double>? weight,
    Expression<double>? height,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userIc != null) 'user_ic': userIc,
      if (bmi != null) 'bmi': bmi,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AntropometriDataCompanion copyWith(
      {Value<String>? userIc,
      Value<double?>? bmi,
      Value<double?>? weight,
      Value<double?>? height,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return AntropometriDataCompanion(
      userIc: userIc ?? this.userIc,
      bmi: bmi ?? this.bmi,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userIc.present) {
      map['user_ic'] = Variable<String>(userIc.value);
    }
    if (bmi.present) {
      map['bmi'] = Variable<double>(bmi.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AntropometriDataCompanion(')
          ..write('userIc: $userIc, ')
          ..write('bmi: $bmi, ')
          ..write('weight: $weight, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $AssessmentsTable assessments = $AssessmentsTable(this);
  late final $MyMinddBreakdownTable myMinddBreakdown =
      $MyMinddBreakdownTable(this);
  late final $DemographicDataTable demographicData =
      $DemographicDataTable(this);
  late final $LifestyleDataTable lifestyleData = $LifestyleDataTable(this);
  late final $HistoryDataTable historyData = $HistoryDataTable(this);
  late final $AntropometriDataTable antropometriData =
      $AntropometriDataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        users,
        assessments,
        myMinddBreakdown,
        demographicData,
        lifestyleData,
        historyData,
        antropometriData
      ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String ic,
  Value<String?> gender,
  Value<int?> age,
  Value<DateTime> createdAt,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> ic,
  Value<String?> gender,
  Value<int?> age,
  Value<DateTime> createdAt,
  Value<bool> synced,
  Value<int> rowid,
});

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ic => $composableBuilder(
      column: $table.ic, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ic => $composableBuilder(
      column: $table.ic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ic =>
      $composableBuilder(column: $table.ic, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$UsersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UsersTable,
    User,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
    User,
    PrefetchHooks Function()> {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> ic = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<int?> age = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            ic: ic,
            gender: gender,
            age: age,
            createdAt: createdAt,
            synced: synced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String ic,
            Value<String?> gender = const Value.absent(),
            Value<int?> age = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            ic: ic,
            gender: gender,
            age: age,
            createdAt: createdAt,
            synced: synced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UsersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UsersTable,
    User,
    $$UsersTableFilterComposer,
    $$UsersTableOrderingComposer,
    $$UsersTableAnnotationComposer,
    $$UsersTableCreateCompanionBuilder,
    $$UsersTableUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
    User,
    PrefetchHooks Function()>;
typedef $$AssessmentsTableCreateCompanionBuilder = AssessmentsCompanion
    Function({
  required String id,
  required String userIc,
  required String kind,
  required double score,
  required double maxScore,
  Value<DateTime> createdAt,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$AssessmentsTableUpdateCompanionBuilder = AssessmentsCompanion
    Function({
  Value<String> id,
  Value<String> userIc,
  Value<String> kind,
  Value<double> score,
  Value<double> maxScore,
  Value<DateTime> createdAt,
  Value<bool> synced,
  Value<int> rowid,
});

class $$AssessmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AssessmentsTable> {
  $$AssessmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get maxScore => $composableBuilder(
      column: $table.maxScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$AssessmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssessmentsTable> {
  $$AssessmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get maxScore => $composableBuilder(
      column: $table.maxScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$AssessmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssessmentsTable> {
  $$AssessmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userIc =>
      $composableBuilder(column: $table.userIc, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<double> get maxScore =>
      $composableBuilder(column: $table.maxScore, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$AssessmentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssessmentsTable,
    Assessment,
    $$AssessmentsTableFilterComposer,
    $$AssessmentsTableOrderingComposer,
    $$AssessmentsTableAnnotationComposer,
    $$AssessmentsTableCreateCompanionBuilder,
    $$AssessmentsTableUpdateCompanionBuilder,
    (Assessment, BaseReferences<_$AppDatabase, $AssessmentsTable, Assessment>),
    Assessment,
    PrefetchHooks Function()> {
  $$AssessmentsTableTableManager(_$AppDatabase db, $AssessmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssessmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssessmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssessmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userIc = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<double> score = const Value.absent(),
            Value<double> maxScore = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssessmentsCompanion(
            id: id,
            userIc: userIc,
            kind: kind,
            score: score,
            maxScore: maxScore,
            createdAt: createdAt,
            synced: synced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userIc,
            required String kind,
            required double score,
            required double maxScore,
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssessmentsCompanion.insert(
            id: id,
            userIc: userIc,
            kind: kind,
            score: score,
            maxScore: maxScore,
            createdAt: createdAt,
            synced: synced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssessmentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssessmentsTable,
    Assessment,
    $$AssessmentsTableFilterComposer,
    $$AssessmentsTableOrderingComposer,
    $$AssessmentsTableAnnotationComposer,
    $$AssessmentsTableCreateCompanionBuilder,
    $$AssessmentsTableUpdateCompanionBuilder,
    (Assessment, BaseReferences<_$AppDatabase, $AssessmentsTable, Assessment>),
    Assessment,
    PrefetchHooks Function()>;
typedef $$MyMinddBreakdownTableCreateCompanionBuilder
    = MyMinddBreakdownCompanion Function({
  required String id,
  required String assessmentId,
  required String category,
  required double score,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$MyMinddBreakdownTableUpdateCompanionBuilder
    = MyMinddBreakdownCompanion Function({
  Value<String> id,
  Value<String> assessmentId,
  Value<String> category,
  Value<double> score,
  Value<bool> synced,
  Value<int> rowid,
});

class $$MyMinddBreakdownTableFilterComposer
    extends Composer<_$AppDatabase, $MyMinddBreakdownTable> {
  $$MyMinddBreakdownTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assessmentId => $composableBuilder(
      column: $table.assessmentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnFilters(column));
}

class $$MyMinddBreakdownTableOrderingComposer
    extends Composer<_$AppDatabase, $MyMinddBreakdownTable> {
  $$MyMinddBreakdownTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assessmentId => $composableBuilder(
      column: $table.assessmentId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get synced => $composableBuilder(
      column: $table.synced, builder: (column) => ColumnOrderings(column));
}

class $$MyMinddBreakdownTableAnnotationComposer
    extends Composer<_$AppDatabase, $MyMinddBreakdownTable> {
  $$MyMinddBreakdownTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assessmentId => $composableBuilder(
      column: $table.assessmentId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$MyMinddBreakdownTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MyMinddBreakdownTable,
    MyMinddBreakdownData,
    $$MyMinddBreakdownTableFilterComposer,
    $$MyMinddBreakdownTableOrderingComposer,
    $$MyMinddBreakdownTableAnnotationComposer,
    $$MyMinddBreakdownTableCreateCompanionBuilder,
    $$MyMinddBreakdownTableUpdateCompanionBuilder,
    (
      MyMinddBreakdownData,
      BaseReferences<_$AppDatabase, $MyMinddBreakdownTable,
          MyMinddBreakdownData>
    ),
    MyMinddBreakdownData,
    PrefetchHooks Function()> {
  $$MyMinddBreakdownTableTableManager(
      _$AppDatabase db, $MyMinddBreakdownTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MyMinddBreakdownTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MyMinddBreakdownTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MyMinddBreakdownTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> assessmentId = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double> score = const Value.absent(),
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MyMinddBreakdownCompanion(
            id: id,
            assessmentId: assessmentId,
            category: category,
            score: score,
            synced: synced,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String assessmentId,
            required String category,
            required double score,
            Value<bool> synced = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MyMinddBreakdownCompanion.insert(
            id: id,
            assessmentId: assessmentId,
            category: category,
            score: score,
            synced: synced,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MyMinddBreakdownTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MyMinddBreakdownTable,
    MyMinddBreakdownData,
    $$MyMinddBreakdownTableFilterComposer,
    $$MyMinddBreakdownTableOrderingComposer,
    $$MyMinddBreakdownTableAnnotationComposer,
    $$MyMinddBreakdownTableCreateCompanionBuilder,
    $$MyMinddBreakdownTableUpdateCompanionBuilder,
    (
      MyMinddBreakdownData,
      BaseReferences<_$AppDatabase, $MyMinddBreakdownTable,
          MyMinddBreakdownData>
    ),
    MyMinddBreakdownData,
    PrefetchHooks Function()>;
typedef $$DemographicDataTableCreateCompanionBuilder = DemographicDataCompanion
    Function({
  required String userIc,
  Value<String?> gender,
  Value<String?> maritalStatus,
  Value<int?> educationYears,
  Value<String?> educationLevel,
  Value<double?> householdIncome,
  Value<String?> phoneNumber,
  Value<String?> workingStatus,
  Value<String?> state,
  Value<String?> district,
  Value<String?> race,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$DemographicDataTableUpdateCompanionBuilder = DemographicDataCompanion
    Function({
  Value<String> userIc,
  Value<String?> gender,
  Value<String?> maritalStatus,
  Value<int?> educationYears,
  Value<String?> educationLevel,
  Value<double?> householdIncome,
  Value<String?> phoneNumber,
  Value<String?> workingStatus,
  Value<String?> state,
  Value<String?> district,
  Value<String?> race,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$DemographicDataTableFilterComposer
    extends Composer<_$AppDatabase, $DemographicDataTable> {
  $$DemographicDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get maritalStatus => $composableBuilder(
      column: $table.maritalStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get educationYears => $composableBuilder(
      column: $table.educationYears,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get educationLevel => $composableBuilder(
      column: $table.educationLevel,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get householdIncome => $composableBuilder(
      column: $table.householdIncome,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get workingStatus => $composableBuilder(
      column: $table.workingStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get district => $composableBuilder(
      column: $table.district, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get race => $composableBuilder(
      column: $table.race, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$DemographicDataTableOrderingComposer
    extends Composer<_$AppDatabase, $DemographicDataTable> {
  $$DemographicDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get maritalStatus => $composableBuilder(
      column: $table.maritalStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get educationYears => $composableBuilder(
      column: $table.educationYears,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get educationLevel => $composableBuilder(
      column: $table.educationLevel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get householdIncome => $composableBuilder(
      column: $table.householdIncome,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get workingStatus => $composableBuilder(
      column: $table.workingStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get district => $composableBuilder(
      column: $table.district, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get race => $composableBuilder(
      column: $table.race, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$DemographicDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $DemographicDataTable> {
  $$DemographicDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userIc =>
      $composableBuilder(column: $table.userIc, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get maritalStatus => $composableBuilder(
      column: $table.maritalStatus, builder: (column) => column);

  GeneratedColumn<int> get educationYears => $composableBuilder(
      column: $table.educationYears, builder: (column) => column);

  GeneratedColumn<String> get educationLevel => $composableBuilder(
      column: $table.educationLevel, builder: (column) => column);

  GeneratedColumn<double> get householdIncome => $composableBuilder(
      column: $table.householdIncome, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get workingStatus => $composableBuilder(
      column: $table.workingStatus, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<String> get race =>
      $composableBuilder(column: $table.race, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DemographicDataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DemographicDataTable,
    DemographicDataData,
    $$DemographicDataTableFilterComposer,
    $$DemographicDataTableOrderingComposer,
    $$DemographicDataTableAnnotationComposer,
    $$DemographicDataTableCreateCompanionBuilder,
    $$DemographicDataTableUpdateCompanionBuilder,
    (
      DemographicDataData,
      BaseReferences<_$AppDatabase, $DemographicDataTable, DemographicDataData>
    ),
    DemographicDataData,
    PrefetchHooks Function()> {
  $$DemographicDataTableTableManager(
      _$AppDatabase db, $DemographicDataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DemographicDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DemographicDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DemographicDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userIc = const Value.absent(),
            Value<String?> gender = const Value.absent(),
            Value<String?> maritalStatus = const Value.absent(),
            Value<int?> educationYears = const Value.absent(),
            Value<String?> educationLevel = const Value.absent(),
            Value<double?> householdIncome = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> workingStatus = const Value.absent(),
            Value<String?> state = const Value.absent(),
            Value<String?> district = const Value.absent(),
            Value<String?> race = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DemographicDataCompanion(
            userIc: userIc,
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
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userIc,
            Value<String?> gender = const Value.absent(),
            Value<String?> maritalStatus = const Value.absent(),
            Value<int?> educationYears = const Value.absent(),
            Value<String?> educationLevel = const Value.absent(),
            Value<double?> householdIncome = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> workingStatus = const Value.absent(),
            Value<String?> state = const Value.absent(),
            Value<String?> district = const Value.absent(),
            Value<String?> race = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DemographicDataCompanion.insert(
            userIc: userIc,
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
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DemographicDataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DemographicDataTable,
    DemographicDataData,
    $$DemographicDataTableFilterComposer,
    $$DemographicDataTableOrderingComposer,
    $$DemographicDataTableAnnotationComposer,
    $$DemographicDataTableCreateCompanionBuilder,
    $$DemographicDataTableUpdateCompanionBuilder,
    (
      DemographicDataData,
      BaseReferences<_$AppDatabase, $DemographicDataTable, DemographicDataData>
    ),
    DemographicDataData,
    PrefetchHooks Function()>;
typedef $$LifestyleDataTableCreateCompanionBuilder = LifestyleDataCompanion
    Function({
  required String userIc,
  Value<String?> smokingStatus,
  Value<String?> alcoholConsumption,
  Value<String?> socialActivity,
  Value<String?> physicalActivity,
  Value<double?> socialActivityScore,
  Value<String?> physicalActivityCategory,
  Value<double?> physicalActivityScore,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$LifestyleDataTableUpdateCompanionBuilder = LifestyleDataCompanion
    Function({
  Value<String> userIc,
  Value<String?> smokingStatus,
  Value<String?> alcoholConsumption,
  Value<String?> socialActivity,
  Value<String?> physicalActivity,
  Value<double?> socialActivityScore,
  Value<String?> physicalActivityCategory,
  Value<double?> physicalActivityScore,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$LifestyleDataTableFilterComposer
    extends Composer<_$AppDatabase, $LifestyleDataTable> {
  $$LifestyleDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smokingStatus => $composableBuilder(
      column: $table.smokingStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get alcoholConsumption => $composableBuilder(
      column: $table.alcoholConsumption,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get socialActivity => $composableBuilder(
      column: $table.socialActivity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get physicalActivity => $composableBuilder(
      column: $table.physicalActivity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get socialActivityScore => $composableBuilder(
      column: $table.socialActivityScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get physicalActivityCategory => $composableBuilder(
      column: $table.physicalActivityCategory,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get physicalActivityScore => $composableBuilder(
      column: $table.physicalActivityScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$LifestyleDataTableOrderingComposer
    extends Composer<_$AppDatabase, $LifestyleDataTable> {
  $$LifestyleDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smokingStatus => $composableBuilder(
      column: $table.smokingStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get alcoholConsumption => $composableBuilder(
      column: $table.alcoholConsumption,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get socialActivity => $composableBuilder(
      column: $table.socialActivity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get physicalActivity => $composableBuilder(
      column: $table.physicalActivity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get socialActivityScore => $composableBuilder(
      column: $table.socialActivityScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get physicalActivityCategory => $composableBuilder(
      column: $table.physicalActivityCategory,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get physicalActivityScore => $composableBuilder(
      column: $table.physicalActivityScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$LifestyleDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $LifestyleDataTable> {
  $$LifestyleDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userIc =>
      $composableBuilder(column: $table.userIc, builder: (column) => column);

  GeneratedColumn<String> get smokingStatus => $composableBuilder(
      column: $table.smokingStatus, builder: (column) => column);

  GeneratedColumn<String> get alcoholConsumption => $composableBuilder(
      column: $table.alcoholConsumption, builder: (column) => column);

  GeneratedColumn<String> get socialActivity => $composableBuilder(
      column: $table.socialActivity, builder: (column) => column);

  GeneratedColumn<String> get physicalActivity => $composableBuilder(
      column: $table.physicalActivity, builder: (column) => column);

  GeneratedColumn<double> get socialActivityScore => $composableBuilder(
      column: $table.socialActivityScore, builder: (column) => column);

  GeneratedColumn<String> get physicalActivityCategory => $composableBuilder(
      column: $table.physicalActivityCategory, builder: (column) => column);

  GeneratedColumn<double> get physicalActivityScore => $composableBuilder(
      column: $table.physicalActivityScore, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LifestyleDataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LifestyleDataTable,
    LifestyleDataData,
    $$LifestyleDataTableFilterComposer,
    $$LifestyleDataTableOrderingComposer,
    $$LifestyleDataTableAnnotationComposer,
    $$LifestyleDataTableCreateCompanionBuilder,
    $$LifestyleDataTableUpdateCompanionBuilder,
    (
      LifestyleDataData,
      BaseReferences<_$AppDatabase, $LifestyleDataTable, LifestyleDataData>
    ),
    LifestyleDataData,
    PrefetchHooks Function()> {
  $$LifestyleDataTableTableManager(_$AppDatabase db, $LifestyleDataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LifestyleDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LifestyleDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LifestyleDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userIc = const Value.absent(),
            Value<String?> smokingStatus = const Value.absent(),
            Value<String?> alcoholConsumption = const Value.absent(),
            Value<String?> socialActivity = const Value.absent(),
            Value<String?> physicalActivity = const Value.absent(),
            Value<double?> socialActivityScore = const Value.absent(),
            Value<String?> physicalActivityCategory = const Value.absent(),
            Value<double?> physicalActivityScore = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LifestyleDataCompanion(
            userIc: userIc,
            smokingStatus: smokingStatus,
            alcoholConsumption: alcoholConsumption,
            socialActivity: socialActivity,
            physicalActivity: physicalActivity,
            socialActivityScore: socialActivityScore,
            physicalActivityCategory: physicalActivityCategory,
            physicalActivityScore: physicalActivityScore,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userIc,
            Value<String?> smokingStatus = const Value.absent(),
            Value<String?> alcoholConsumption = const Value.absent(),
            Value<String?> socialActivity = const Value.absent(),
            Value<String?> physicalActivity = const Value.absent(),
            Value<double?> socialActivityScore = const Value.absent(),
            Value<String?> physicalActivityCategory = const Value.absent(),
            Value<double?> physicalActivityScore = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LifestyleDataCompanion.insert(
            userIc: userIc,
            smokingStatus: smokingStatus,
            alcoholConsumption: alcoholConsumption,
            socialActivity: socialActivity,
            physicalActivity: physicalActivity,
            socialActivityScore: socialActivityScore,
            physicalActivityCategory: physicalActivityCategory,
            physicalActivityScore: physicalActivityScore,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LifestyleDataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LifestyleDataTable,
    LifestyleDataData,
    $$LifestyleDataTableFilterComposer,
    $$LifestyleDataTableOrderingComposer,
    $$LifestyleDataTableAnnotationComposer,
    $$LifestyleDataTableCreateCompanionBuilder,
    $$LifestyleDataTableUpdateCompanionBuilder,
    (
      LifestyleDataData,
      BaseReferences<_$AppDatabase, $LifestyleDataTable, LifestyleDataData>
    ),
    LifestyleDataData,
    PrefetchHooks Function()>;
typedef $$HistoryDataTableCreateCompanionBuilder = HistoryDataCompanion
    Function({
  required String userIc,
  Value<String?> hypertension,
  Value<String?> hyperlipidemia,
  Value<String?> diabetes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$HistoryDataTableUpdateCompanionBuilder = HistoryDataCompanion
    Function({
  Value<String> userIc,
  Value<String?> hypertension,
  Value<String?> hyperlipidemia,
  Value<String?> diabetes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$HistoryDataTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryDataTable> {
  $$HistoryDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hypertension => $composableBuilder(
      column: $table.hypertension, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hyperlipidemia => $composableBuilder(
      column: $table.hyperlipidemia,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get diabetes => $composableBuilder(
      column: $table.diabetes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$HistoryDataTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryDataTable> {
  $$HistoryDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hypertension => $composableBuilder(
      column: $table.hypertension,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hyperlipidemia => $composableBuilder(
      column: $table.hyperlipidemia,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get diabetes => $composableBuilder(
      column: $table.diabetes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$HistoryDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryDataTable> {
  $$HistoryDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userIc =>
      $composableBuilder(column: $table.userIc, builder: (column) => column);

  GeneratedColumn<String> get hypertension => $composableBuilder(
      column: $table.hypertension, builder: (column) => column);

  GeneratedColumn<String> get hyperlipidemia => $composableBuilder(
      column: $table.hyperlipidemia, builder: (column) => column);

  GeneratedColumn<String> get diabetes =>
      $composableBuilder(column: $table.diabetes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$HistoryDataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HistoryDataTable,
    HistoryDataData,
    $$HistoryDataTableFilterComposer,
    $$HistoryDataTableOrderingComposer,
    $$HistoryDataTableAnnotationComposer,
    $$HistoryDataTableCreateCompanionBuilder,
    $$HistoryDataTableUpdateCompanionBuilder,
    (
      HistoryDataData,
      BaseReferences<_$AppDatabase, $HistoryDataTable, HistoryDataData>
    ),
    HistoryDataData,
    PrefetchHooks Function()> {
  $$HistoryDataTableTableManager(_$AppDatabase db, $HistoryDataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userIc = const Value.absent(),
            Value<String?> hypertension = const Value.absent(),
            Value<String?> hyperlipidemia = const Value.absent(),
            Value<String?> diabetes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HistoryDataCompanion(
            userIc: userIc,
            hypertension: hypertension,
            hyperlipidemia: hyperlipidemia,
            diabetes: diabetes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userIc,
            Value<String?> hypertension = const Value.absent(),
            Value<String?> hyperlipidemia = const Value.absent(),
            Value<String?> diabetes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HistoryDataCompanion.insert(
            userIc: userIc,
            hypertension: hypertension,
            hyperlipidemia: hyperlipidemia,
            diabetes: diabetes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HistoryDataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HistoryDataTable,
    HistoryDataData,
    $$HistoryDataTableFilterComposer,
    $$HistoryDataTableOrderingComposer,
    $$HistoryDataTableAnnotationComposer,
    $$HistoryDataTableCreateCompanionBuilder,
    $$HistoryDataTableUpdateCompanionBuilder,
    (
      HistoryDataData,
      BaseReferences<_$AppDatabase, $HistoryDataTable, HistoryDataData>
    ),
    HistoryDataData,
    PrefetchHooks Function()>;
typedef $$AntropometriDataTableCreateCompanionBuilder
    = AntropometriDataCompanion Function({
  required String userIc,
  Value<double?> bmi,
  Value<double?> weight,
  Value<double?> height,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$AntropometriDataTableUpdateCompanionBuilder
    = AntropometriDataCompanion Function({
  Value<String> userIc,
  Value<double?> bmi,
  Value<double?> weight,
  Value<double?> height,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$AntropometriDataTableFilterComposer
    extends Composer<_$AppDatabase, $AntropometriDataTable> {
  $$AntropometriDataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get bmi => $composableBuilder(
      column: $table.bmi, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$AntropometriDataTableOrderingComposer
    extends Composer<_$AppDatabase, $AntropometriDataTable> {
  $$AntropometriDataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userIc => $composableBuilder(
      column: $table.userIc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get bmi => $composableBuilder(
      column: $table.bmi, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$AntropometriDataTableAnnotationComposer
    extends Composer<_$AppDatabase, $AntropometriDataTable> {
  $$AntropometriDataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userIc =>
      $composableBuilder(column: $table.userIc, builder: (column) => column);

  GeneratedColumn<double> get bmi =>
      $composableBuilder(column: $table.bmi, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AntropometriDataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AntropometriDataTable,
    AntropometriDataData,
    $$AntropometriDataTableFilterComposer,
    $$AntropometriDataTableOrderingComposer,
    $$AntropometriDataTableAnnotationComposer,
    $$AntropometriDataTableCreateCompanionBuilder,
    $$AntropometriDataTableUpdateCompanionBuilder,
    (
      AntropometriDataData,
      BaseReferences<_$AppDatabase, $AntropometriDataTable,
          AntropometriDataData>
    ),
    AntropometriDataData,
    PrefetchHooks Function()> {
  $$AntropometriDataTableTableManager(
      _$AppDatabase db, $AntropometriDataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AntropometriDataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AntropometriDataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AntropometriDataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userIc = const Value.absent(),
            Value<double?> bmi = const Value.absent(),
            Value<double?> weight = const Value.absent(),
            Value<double?> height = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AntropometriDataCompanion(
            userIc: userIc,
            bmi: bmi,
            weight: weight,
            height: height,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userIc,
            Value<double?> bmi = const Value.absent(),
            Value<double?> weight = const Value.absent(),
            Value<double?> height = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AntropometriDataCompanion.insert(
            userIc: userIc,
            bmi: bmi,
            weight: weight,
            height: height,
            createdAt: createdAt,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AntropometriDataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AntropometriDataTable,
    AntropometriDataData,
    $$AntropometriDataTableFilterComposer,
    $$AntropometriDataTableOrderingComposer,
    $$AntropometriDataTableAnnotationComposer,
    $$AntropometriDataTableCreateCompanionBuilder,
    $$AntropometriDataTableUpdateCompanionBuilder,
    (
      AntropometriDataData,
      BaseReferences<_$AppDatabase, $AntropometriDataTable,
          AntropometriDataData>
    ),
    AntropometriDataData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$AssessmentsTableTableManager get assessments =>
      $$AssessmentsTableTableManager(_db, _db.assessments);
  $$MyMinddBreakdownTableTableManager get myMinddBreakdown =>
      $$MyMinddBreakdownTableTableManager(_db, _db.myMinddBreakdown);
  $$DemographicDataTableTableManager get demographicData =>
      $$DemographicDataTableTableManager(_db, _db.demographicData);
  $$LifestyleDataTableTableManager get lifestyleData =>
      $$LifestyleDataTableTableManager(_db, _db.lifestyleData);
  $$HistoryDataTableTableManager get historyData =>
      $$HistoryDataTableTableManager(_db, _db.historyData);
  $$AntropometriDataTableTableManager get antropometriData =>
      $$AntropometriDataTableTableManager(_db, _db.antropometriData);
}
