import 'package:shared_preferences/shared_preferences.dart';

class TestState {
  static int? adlScore;
  static int? gdsScore;
  static int? iadlScore;
}

class ProgressState {
  static bool demographicDone = false;
  static bool lifestyleDone = false;
  static bool historyDone = false;
  static bool antropometriDone = false;
  static bool myMindDietDone = false;

  // Store IC number, calculated age, and gender globally
  static String? icNumber;
  static int? calculatedAge;
  static String? calculatedGender;

  static bool get testsDone =>
      TestState.adlScore != null &&
      TestState.gdsScore != null &&
      TestState.iadlScore != null;

  static bool get canPredict =>
      demographicDone &&
      lifestyleDone &&
      historyDone &&
      antropometriDone &&
      testsDone &&
      myMindDietDone;

  static const String signedInIcKey = 'signed_in_ic';

  static void setIcAndCalculateAge(String ic) {
    icNumber = ic;
    calculatedAge = _calculateAgeFromIc(ic);
    calculatedGender = _calculateGenderFromIc(ic);
  }

  /// Keeps this person signed in on the phone until Logout.
  static Future<void> rememberSignedIn() async {
    final ic = icNumber;
    if (ic == null || ic.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(signedInIcKey, ic);
  }

  /// Restores the last signed-in IC. Returns false when nobody is saved.
  static Future<bool> restoreSignedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final ic = prefs.getString(signedInIcKey);
    if (ic == null || ic.length != 12) return false;
    setIcAndCalculateAge(ic);
    return true;
  }

  static Future<void> forgetSignedIn() async {
    icNumber = null;
    calculatedAge = null;
    calculatedGender = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(signedInIcKey);
  }

  static String? _calculateGenderFromIc(String ic) {
    // Malaysian NRIC: Last digit indicates gender
    // Odd number (1,3,5,7,9) = Male
    // Even number (0,2,4,6,8) = Female
    final String digits = ic.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 12) return null;
    
    // Get the last digit (12th digit)
    final String lastDigit = digits.substring(digits.length - 1);
    final int? lastDigitInt = int.tryParse(lastDigit);
    
    if (lastDigitInt == null) return null;
    
    // Check if odd (Male) or even (Female)
    return (lastDigitInt % 2 == 1) ? 'Male' : 'Female';
  }

  static int? _calculateAgeFromIc(String ic) {
    // Malaysian NRIC: YYMMDD-##-#### or 12 digits without dashes
    final String digits = ic.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 6) return null;
    final String yy = digits.substring(0, 2);
    final String mm = digits.substring(2, 4);
    final String dd = digits.substring(4, 6);
    int year = int.tryParse(yy) ?? 0;
    final int month = int.tryParse(mm) ?? 1;
    final int day = int.tryParse(dd) ?? 1;

    // Infer century: assume 00-24 => 2000+, else 1900+
    year += (year <= DateTime.now().year % 100 ? 2000 : 1900);
    final DateTime birth = DateTime(year, month, day);
    final DateTime now = DateTime.now();
    int age = now.year - birth.year;
    final bool hadBirthday = (now.month > birth.month) ||
        (now.month == birth.month && now.day >= birth.day);
    if (!hadBirthday) age -= 1;
    return age;
  }
}

// Global state to store all collected data for prediction
class CollectedData {
  // Demographic data
  static String? gender; // "Male" or "Female"
  static String? maritalStatus; // "Married", "Widowed/Divorced", etc.
  static int? educationYears; // 0-20
  static String? educationLevel; // "No Schooling", "Primary School", etc.
  static double? householdIncome; // RM
  static String? state; // Malaysia state
  static String? district; // District within the selected state

  // Lifestyle data
  static String? smokingStatus; // "Smoker", "Ex-Smoker", "Non-Smoker"
  static String? alcoholConsumption; // "Yes" or "No"
  static String? socialActivity; // "Frequent", "Sometimes", "Never"
  static String? physicalActivity; // "Frequent", "Sometimes", "Never"
  static double? socialActivityScore; // Average score from ALO questionnaire
  static String? physicalActivityCategory; // "Frequent", "Sometimes", "Never"
  static double? physicalActivityScore; // Score from PASE questionnaire

  // Health history data
  static String? hypertension; // "Yes" or "No"
  static String? hyperlipidemia; // "Yes" or "No"
  static String? diabetes; // "Yes" or "No"

  // Antropometri data
  static double? bmi;

  // MY-MINDD Diet data
  static double?
      myMindDietScore; // Total MY-MINDD diet score (sum of all food scores)

  // Helper methods to convert to model format
  static String? getGenderForModel() {
    if (gender == null) return null;
    return gender == "Male" ? "Lelaki" : "Perempuan";
  }

  static String? getMaritalStatusForModel() {
    if (maritalStatus == null) return null;
    switch (maritalStatus) {
      case "Married":
        return "Berkahwin";
      case "Widowed/Divorced":
        return "Bujang/Duda/Janda";
      case "Single":
        return "Bujang";
      default:
        return maritalStatus;
    }
  }

  static String? getEducationLevelForModel() {
    if (educationLevel == null) return null;
    // Map to model format: "Rendah", "Sederhana", "Tinggi"
    if (educationLevel!.contains("PhD") || educationLevel!.contains("Master")) {
      return "Tinggi";
    }
    if (educationLevel!.contains("Diploma") ||
        educationLevel!.contains("Degree")) {
      return "Tinggi";
    }
    if (educationLevel!.contains("Secondary") ||
        educationLevel!.contains("SPM")) {
      return "Sederhana";
    }
    return "Rendah";
  }

  static int? getHypertensionForModel() {
    return hypertension == "Yes" ? 1 : 0;
  }

  static int? getHyperlipidemiaForModel() {
    return hyperlipidemia == "Yes" ? 1 : 0;
  }

  static int? getDiabetesForModel() {
    return diabetes == "Yes" ? 1 : 0;
  }

  static String? getBmiCategoryForModel() {
    if (bmi == null) return null;
    if (bmi! < 22) return "Underweight";
    if (bmi! <= 27) return "Normal";
    return "Overweight";
  }

  static String? getAgeGroupForModel() {
    final age = ProgressState.calculatedAge;
    if (age == null) return null;
    if (age < 60) return "Dewasa";
    if (age < 75) return "Pertengahan";
    return "Lanjut";
  }

  static int? getSocialActivityScore() {
    if (socialActivity == null) return null;
    switch (socialActivity) {
      case "Frequent":
        return 5;
      case "Sometimes":
        return 3;
      case "Never":
        return 1;
      default:
        return null;
    }
  }

  static int? getPhysicalActivityScore() {
    if (physicalActivity == null) return null;
    switch (physicalActivity) {
      case "Frequent":
        return 3;
      case "Sometimes":
        return 2;
      case "Never":
        return 1;
      default:
        return null;
    }
  }

  // Reset all data (useful for testing or new assessment)
  static void reset() {
    gender = null;
    maritalStatus = null;
    educationYears = null;
    educationLevel = null;
    householdIncome = null;
    state = null;
    district = null;
    smokingStatus = null;
    alcoholConsumption = null;
    socialActivity = null;
    physicalActivity = null;
    socialActivityScore = null;
    physicalActivityCategory = null;
    physicalActivityScore = null;
    hypertension = null;
    hyperlipidemia = null;
    diabetes = null;
    bmi = null;
    myMindDietScore = null;
  }
}
