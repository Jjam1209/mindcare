import 'package:flutter/material.dart';
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/firebase_service.dart';
import '../widgets/main_bottom_nav.dart';

class ProfilePage extends StatefulWidget {
  static const String routeName = '/profile';

  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  DemographicDataData? _demographic;
  LifestyleDataData? _lifestyle;
  HistoryDataData? _history;
  AntropometriDataData? _antropometri;
  double? _myMinddScore;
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

      // Load from local database first
      _user = await db.getUserByIc(ic);
      _demographic = await db.getDemographicData(ic);
      _lifestyle = await db.getLifestyleData(ic);
      _history = await db.getHistoryData(ic);
      _antropometri = await db.getAntropometriData(ic);
      _myMinddScore = await _latestMinddScore(db, ic);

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
                '✅ Demographic synced: phone=${_demographic?.phoneNumber}, working=${_demographic?.workingStatus}, state=${_demographic?.state}, district=${_demographic?.district}');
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

      setState(() => _loading = false);
    } catch (e) {
      print('Error loading profile data: $e');
      setState(() => _loading = false);
    }
  }

  Future<double?> _latestMinddScore(AppDatabase db, String ic) async {
    try {
      final assessments = await db.listAssessments(ic);
      for (final row in assessments) {
        if (row.assessment.kind == 'MYMINDD') return row.assessment.score;
      }
    } catch (_) {}
    return CollectedData.myMindDietScore;
  }

  String _scoreNumber(double score) {
    if (score == score.roundToDouble()) return score.round().toString();
    return score.toStringAsFixed(1);
  }

  Widget _minddScore() {
    final score = _myMinddScore;
    final ratio = score == null ? 0.0 : (score / 11).clamp(0.0, 1.0);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2F7EAB),
            Color(0xFF3AA48F),
            Color(0xFFE0A35A),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3AA48F).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            L10n.of().yourMyMinddScore,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          if (score == null)
            Text(
              L10n.of().t('Not taken yet', 'Belum diambil'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            )
          else ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: _scoreNumber(score),
                    style: const TextStyle(
                      fontSize: 42,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const TextSpan(
                    text: ' / 11',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFFFF3D6),
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 14,
                backgroundColor: Colors.white.withValues(alpha: 0.35),
                color: const Color(0xFFFFE08A),
              ),
            ),
          ],
        ],
      ),
    );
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

  String? get _gender =>
      _user?.gender ?? _demographic?.gender ?? ProgressState.calculatedGender;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF14384F);
    const brand = Color(0xFF3085B0);
    final gender = _gender;
    final avatarColor = gender == 'Female'
        ? const Color(0xFFC45C7A)
        : gender == 'Male'
            ? brand
            : const Color(0xFF3AA48F);
    final avatarIcon = gender == 'Female'
        ? Icons.woman_rounded
        : gender == 'Male'
            ? Icons.man_rounded
            : Icons.person_rounded;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final avatarSize = (screenWidth * 0.32).clamp(96.0, 132.0);
    final hasMeasures = _antropometri?.bmi != null ||
        _antropometri?.weight != null ||
        _antropometri?.height != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FA),
      appBar: AppBar(
        title: Text(
          L10n.of().profileTitle,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 26,
            color: ink,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: const Color(0xFFF3F7FA),
        foregroundColor: ink,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE6EEF2)),
                  boxShadow: [
                    BoxShadow(
                      color: brand.withValues(alpha: 0.1),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: avatarColor.withValues(alpha: 0.12),
                        boxShadow: [
                          BoxShadow(
                            color: avatarColor.withValues(alpha: 0.22),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Icon(
                          avatarIcon,
                          size: avatarSize * 0.56,
                          color: avatarColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_loading)
                      const CircularProgressIndicator(color: brand)
                    else ...[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _user?.ic ?? L10n.of().user,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: ink,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (_user?.age != null)
                            _IdentityChip(
                              label: '${L10n.of().ageLabel} ${_user!.age}',
                            ),
                          _IdentityChip(
                            label: L10n.of().translateGender(gender),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _minddScore(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Section(
                icon: Icons.person_outline_rounded,
                title: L10n.of().personalInformation,
                iconColor: brand,
                children: [
                  _Item(
                    icon: Icons.credit_card_outlined,
                    label: L10n.of().icNumberLabel,
                    value: _user?.ic ?? '—',
                    tint: brand,
                  ),
                  _Item(
                    icon: Icons.cake_outlined,
                    label: L10n.of().ageLabel,
                    value: _user?.age != null ? '${_user!.age}' : '—',
                    tint: brand,
                  ),
                  _Item(
                    icon: avatarIcon,
                    label: L10n.of().genderLabel,
                    value: L10n.of().translateGender(gender),
                    tint: brand,
                  ),
                  _Item(
                    icon: Icons.phone_outlined,
                    label: L10n.of().phoneNumberLabel,
                    value: _demographic?.phoneNumber ?? L10n.of().notProvided,
                    tint: brand,
                  ),
                  _Item(
                    icon: Icons.work_outline_rounded,
                    label: L10n.of().workingStatusLabel,
                    value: L10n.of()
                        .translateWorkingStatus(_demographic?.workingStatus),
                    tint: brand,
                  ),
                  if (_demographic?.race != null)
                    _Item(
                      icon: Icons.people_outline_rounded,
                      label: L10n.of().raceLabel,
                      value: L10n.of().translateRace(_demographic!.race),
                      tint: brand,
                    ),
                  if (_demographic?.maritalStatus != null)
                    _Item(
                      icon: Icons.favorite_outline_rounded,
                      label: L10n.of().maritalStatusLabel,
                      value: L10n.of().translateMaritalStatus(
                          _demographic!.maritalStatus),
                      tint: brand,
                    ),
                  if (_demographic?.educationLevel != null)
                    _Item(
                      icon: Icons.school_outlined,
                      label: L10n.of().educationLabel,
                      value: L10n.of().translateEducationLevel(
                          _demographic!.educationLevel),
                      tint: brand,
                    ),
                  if (_demographic?.educationYears != null)
                    _Item(
                      icon: Icons.calendar_today_outlined,
                      label: L10n.of().educationYearsLabel,
                      value: '${_demographic!.educationYears}',
                      tint: brand,
                    ),
                  _Item(
                    icon: Icons.location_on_outlined,
                    label: L10n.of().stateLabel,
                    value: _demographic?.state ?? L10n.of().notProvided,
                    tint: brand,
                  ),
                  _Item(
                    icon: Icons.location_city_outlined,
                    label: L10n.of().districtLabel,
                    value: _demographic?.district ?? L10n.of().notProvided,
                    tint: brand,
                  ),
                  if (_demographic?.householdIncome != null)
                    _Item(
                      icon: Icons.payments_outlined,
                      label: L10n.of().householdIncomeLabel,
                      value:
                          'RM ${_demographic!.householdIncome!.toStringAsFixed(0)}',
                      tint: brand,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _Section(
                icon: Icons.directions_walk_rounded,
                title: L10n.of().lifestyleLabel,
                iconColor: const Color(0xFF3AA48F),
                children: [
                  _Item(
                    icon: Icons.directions_run_rounded,
                    label: L10n.of().physicalActivityLabel,
                    value: L10n.of()
                        .translateActivityLevel(_lifestyle?.physicalActivity),
                    tint: const Color(0xFF3AA48F),
                  ),
                  if (_lifestyle?.physicalActivityScore != null)
                    _Item(
                      icon: Icons.speed_rounded,
                      label: L10n.of().physicalActivityScore,
                      value: _lifestyle!.physicalActivityScore!
                          .toStringAsFixed(1),
                      tint: const Color(0xFF3AA48F),
                    ),
                  _Item(
                    icon: Icons.groups_outlined,
                    label: L10n.of().socialActivityLabel,
                    value: L10n.of()
                        .translateActivityLevel(_lifestyle?.socialActivity),
                    tint: const Color(0xFF3AA48F),
                  ),
                  if (_lifestyle?.socialActivityScore != null)
                    _Item(
                      icon: Icons.star_outline_rounded,
                      label: L10n.of().socialActivityScore,
                      value:
                          _lifestyle!.socialActivityScore!.toStringAsFixed(1),
                      tint: const Color(0xFF3AA48F),
                    ),
                  if (_lifestyle?.smokingStatus != null)
                    _Item(
                      icon: Icons.smoke_free_rounded,
                      label: L10n.of().smokingLabel,
                      value: L10n.of()
                          .translateSmokingStatus(_lifestyle!.smokingStatus),
                      tint: const Color(0xFF3AA48F),
                    ),
                  if (_lifestyle?.alcoholConsumption != null)
                    _Item(
                      icon: Icons.no_drinks_rounded,
                      label: L10n.of().alcoholLabel,
                      value: L10n.of().translateAlcoholConsumption(
                          _lifestyle!.alcoholConsumption),
                      tint: const Color(0xFF3AA48F),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _Section(
                icon: Icons.favorite_rounded,
                title: L10n.of().healthSummary,
                iconColor: const Color(0xFFC45C6A),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      L10n.of().t(
                        'Your measurements and health history.',
                        'Ukuran badan dan sejarah kesihatan anda.',
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF5A6F7C),
                      ),
                    ),
                  ),
                  if (hasMeasures)
                    _MeasureStrip(
                      bmi: _antropometri?.bmi?.toStringAsFixed(1),
                      bmiNote: _antropometri?.bmi == null
                          ? null
                          : L10n.of().translateBMICategory(
                              _getBMICategory(_antropometri!.bmi!),
                            ),
                      weight: _antropometri?.weight == null
                          ? null
                          : _antropometri!.weight!.toStringAsFixed(1),
                      height: _antropometri?.height == null
                          ? null
                          : _antropometri!.height!.toStringAsFixed(1),
                      bmiLabel: L10n.of().bmiLabel,
                      weightLabel: L10n.of().weightLabel,
                      heightLabel: L10n.of().heightLabel,
                    ),
                  if (_history != null) ...[
                    if (_history!.hypertension != null)
                      _HealthFlag(
                        icon: Icons.monitor_heart_rounded,
                        label: L10n.of().hypertensionLabel,
                        answer: _history!.hypertension!,
                      ),
                    if (_history!.hyperlipidemia != null)
                      _HealthFlag(
                        icon: Icons.water_drop_rounded,
                        label: L10n.of().hyperlipidemiaLabel,
                        answer: _history!.hyperlipidemia!,
                      ),
                    if (_history!.diabetes != null)
                      _HealthFlag(
                        icon: Icons.bloodtype_rounded,
                        label: L10n.of().diabetesLabel,
                        answer: _history!.diabetes!,
                      ),
                  ] else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF6F7),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          L10n.of().completeHealthHistory,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF14384F),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            ),
          ),
          const MainBottomNav(currentIndex: 4),
        ],
      ),
    );
  }
}

class _IdentityChip extends StatelessWidget {
  final String label;

  const _IdentityChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Color(0xFF3085B0),
        ),
      ),
    );
  }
}

