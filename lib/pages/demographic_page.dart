import 'package:flutter/material.dart';
import '../utils/l10n.dart';
import '../utils/test_state.dart' show ProgressState, CollectedData;
import '../data/local/db.dart';
import '../services/database_service.dart';

class DemographicPage extends StatefulWidget {
  static const String routeName = '/demographic';
  final String? icNumber;

  const DemographicPage({super.key, this.icNumber});

  @override
  State<DemographicPage> createState() => _DemographicPageState();
}

class _DemographicPageState extends State<DemographicPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _householdIncomeController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String? _gender; // Jantina
  String? _race; // Race
  String? _maritalStatus; // Status_Perkahwinan
  int? _educationYears; // Tahun_Pendidikan
  String? _educationLevel; // Taraf_Pendidikan
  String? _workingStatus; // Bekerja: Yes/No
  String? _stateChoice; // Malaysia state
  String? _districtChoice; // District, depends on state

  // Malaysia States -> Districts (representative lists)
  static const Map<String, List<String>> stateToDistricts = {
    'Johor': [
      'Johor Bahru',
      'Batu Pahat',
      'Kluang',
      'Kulai',
      'Mersing',
      'Muar',
      'Pontian',
      'Segamat',
      'Tangkak',
      'Kota Tinggi'
    ],
    'Kedah': [
      'Alor Setar',
      'Baling',
      'Kulim',
      'Kubang Pasu',
      'Langkawi',
      'Sik',
      'Yan',
      'Pendang',
      'Padang Terap',
      'Pokok Sena'
    ],
    'Kelantan': [
      'Kota Bharu',
      'Bachok',
      'Pasir Mas',
      'Pasir Puteh',
      'Tanah Merah',
      'Tumpat',
      'Gua Musang',
      'Jeli',
      'Kuala Krai',
      'Machang'
    ],
    'Melaka': ['Melaka Tengah', 'Alor Gajah', 'Jasin'],
    'Negeri Sembilan': [
      'Seremban',
      'Jempol',
      'Tampin',
      'Port Dickson',
      'Jelebu',
      'Kuala Pilah',
      'Rembau'
    ],
    'Pahang': [
      'Kuantan',
      'Bentong',
      'Bera',
      'Cameron Highlands',
      'Jerantut',
      'Lipis',
      'Maran',
      'Pekan',
      'Raub',
      'Rompin',
      'Temerloh'
    ],
    'Perak': [
      'Ipoh',
      'Bagan Datuk',
      'Batang Padang',
      'Hilir Perak',
      'Hulu Perak',
      'Kampar',
      'Kerian',
      'Kinta',
      'Kuala Kangsar',
      'Larut Matang & Selama',
      'Manjung',
      'Muallim',
      'Perak Tengah'
    ],
    'Perlis': ['Kangar', 'Arau', 'Padang Besar'],
    'Pulau Pinang': [
      'Timur Laut',
      'Barat Daya',
      'Seberang Perai Utara',
      'Seberang Perai Tengah',
      'Seberang Perai Selatan'
    ],
    'Sabah': [
      'Kota Kinabalu',
      'Beaufort',
      'Beluran',
      'Kinabatangan',
      'Kudat',
      'Kota Belud',
      'Kota Marudu',
      'Kunak',
      'Lahad Datu',
      'Penampang',
      'Papar',
      'Pitas',
      'Ranau',
      'Sandakan',
      'Semporna',
      'Sipitang',
      'Tambunan',
      'Tawau',
      'Tenom',
      'Tongod',
      'Tuaran',
      'Keningau',
      'Putatan'
    ],
    'Sarawak': [
      'Kuching',
      'Asajaya',
      'Bau',
      'Bintulu',
      'Belaga',
      'Betong',
      'Dalat',
      'Daro',
      'Julau',
      'Kabong',
      'Kanowit',
      'Kapit',
      'Lawas',
      'Limbang',
      'Lundu',
      'Lubok Antu',
      'Matu',
      'Meradong',
      'Mukah',
      'Miri',
      'Pakan',
      'Samarahan',
      'Saratok',
      'Sarikei',
      'Sebauh',
      'Selangau',
      'Serian',
      'Sibu',
      'Simunjan',
      'Song',
      'Sri Aman',
      'Subis',
      'Tanjung Manis',
      'Tatau'
    ],
    'Selangor': [
      'Petaling',
      'Gombak',
      'Hulu Langat',
      'Klang',
      'Kuala Langat',
      'Kuala Selangor',
      'Sabak Bernam',
      'Sepang',
      'Hulu Selangor'
    ],
    'Terengganu': [
      'Kuala Terengganu',
      'Besut',
      'Dungun',
      'Hulu Terengganu',
      'Kemaman',
      'Marang',
      'Setiu'
    ],
    'W.P. Kuala Lumpur': [
      'Kepong',
      'Setiawangsa',
      'Lembah Pantai',
      'Seputeh',
      'Cheras',
      'Titiwangsa',
      'Wangsa Maju',
      'Bukit Bintang',
      'Batu'
    ],
    'W.P. Putrajaya': ['Putrajaya'],
    'W.P. Labuan': ['Labuan'],
  };

  bool _isLoading = false;
  bool _hasUnsavedChanges = false;

  // Values derived from the provided CSV sample (deduplicated and curated)
  static const List<String> genders = ['Male', 'Female'];
  static const List<String> races = ['Malay', 'Chinese', 'Indian'];
  static const List<String> maritalStatuses = [
    'Married',
    'Widowed/Divorced',
    'Separated',
    'Single',
  ];
  static const List<String> educationLevels = [
    'No Schooling',
    'Primary School',
    'Secondary School/PMR/SPM',
    'Diploma',
    'Certificate/Degree',
    'Master',
    'PhD',
  ];
  static final List<int> educationYearsOptions =
      List<int>.generate(21, (i) => i); // 0..20

  // Translation helpers - display translated text, store English value
  String _translateRace(String value) {
    switch (value) {
      case 'Malay':
        return L10n.of().raceMalay;
      case 'Chinese':
        return L10n.of().raceChinese;
      case 'Indian':
        return L10n.of().raceIndian;
      default:
        return value;
    }
  }

  String _translateGender(String value) {
    switch (value) {
      case 'Male':
        return L10n.of().male;
      case 'Female':
        return L10n.of().female;
      default:
        return value;
    }
  }

  String _translateMaritalStatus(String value) {
    switch (value) {
      case 'Married':
        return L10n.of().married;
      case 'Widowed/Divorced':
        return L10n.of().widowedDivorced;
      case 'Separated':
        return L10n.of().separated;
      case 'Single':
        return L10n.of().single;
      default:
        return value;
    }
  }

  String _translateEducationLevel(String value) {
    switch (value) {
      case 'No Schooling':
        return L10n.of().noSchooling;
      case 'Primary School':
        return L10n.of().primarySchool;
      case 'Secondary School/PMR/SPM':
        return L10n.of().secondarySchool;
      case 'Diploma':
        return L10n.of().diploma;
      case 'Certificate/Degree':
        return L10n.of().certificateDegree;
      case 'Master':
        return L10n.of().eduMaster;
      case 'PhD':
        return L10n.of().eduPhd;
      default:
        return value;
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onFieldChanged);
    _householdIncomeController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    // Auto-fill gender from calculated gender (from IC number) - this is always set
    if (ProgressState.calculatedGender != null) {
      setState(() {
        _gender = ProgressState.calculatedGender;
        CollectedData.gender = ProgressState.calculatedGender;
      });
    } else if (CollectedData.gender != null) {
      setState(() {
        _gender = CollectedData.gender;
      });
    }

    // Load existing demographic data from database if available (for returning users)
    if (ProgressState.icNumber != null) {
      try {
        final db = await AppDatabase.open();
        final demographic =
            await db.getDemographicData(ProgressState.icNumber!);
        if (demographic != null) {
          // Auto-fill ALL fields from the first test
          setState(() {
            // Gender is always from IC calculation, but use database as fallback
            _gender =
                ProgressState.calculatedGender ?? demographic.gender ?? _gender;
            // Validate race value is in the valid list before setting
            final loadedRace = demographic.race;
            if (loadedRace != null && races.contains(loadedRace)) {
              _race = loadedRace;
            } else {
              _race = null;
            }
            _maritalStatus = demographic.maritalStatus ?? _maritalStatus;
            _educationYears = demographic.educationYears ?? _educationYears;
            _educationLevel = demographic.educationLevel ?? _educationLevel;
            _stateChoice = demographic.state ?? _stateChoice;
            _districtChoice = demographic.district ?? _districtChoice;
            if (demographic.householdIncome != null) {
              _householdIncomeController.text =
                  demographic.householdIncome!.toStringAsFixed(0);
            }
            if (demographic.phoneNumber != null) {
              _phoneController.text = demographic.phoneNumber!;
            }
            _workingStatus = demographic.workingStatus ?? _workingStatus;
          });
          // Update CollectedData with all loaded values
          CollectedData.gender = _gender;
          CollectedData.maritalStatus = _maritalStatus;
          CollectedData.educationYears = _educationYears;
          CollectedData.educationLevel = _educationLevel;
          CollectedData.state = _stateChoice;
          CollectedData.district = _districtChoice;
          if (demographic.householdIncome != null) {
            CollectedData.householdIncome = demographic.householdIncome;
          }

          // Reset unsaved changes flag since data is loaded from database
          _hasUnsavedChanges = false;
        }
      } catch (e) {
        print('Error loading demographic data: $e');
      }
    }
  }

  void _onFieldChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }

  /// Check if all required fields are filled
  bool _isFormComplete() {
    return _gender != null &&
        _race != null &&
        _maritalStatus != null &&
        _educationYears != null &&
        _educationLevel != null &&
        _stateChoice != null &&
        _districtChoice != null &&
        _householdIncomeController.text.trim().isNotEmpty &&
        _phoneController.text.trim().isNotEmpty &&
        _nameController.text.trim().isNotEmpty;
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_gender == null ||
        _race == null ||
        _maritalStatus == null ||
        _educationYears == null ||
        _educationLevel == null ||
        _stateChoice == null ||
        _districtChoice == null ||
        _householdIncomeController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning, color: Colors.white),
              SizedBox(width: 8),
              Text('Please complete all fields'),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Save data to global state
    CollectedData.gender = _gender;
    CollectedData.maritalStatus = _maritalStatus;
    CollectedData.educationYears = _educationYears;
    CollectedData.educationLevel = _educationLevel;
    CollectedData.householdIncome =
        double.tryParse(_householdIncomeController.text.trim());
    CollectedData.state = _stateChoice;
    CollectedData.district = _districtChoice;

    // Save to database (both local and Firebase)
    if (ProgressState.icNumber != null) {
      try {
        // Save demographic data to both local DB and Firebase
        final phoneNumberText = _phoneController.text.trim();
        await DatabaseService.upsertDemographicData(
          ProgressState.icNumber!,
          name: _nameController.text.trim().isNotEmpty
              ? _nameController.text.trim()
              : null,
          gender: _gender,
          race: _race,
          maritalStatus: _maritalStatus,
          educationYears: _educationYears,
          educationLevel: _educationLevel,
          householdIncome:
              double.tryParse(_householdIncomeController.text.trim()),
          phoneNumber: phoneNumberText.isNotEmpty ? phoneNumberText : null,
          workingStatus: _workingStatus,
          state: _stateChoice,
          district: _districtChoice,
        );
        // Also update user table with gender (both local and Firebase)
        await DatabaseService.upsertUser(
          ic: ProgressState.icNumber!,
          gender: _gender,
          age: ProgressState.calculatedAge,
        );
      } catch (e) {
        print('Error saving demographic data: $e');
      }
    }

    // Simulate API call delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _hasUnsavedChanges = false;
    });

    // Show success message (wrap text to avoid overflow)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Demographic information saved successfully!',
                softWrap: true,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(12),
      ),
    );

    ProgressState.demographicDone = true;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFieldChanged);
    _householdIncomeController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);
    _nameController.dispose();
    _householdIncomeController.dispose();
    _phoneController.dispose();
    super.dispose();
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
                  SizedBox(width: 12),
                  Text('Unsaved Changes'),
                ],
              ),
              content: Text(L10n.of().unsavedChangesMessage),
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
          );
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(L10n.of().personalInformation),
          actions: [
            if (_hasUnsavedChanges)
              Container(
                margin: EdgeInsets.only(right: 16),
                child: Icon(Icons.circle, color: Colors.orange, size: 12),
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Progress Indicator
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
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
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
                            Text(
                              L10n.of().assessmentProgress,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              '1 of 6',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: 1 / 6,
                          backgroundColor:
                              Theme.of(context).primaryColor.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Theme.of(context).primaryColor),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          L10n.of().demographicInformation,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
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
                          L10n.of().personalDetails,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).primaryColor,
                                fontSize: 24,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: L10n.of().name,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _nameController.text.trim().isNotEmpty
                                ? Icon(Icons.check_circle, color: Colors.green)
                                : null,
                            helperText: '',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return L10n.of().nameRequired;
                            }
                            if (v.trim().length < 2) {
                              return L10n.of().nameTooShort;
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() {
                              _hasUnsavedChanges = true;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          enabled: false,
                          initialValue:
                              ProgressState.calculatedAge?.toString() ?? '-',
                          decoration: InputDecoration(
                            labelText: L10n.of().age,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            suffixIcon: Tooltip(
                              message: L10n.of().ageAutoCalculated,
                              child:
                                  Icon(Icons.info_outline, color: Colors.blue),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().race,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _race != null
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: (_race != null && races.contains(_race))
                                  ? _race
                                  : null,
                              hint: Text(L10n.of().selectRace),
                              items: races
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(_translateRace(e))))
                                  .toList(),
                              onChanged: (v) => setState(() {
                                _race = v;
                                _hasUnsavedChanges = true;
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().gender,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Colors.grey
                                .shade100, // Grey background to show it's disabled
                            suffixIcon: _gender != null
                                ? Tooltip(
                                    message:
                                        'Gender is automatically determined from your IC number and cannot be changed',
                                    child: Icon(Icons.lock_outline,
                                        color: Colors.grey.shade600, size: 20),
                                  )
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _gender,
                              hint: Text(L10n.of().selectGender),
                              items: genders
                                  .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(_translateGender(e))))
                                  .toList(),
                              onChanged:
                                  null, // Disabled - gender is auto-calculated from IC number
                              disabledHint: _gender != null
                                  ? Text(
                                      _translateGender(_gender!),
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    )
                                  : Text(L10n.of().genderWillBeAutoFilled),
                            ),
                          ),
                        ),
                        _GuideText(
                          text: L10n.of().genderAutoCalculated,
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().maritalStatus,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _maritalStatus,
                              hint: Text(L10n.of().selectMaritalStatus),
                              items: maritalStatuses
                                  .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(_translateMaritalStatus(e))))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _maritalStatus = v),
                            ),
                          ),
                        ),
                        _GuideText(
                          text: Language.code == 'ms' ? '' : '',
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().educationYears,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              isExpanded: true,
                              value: _educationYears,
                              hint: Text(L10n.of().selectYears),
                              items: educationYearsOptions
                                  .map((e) => DropdownMenuItem(
                                      value: e, child: Text(e.toString())))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _educationYears = v),
                            ),
                          ),
                        ),
                        _GuideText(
                          text: Language.code == 'ms' ? '' : '',
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().levelOfEducation,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _educationLevel,
                              hint: Text(L10n.of().selectLevel),
                              items: educationLevels
                                  .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(_translateEducationLevel(e))))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _educationLevel = v),
                            ),
                          ),
                        ),
                        _GuideText(
                          text: Language.code == 'ms' ? '' : '',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _householdIncomeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: L10n.of().householdIncome,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            hintText: 'Enter your monthly household income',
                            prefixText: 'RM ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _householdIncomeController.text
                                    .trim()
                                    .isNotEmpty
                                ? Icon(Icons.check_circle, color: Colors.green)
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Household income is required';
                            }
                            final income = double.tryParse(v.trim());
                            if (income == null || income < 0) {
                              return 'Please enter a valid income amount';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() {
                              _hasUnsavedChanges = true;
                            });
                          },
                        ),
                        _GuideText(
                          text: Language.code == 'ms' ? '' : '',
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: L10n.of().phoneNumber,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            hintText: L10n.of().enterPhone,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _phoneController.text.trim().isNotEmpty
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty) {
                              return L10n.of().phoneNumberRequired;
                            }
                            if (value.length < 6) {
                              return 'Enter a valid phone number';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() {
                              _hasUnsavedChanges = true;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().workingStatus,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          child: Column(
                            children: [
                              RadioListTile<String>(
                                dense: true,
                                title: Text(L10n.of().yes),
                                value: 'Yes',
                                groupValue: _workingStatus,
                                onChanged: (v) => setState(() {
                                  _workingStatus = v;
                                  _hasUnsavedChanges = true;
                                }),
                              ),
                              RadioListTile<String>(
                                dense: true,
                                title: Text(L10n.of().no),
                                value: 'No',
                                groupValue: _workingStatus,
                                onChanged: (v) => setState(() {
                                  _workingStatus = v;
                                  _hasUnsavedChanges = true;
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // State (Negeri) Dropdown
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().state,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _stateChoice != null
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _stateChoice,
                              hint: const Text('Select state'),
                              items: stateToDistricts.keys
                                  .map((s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(s),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() {
                                _stateChoice = v;
                                _districtChoice = null; // reset district
                                _hasUnsavedChanges = true;
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // District (Daerah) Dropdown - depends on state
                        InputDecorator(
                          decoration: InputDecoration(
                            labelText: L10n.of().district,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.02),
                            suffixIcon: _districtChoice != null
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _districtChoice,
                              hint: Text(L10n.of().selectDistrict),
                              items: (_stateChoice == null
                                      ? const <String>[]
                                      : stateToDistricts[_stateChoice] ??
                                          const <String>[])
                                  .map((d) => DropdownMenuItem(
                                        value: d,
                                        child: Text(d),
                                      ))
                                  .toList(),
                              onChanged: (_stateChoice == null)
                                  ? null
                                  : (v) => setState(() {
                                        _districtChoice = v;
                                        _hasUnsavedChanges = true;
                                      }),
                            ),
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
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: FilledButton(
                      onPressed: (_isLoading || !_isFormComplete())
                          ? null
                          : _submitForm,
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
                                        Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  L10n.of().saving,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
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
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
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
      ),
    );
  }
}

class _GuideText extends StatelessWidget {
  final String text;

  const _GuideText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
              fontStyle: FontStyle.italic,
              fontSize: 18,
            ),
      ),
    );
  }
}