class _MeasureStrip extends StatelessWidget {
  final String? bmi;
  final String? bmiNote;
  final String? weight;
  final String? height;
  final String bmiLabel;
  final String weightLabel;
  final String heightLabel;

  const _MeasureStrip({
    required this.bmi,
    required this.bmiNote,
    required this.weight,
    required this.height,
    required this.bmiLabel,
    required this.weightLabel,
    required this.heightLabel,
  });

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _MeasureTile(
        label: bmiLabel,
        value: bmi ?? '—',
        note: bmiNote,
        icon: Icons.monitor_weight_rounded,
        tint: const Color(0xFF3085B0),
      ),
      _MeasureTile(
        label: weightLabel,
        value: weight ?? '—',
        note: weight == null ? null : 'kg',
        icon: Icons.scale_rounded,
        tint: const Color(0xFF3AA48F),
      ),
      _MeasureTile(
        label: heightLabel,
        value: height ?? '—',
        note: height == null ? null : 'cm',
        icon: Icons.height_rounded,
        tint: const Color(0xFFE09A3E),
      ),
    ];
    return Column(
      children: [
        for (final tile in tiles) tile,
      ],
    );
  }
}

class _MeasureTile extends StatelessWidget {
  final String label;
  final String value;
  final String? note;
  final IconData icon;
  final Color tint;

  const _MeasureTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final detail = note == null ? value : '$value $note';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: tint, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF14384F),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                detail,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthFlag extends StatelessWidget {
  final IconData icon;
  final String label;
  final String answer;

  const _HealthFlag({
    required this.icon,
    required this.label,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final yes = answer == 'Yes';
    final tint = yes ? const Color(0xFFC45C6A) : const Color(0xFF2E8B6A);
    final wash = yes ? const Color(0xFFFFF1F3) : const Color(0xFFE8F6F1);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: wash,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: tint, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF14384F),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                L10n.of().translateHealthCondition(answer),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final List<Widget> children;

  const _Section({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6EEF2)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3085B0).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF14384F),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE6EEF2)),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: Color(0xFFF0F4F7)),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  const _Item({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final missing = value == '—' || value == L10n.of().notProvided;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 24, color: tint),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5A6F7C),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: missing
                        ? const Color(0xFF5A6F7C)
                        : const Color(0xFF14384F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
