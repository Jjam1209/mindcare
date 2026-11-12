class Language {
  static String code = 'en';
}

class L10n {
  L10n._();
  static L10n of() => L10n._();

  // Public translator
  String t(String en, String ms) => _t(en, ms);

  // Language selection
  String get english => 'English';
  String get malay => 'Bahasa Melayu';
  String get language => _t('Language', 'Bahasa');
  String get chooseLanguageTitle => _t('Choose Language', 'Pilih Bahasa');
  String get languagePrompt =>
      _t('Please select your language', 'Sila pilih bahasa anda');
  String get choosePreferredLanguage =>
      _t('Choose your preferred language:', 'Pilih bahasa pilihan anda:');

  // App-wide common
  String get appName => 'MINDCARE';
  String get cognitiveAiRiskEvaluation =>
      _t('Cognitive AI Risk Evaluation', 'Penilaian Risiko AI Kognitif');
  String get continueLabel => _t('Continue', 'Teruskan');
  String get save => _t('Save', 'Simpan');
  String get cancel => _t('Cancel', 'Batal');
  String get back => _t('Back', 'Kembali');
  String get next => _t('Next', 'Seterusnya');
  String get submit => _t('Submit', 'Hantar');
  String get done => _t('Done', 'Selesai');
  String get loading => _t('Loading...', 'Memuatkan...');
  String get error => _t('Error', 'Ralat');
  String get success => _t('Success', 'Berjaya');
  String get warning => _t('Warning', 'Amaran');
  String get yes => _t('Yes', 'Ya');
  String get no => _t('No', 'Tidak');
  String get ok => _t('OK', 'OK');
  String get close => _t('Close', 'Tutup');
  String get gotIt => _t('Got it!', 'Faham!');
  String get gotItLabel => _t('Got it', 'Faham');
  String get instructions => _t('Instructions', 'Arahan');
  String get myMinddScoreLabel => _t('MY-MINDD SCORE', 'SKOR MY-MINDD');
  String completedOf(int completed, int total) => _t(
      'Completed: $completed of $total', 'Selesai: $completed daripada $total');

  // Landing page
  String get welcomeToMindcare =>
      _t('Welcome to MINDCARE!', 'Selamat Datang ke MINDCARE!');
  String get earlyCognitiveImpairmentInsight => _t(
      'Early Cognitive Impairment Insight',
      'Saringan Awal Kecelaruan Kognitif');
  String get icNumber => _t('IC Number (NRIC)', 'Nombor Kad Pengenalan');
  String get icNumberHint => _t('000000000000', '000000000000');
  String get enterExactly12Digits =>
      _t('Enter exactly 12 digits', 'Masukkan tepat 12 digit');
  String get icNumberRequired =>
      _t('IC number is required', 'Nombor kad pengenalan diperlukan');
  String get icNumberMustBe12Digits => _t('IC number must be exactly 12 digits',
      'Nombor kad pengenalan mesti tepat 12 digit');
  String get letsStart => _t("Let's Start", 'Mari Mulakan');
  String get balancedModelEnabled =>
      _t('Balanced model enabled', 'Model seimbang diaktifkan');

  // Home Menu Page
  String get assessmentMenu => _t('Assessment Menu', 'Menu Penilaian');
  String get mindcareAssessment =>
      _t('MINDCARE Assessment', 'Penilaian MINDCARE');
  String get completeEachSection => _t(
      'Complete each section below to understand your current cognitive health.',
      'Lengkapkan setiap bahagian di bawah untuk memahami kesihatan kognitif semasa anda.');
  String get assessmentProgress =>
      _t('Assessment Progress', 'Kemajuan Penilaian');
  String get startYourAssessmentJourney =>
      _t('Start your assessment journey', 'Mulakan perjalanan penilaian anda');
  String get greatStartKeepGoing =>
      _t('Great start! Keep going', 'Permulaan yang baik! Teruskan');
  String get almostThereDoingGreat =>
      _t("Almost there! You're doing great", 'Hampir selesai! Anda hebat');
  String get assessmentCompleteReady => _t(
      'Assessment complete! Ready for prediction',
      'Penilaian selesai! Sedia untuk ramalan');
  String get personalInformation =>
      _t('Personal Information', 'Maklumat Peribadi');
  String get demographicBasicInfo =>
      _t('Demographic & Basic Info', 'Maklumat Asas & Demografi');
  String get lifestyleInformation =>
      _t('Lifestyle Information', 'Maklumat Gaya Hidup');
  String get dailyHabitsActivities =>
      _t('Daily Habits & Activities', 'Tabiat & Aktiviti Harian');
  String get healthHistory => _t('Health History', 'Sejarah Kesihatan');
  String get medicalRecordsConditions => _t(
      'Medical Records & Health Conditions',
      'Rekod Perubatan & Keadaan Kesihatan');
  String get basicMeasurements => _t('Basic Measurements', 'Pengukuran Asas');
  String get heightWeightBodyMetrics => _t(
      'Height, Weight & Body Mass Index', 'Tinggi, Berat & Indeks Jisim Badan');
  String get psychosocialFunctionalTests => _t(
      'Psychosocial and Functional Tests', 'Ujian Psikososial dan Kefungsian');
  String get adlIadlGdsAssessments =>
      _t('ADL, IADL & GDS Assessments', 'Penilaian ADL, IADL & GDS');
  String get myMinddDietScore =>
      _t('MY-MINDD© Diet Score', 'Skor Diet MY-MINDD©');
  String get nutritionalAssessment =>
      _t('Nutritional Assessment', 'Penilaian Pemakanan');
  String get generateMciPrediction =>
      _t('Generate MCI Prediction', 'Jana Ramalan MCI');
  String get pleaseCompleteAllSections => _t(
      'Please complete all sections (1-6) before generating prediction.',
      'Sila lengkapkan semua bahagian (1-6) sebelum menjana ramalan.');

  // Instructions Dialog
  String get assessmentInstructions =>
      _t('Assessment Instructions', 'Arahan Penilaian');
  String get instructionMindcare => _t(
      'Complete each section below to understand your current brain health and generate a prediction.',
      'Lengkapkan setiap bahagian di bawah untuk memahami kesihatan otak semasa anda dan menjana ramalan.');
  String get completeAllSections =>
      _t('Complete All Sections', 'Lengkapkan Semua Bahagian');
  String get instructionCompleteAll => _t(
      'You need to complete all 6 sections (Personal Information, Lifestyle, Health History, Basic Measurements, Psychosocial Tests, and MY-MINDD Diet Score) before generating a prediction.',
      'Anda perlu melengkapkan semua 6 bahagian (Maklumat Peribadi, Gaya Hidup, Sejarah Kesihatan, Pengukuran Asas, Ujian Psikososial, dan Skor Diet MY-MINDD) sebelum menjana ramalan.');
  String get trackYourProgress =>
      _t('Track Your Progress', 'Jejak Kemajuan Anda');
  String get instructionProgress => _t(
      "The progress indicator shows how many sections you've completed. Each section will show a checkmark when done.",
      'Penunjuk kemajuan menunjukkan berapa banyak bahagian yang telah anda lengkapkan. Setiap bahagian akan menunjukkan tanda semak apabila selesai.');
  String get generatePrediction => _t('Generate Prediction', 'Jana Ramalan');
  String get instructionPrediction => _t(
      'Once all sections are complete, you can generate your MCI prediction to see your brain health assessment.',
      'Selepas semua bahagian selesai, anda boleh menjana ramalan MCI anda untuk melihat penilaian kesihatan otak anda.');

  // Home Page
  String get home => _t('Home', 'Laman Utama');
  String get profile => _t('Profile', 'Profil');
  String get tests => _t('Tests', 'Ujian');
  String get history => _t('History', 'Sejarah');
  String get logout => _t('Logout', 'Log Keluar');
  String get logoutConfirm => _t(
      'Are you sure you want to logout?', 'Adakah anda pasti mahu log keluar?');
  String get welcomeToMindcareShort =>
      _t('Welcome to MINDCARE', 'Selamat Datang ke MINDCARE');
  String get completeYourAssessment => _t(
      'Complete your assessment to get started',
      'Lengkapkan penilaian anda untuk mulakan');
  String get recentTests => _t('Recent Tests', 'Ujian Terkini');
  String get viewAll => _t('View All', 'Lihat Semua');
  String get noTestsCompletedYet =>
      _t('No tests completed yet', 'Tiada ujian selesai lagi');
  String get completeAssessmentsToSeeHere => _t(
      'Complete assessments to see them here',
      'Lengkapkan penilaian untuk melihatnya di sini');
  String get quickActions => _t('Quick Actions', 'Tindakan Pantas');
  String get healthTips => _t('Health Tips', 'Petua Kesihatan');

  // Home Page
  String get startTests => _t('Start Tests', 'Mula Ujian');
  String get viewPrediction => _t('View Prediction', 'Lihat Ramalan');
  String get prediction => _t('Prediction', 'Ramalan');
  String get dailyMotivation => _t('Daily Motivation', 'Motivasi Harian');
  String get nextQuote => _t('Next quote', 'Petikan seterusnya');
  String get personalizedHealthTips =>
      _t('Personalized Health Tips', 'Petua Kesihatan Peribadi');
  String get completeYourAssessments =>
      _t('Complete your assessments', 'Lengkapkan penilaian anda');
  String get completeAllAssessmentsToReceiveTips => _t(
      'Complete all assessments to receive personalized health tips.',
      'Lengkapkan semua penilaian untuk menerima petua kesihatan peribadi.');

  // Motivational Quotes Categories
  String get brainHealth => _t('Brain Health', 'Kesihatan Otak');
  String get nutrition => _t('Nutrition', 'Pemakanan');
  String get wellness => _t('Wellness', 'Kesejahteraan');
  String get healthMonitoring =>
      _t('Health Monitoring', 'Pemantauan Kesihatan');
  String get mentalExercise => _t('Mental Exercise', 'Latihan Mental');
  String get dietTip => _t('Diet Tip', 'Petua Diet');
  String get lifestyle => _t('Lifestyle', 'Gaya Hidup');
  String get prevention => _t('Prevention', 'Pencegahan');

  // Motivational Quotes
  String get quoteHealthyMind => _t('A healthy mind resides in a healthy body.',
      'Minda yang sihat berada dalam badan yang sihat.');
  String get quoteNutrition => _t(
      'Small steps toward better nutrition lead to big improvements in brain health.',
      'Langkah kecil ke arah pemakanan yang lebih baik membawa kepada peningkatan besar dalam kesihatan otak.');
  String get quoteWellness => _t(
      'Every day is a new opportunity to improve your cognitive wellness.',
      'Setiap hari adalah peluang baru untuk meningkatkan kesejahteraan kognitif anda.');
  String get quoteHealthMonitoring => _t(
      'Regular assessment and monitoring are keys to maintaining mental fitness.',
      'Penilaian dan pemantauan berkala adalah kunci untuk mengekalkan kecergasan mental.');
  String get quoteMentalExercise => _t(
      'Your brain is like a muscle - exercise it regularly to keep it strong.',
      'Otak anda seperti otot - latihkannya secara berkala untuk mengekalkan kekuatannya.');
  String get quoteDietTip => _t(
      'Whole grains, vegetables, and fish are your brain\'s best friends.',
      'Bijirin penuh, sayur-sayuran, dan ikan adalah sahabat terbaik otak anda.');
  String get quoteLifestyle => _t(
      'Social connections and physical activity are essential for cognitive health.',
      'Hubungan sosial dan aktiviti fizikal adalah penting untuk kesihatan kognitif.');
  String get quotePrevention => _t(
      'Prevention is better than cure - start taking care of your brain today.',
      'Pencegahan lebih baik daripada rawatan - mulakan menjaga otak anda hari ini.');

  // Health Tips
  String get stopSmoking => _t('Stop Smoking', 'Berhenti Merokok');
  String get stopSmokingDesc => _t(
      'Try reducing or quitting gradually. Talk to a doctor or join a quit-smoking support program if needed.',
      'Cuba kurangkan atau berhenti secara beransur-ansur. Bercakap dengan doktor atau sertai program sokongan berhenti merokok jika perlu.');
  String get maintainSmoking =>
      _t('Maintain - Non-Smoking', 'Kekalkan - Tidak Merokok');
  String get maintainSmokingDesc => _t(
      'Great job staying smoke-free! Continue avoiding tobacco to protect your health.',
      'Bagus! Terus elakkan penggunaan tembakau untuk melindungi kesihatan anda.');
  String get stopAlcohol => _t('Stop Alcohol', 'Berhenti Alkohol');
  String get stopAlcoholDesc => _t(
      'Try to stop or reduce your alcohol intake. Cutting down is a good step toward healthier habits.',
      'Cuba berhenti atau kurangkan pengambilan alkohol anda. Mengurangkan adalah langkah yang baik ke arah tabiat yang lebih sihat.');
  String get maintainAlcohol =>
      _t('Maintain - Non-Alcohol', 'Kekalkan - Tidak Mengambil Alkohol');
  String get maintainAlcoholDesc => _t(
      'Great job! Continue avoiding or limiting alcohol. This healthy habit supports your overall well-being.',
      'Bagus! Terus elak atau hadkan pengambilan alkohol. Tabiat sihat ini menyokong kesihatan anda.');
  String get improveSocialActivity =>
      _t('Improve Social Activity', 'Tingkatkan Aktiviti Sosial');
  String get improveSocialActivityDesc => _t(
      'Try joining community groups, chatting with friends, or participating in social events. Staying connected helps to improve your social activity.',
      'Cuba sertai kumpulan komuniti, berbual dengan rakan, atau mengambil bahagian dalam acara sosial. Kekal berhubung membantu meningkatkan aktiviti sosial anda.');
  String get maintainSocialActivity =>
      _t('Maintain - Social Activity', 'Kekalkan - Aktiviti Sosial');
  String get maintainSocialActivityDesc => _t(
      'Great job staying socially engaged! Active social interaction boosts emotional and cognitive health.',
      'Bagus!Kekal aktif dalam aktiviti sosial! Interaksi sosial yang aktif meningkatkan kesihatan emosi dan kognitif.');
  String get improvePhysicalActivity =>
      _t('Improve Physical Activity', 'Tingkatkan Aktiviti Fizikal');
  String get improvePhysicalActivityDesc => _t(
      'Try to include at least 30 minutes of light-moderate movement daily such as walking, stretching, or home exercises can help improve memory and mood.',
      'Cuba sertakan sekurang-kurangnya 30 minit pergerakan ringan-sederhana setiap hari seperti berjalan, regangan, atau senaman di rumah boleh membantu meningkatkan kesihatan diri.');
  String get maintainPhysicalActivity =>
      _t('Maintain - Physical Activity', 'Kekalkan - Aktiviti Fizikal');
  String get maintainPhysicalActivityDesc => _t(
      'You\'re doing well! Keep staying active. Regular physical activity supports strong health.',
      'Teruskan kekal aktif! Aktiviti fizikal yang kerap menyokong kesihatan yang kuat.');
  String get improveHypertension => _t(
      'Improve - Keep blood pressure at normal level',
      'Tingkatkan - Tekanan darah pada tahap normal');
  String get improveHypertensionDesc => _t(
      'It\'s important to keep your blood pressure under control. Take your medications as advised, reduce salty foods, stay active, and monitor your blood pressure regularly.',
      'Adalah penting untuk mengekalkan tekanan darah anda secara terkawal. Ambil ubat anda seperti yang dinasihatkan, kurangkan makanan masin, kekal aktif, dan pantau tekanan darah anda secara berkala.');
  String get maintainHypertension => _t('Maintain - Normal blood pressure',
      'Kekalkan - Tekanan darah yang normal');
  String get maintainHypertensionDesc => _t(
      'Good work! Maintain your normal blood pressure by staying active, eating balanced meals, limiting salt, and checking your readings regularly.',
      'Bagus! Kekalkan tekanan darah normal anda dengan kekal aktif, makan makanan seimbang, menghadkan garam, dan memeriksa bacaan anda secara berkala.');
  String get improveHyperlipidemia => _t(
      'Improve - Keep cholesterol at normal level',
      'Tingkatkan - Kolesterol pada tahap normal');
  String get improveHyperlipidemiaDesc => _t(
      'Try reducing fried foods and saturated fats. Choose more vegetables, whole grains, and healthier oils. Managing cholesterol helps protect your brain and heart.',
      'Cuba kurangkan makanan bergoreng dan lemak tepu. Pilih lebih banyak sayur-sayuran, bijirin penuh, dan minyak yang lebih sihat. Menguruskan kolesterol membantu melindungi otak dan jantung anda.');
  String get maintainHyperlipidemia => _t('Maintain - Normal cholesterol level',
      'Kekalkan - Kolesterol pada tahap normal');
  String get maintainHyperlipidemiaDesc => _t(
      'Great job keeping your cholesterol under control! Continue choosing balanced meals and staying active.',
      'Bagus! Kekalkan kolesterol anda pada tahap normal! Teruskan memilih makanan seimbang dan kekal aktif.');
  String get improveDiabetes => _t(
      'Improve - Keep blood glucose at normal level',
      'Tingkatkan - Gula darah pada tahap normal');
  String get improveDiabetesDesc => _t(
      'Keeping your blood sugar controlled helps protect your memory. Follow your treatment plan, eat balanced meals, and stay active.',
      'Mengekalkan gula darah anda terkawal membantu melindungi ingatan anda. Ikuti pelan rawatan anda, makan makanan seimbang, dan kekal aktif.');
  String get maintainDiabetes => _t('Maintain - Blood glucose at normal level',
      'Kekalkan - Gula darah pada tahap normal');
  String get maintainDiabetesDesc => _t(
      'You\'re doing well! Maintain healthy habits to continue reducing your risk of diabetes and memory decline.',
      'Bagus! Kekalkan tabiat sihat untuk terus mengurangkan risiko diabetes dan kemerosotan ingatan.');
  String get improveBmi =>
      _t('Improve - Keep normal BMI', 'Tingkatkan - BMI yang normal');
  String get improveBmiDesc => _t(
      'A balanced weight supports good memory and general health. Consider healthy meals, regular physical activity, and monitoring your weight with a health professional if needed.',
      'Berat badan yang seimbang menyokong ingatan yang baik dan kesihatan umum. Pertimbangkan makanan yang sihat, aktiviti fizikal yang kerap, dan memantau berat badan anda dengan profesional kesihatan jika perlu.');
  String get maintainBmi =>
      _t('Maintain - Normal BMI', 'Kekalkan - BMI normal');
  String get maintainBmiDesc => _t(
      'Great job maintaining a healthy weight! This supports your brain and overall wellbeing. Keep it up!',
      'Bagus! Kekalkan berat badan yang sihat. Ini menyokong otak dan kesihatan anda. Teruskan!');
  String get improveGds => _t('Improve - GDS Score', 'Tingkatkan - Skor GDS');
  String get improveGdsDesc => _t(
      'Your results suggest possible low score. Try talking to someone you trust, staying socially connected, or seeking professional help if needed. Mental wellbeing is important for brain health.',
      'Keputusan anda mencadangkan skor yang mungkin rendah. Cuba bercakap dengan seseorang yang anda percayai, kekal berhubung secara sosial, atau mendapatkan bantuan profesional jika perlu. Kesejahteraan mental adalah penting untuk kesihatan otak.');
  String get maintainGds => _t('Maintain - GDS Score', 'Kekalkan - Skor GDS');
  String get maintainGdsDesc => _t(
      'Your depression score looks normal. Keep staying connected, active, and engaged to maintain emotional wellbeing.',
      'Skor kemurungan anda kelihatan normal. Teruskan berhubung dan aktif untuk mengekalkan kesejahteraan emosi.');
  String get improveIadlAdl =>
      _t('Improve - IADL/ADL Score', 'Tingkatkan Skor IADL/ADL');
  String get improveIadlAdlDesc => _t(
      'Consider doing small daily tasks independently when possible, such as preparing simple meals, managing finances, or using public transport.',
      'Lakukan tugas kecil harian secara berdikari apabila berkemampuan seperti menyediakan makanan ringkas, menguruskan kewangan, atau menggunakan pengangkutan awam.');
  String get maintainIadlAdl =>
      _t('Maintain - IADL/ADL Score', 'Kekalkan - Skor IADL/ADL');
  String get maintainIadlAdlDesc => _t(
      'Good job keeping independent in your daily activities! Staying engaged supports your overall wellbeing.',
      'Bagus! Kekal berdikari dalam melakukan aktiviti harian anda untuk menyokong kesihatan anda.');
  String get improveMyMinddScore =>
      _t('Improve MY-MINDD Score', 'Tingkatkan Skor MY-MINDD');
  String get improveMyMinddScoreDesc => _t(
      'Try adding more healthy food groups such as green leafy vegetables, flavonoid-rich fruits, nuts, whole grains, and deep-sea fish into your meals.',
      'Cuba tambahkan lebih banyak kumpulan makanan sihat seperti sayur-sayuran berdaun hijau, buah-buahan kaya flavonoid, kekacang, bijirin penuh, dan ikan laut dalam ke dalam makanan anda.');
  String get maintainMyMinddScore =>
      _t('Maintain - MY-MINDD Score', 'Kekalkan - Skor MY-MINDD');
  String get maintainMyMinddScoreDesc => _t(
      'Great job maintaining a brain-healthy diet! Continue choosing foods that nourish your body and support memory.',
      'Bagus! Kekalkan diet yang sihat untuk otak anda. Teruskan memilih makanan yang tinggi nutrisi untuk kesihatan kognitif anda.');

  // Common labels - Demographics
  String get name => _t('Name', 'Nama');
  String get gender => _t('Gender', 'Jantina');
  String get male => _t('Male', 'Lelaki');
  String get female => _t('Female', 'Perempuan');
  String get age => _t('Age', 'Umur');
  String get ageAuto => _t('Age (Auto)', 'Umur (Auto)');
  String get race => _t('Race', 'Bangsa');
  String get selectRace => _t('Select race', 'Pilih bangsa');
  String get raceMalay => _t('Malay', 'Melayu');
  String get raceChinese => _t('Chinese', 'Cina');
  String get raceIndian => _t('Indian', 'India');
  String get marriageStatus => _t('Marriage Status', 'Status Perkahwinan');
  String get selectMaritalStatus =>
      _t('Select marital status', 'Pilih status perkahwinan');
  String get married => _t('Married', 'Berkahwin');
  String get widowedDivorced => _t('Widowed/Divorced', 'Balu/Bercerai');
  String get separated => _t('Separated', 'Berpisah');
  String get single => _t('Single', 'Bujang');
  String get yearsEducation =>
      _t('Years of Formal Education', 'Tahun Pendidikan Formal');
  String get selectYears => _t('Select years', 'Pilih tahun');
  String get levelEducation => _t('Level of Education', 'Taraf Pendidikan');
  String get selectEducationLevel =>
      _t('Select education level', 'Pilih taraf pendidikan');
  String get noSchooling => _t('No Schooling', 'Tiada Persekolahan');
  String get primarySchool => _t('Primary School', 'Sekolah Rendah');
  String get secondarySchool =>
      _t('Secondary School/PMR/SPM', 'Sekolah Menengah/PMR/SPM');
  String get diploma => _t('Diploma', 'Diploma');
  String get certificateDegree => _t('Certificate/Degree', 'Sijil/Ijazah');
  String get master => _t('Master', 'Sarjana');
  String get phd => _t('PhD', 'PhD');
  String get income => _t('Household Income (RM)', 'Pendapatan Isi Rumah (RM)');
  String get state => _t('State', 'Negeri');
  String get selectState => _t('Select state', 'Pilih negeri');
  String get district => _t('District', 'Daerah');
  String get selectDistrict => _t('Select district', 'Pilih daerah');
  String get phoneNumber => _t('Phone Number', 'Nombor Telefon');
  String get phoneNumberRequired =>
      _t('Phone number is required', 'Nombor telefon diperlukan');
  String get workingStatus => _t('Working Status', 'Status Pekerjaan');
  String get working => _t('Working', 'Bekerja');
  String get notWorking => _t('Not Working', 'Tidak Bekerja');
  String get retired => _t('Retired', 'Bersara');

  // Additional demographic form getters
  String get levelOfEducation => _t('Level of Education', 'Tahap Pendidikan');
  String get selectLevel => _t('Select level', 'Pilih tahap');
  String get householdIncome =>
      _t('Household Income (RM)', 'Pendapatan Isi Rumah (RM)');
  String get enterIncome => _t('Enter your monthly household income',
      'Masukkan pendapatan bulanan isi rumah anda');
  String get enterPhone =>
      _t('Enter your phone number', 'Masukkan nombor telefon anda');
  String get eduMaster => _t('Master', 'Sarjana');
  String get eduPhd => _t('PhD', 'Doktor Falsafah');

  // Form validation
  String get nameRequired => _t('Name is required', 'Nama diperlukan');
  String get nameTooShort => _t('Name must be at least 2 characters',
      'Nama mesti sekurang-kurangnya 2 aksara');
  String get pleaseCompleteAllFields =>
      _t('Please complete all fields', 'Sila lengkapkan semua medan');
  String get unsavedChanges =>
      _t('Unsaved Changes', 'Perubahan Tidak Disimpan');
  String get unsavedChangesMessage => _t(
      'Are you sure you want to leave? Your progress will be lost.',
      'Adakah anda pasti mahu keluar? Kemajuan anda akan hilang.');
  String get stay => _t('Stay', 'Kekal');
  String get leave => _t('Leave', 'Keluar');
  String get demographicSavedSuccess => _t(
      'Demographic information saved successfully!',
      'Maklumat demografi berjaya disimpan!');

  // Demographic Page
  String get demographicInformation =>
      _t('Demographic Information', 'Maklumat Demografi');
  String get personalDetails => _t('Personal Details', 'Butiran Peribadi');
  String get ageAutoCalculated => _t(
      'Age is automatically calculated from your IC number entered on the previous page',
      'Umur dikira secara automatik dari nombor kad pengenalan anda yang dimasukkan di halaman sebelumnya');

  // Lifestyle
  String get lifestyleDetails => _t('Lifestyle Details', 'Butiran Gaya Hidup');
  String get smokingStatus => _t('Smoking Status', 'Status Merokok');
  String get smoker => _t('Smoker', 'Perokok');
  String get exSmoker => _t('Former smoker', 'Bekas perokok');
  String get nonSmoker => _t('Non-smoker', 'Tidak merokok');
  String get alcohol => _t('Alcohol Consumption', 'Pengambilan Alkohol');
  String get socialActivity => _t('Social Activity', 'Aktiviti Sosial');
  String get physicalActivity => _t('Physical Activity', 'Aktiviti Fizikal');
  String get frequent => _t('Frequent', 'Kerap');
  String get sometimes => _t('Sometimes', 'Kadang-kadang');
  String get never => _t('Never', 'Tidak pernah');
  String get rarely => _t('Rarely', 'Jarang');

  // History
  String get medicalHistory => _t('Medical History', 'Sejarah Perubatan');
  String get hypertension => _t('Hypertension', 'Darah Tinggi');
  String get hyperlipidemia => _t('Hyperlipidemia', 'Kolesterol Tinggi');
  String get diabetes => _t('Diabetes', 'Diabetes');
  String get heartDisease => _t('Heart Disease', 'Penyakit Jantung');
  String get stroke => _t('Stroke', 'Strok');
  String get familyHistoryDementia =>
      _t('Family History of Dementia', 'Sejarah Keluarga Demensia');

  // Antropometri
  String get bodyMeasurements => _t('Body Measurements', 'Pengukuran Badan');
  String get heightCm => _t('Height (cm)', 'Tinggi (cm)');
  String get weightKg => _t('Weight (kg)', 'Berat (kg)');
  String get bmiAuto => _t('BMI (Auto)', 'BMI (Auto)');
  String get waistCircumference =>
      _t('Waist Circumference (cm)', 'Lilitan Pinggang (cm)');

  // Terms Page
  String get termsAndConditions => _t('Terms & Conditions', 'Terma & Syarat');
  String get pleaseReadAndAccept => _t('Please read and accept to continue',
      'Sila baca dan terima untuk meneruskan');
  String get welcomeToMinddcare =>
      _t('Welcome to MINDDCARE', 'Selamat Datang ke MINDDCARE');
  String get termsIntro => _t(
      'MINDDCARE is a cognitive health assessment application designed to help evaluate and monitor cognitive health risks. By using this application, you agree to the following terms and conditions.',
      'MINDDCARE adalah aplikasi penilaian kesihatan kognitif yang direka untuk membantu menilai dan memantau risiko kesihatan kognitif. Dengan menggunakan aplikasi ini, anda bersetuju dengan terma dan syarat berikut.');
  String get dataPrivacySecurity =>
      _t('1. Data Privacy and Security', '1. Privasi dan Keselamatan Data');
  String get termsPrivacy => _t(
      '''• All personal information and assessment data are stored locally on your device
• We do not collect, transmit, or share your personal data with third parties
• Your IC number and assessment results are encrypted and stored securely
• You are responsible for maintaining the security of your device''',
      '''• Semua maklumat peribadi dan data penilaian disimpan secara tempatan di peranti anda
• Kami tidak mengumpul, menghantar, atau berkongsi data peribadi anda dengan pihak ketiga
• Nombor kad pengenalan dan keputusan penilaian anda disulitkan dan disimpan dengan selamat
• Anda bertanggungjawab untuk mengekalkan keselamatan peranti anda''');
  String get medicalDisclaimer =>
      _t('2. Medical Disclaimer', '2. Penafian Perubatan');
  String get termsDisclaimer => _t(
      '''• This application is for informational and assessment purposes only
• The MCI (Mild Cognitive Impairment) risk assessment is not a medical diagnosis
• Results should not replace professional medical advice, diagnosis, or treatment
• Always consult with qualified healthcare professionals for medical decisions
• The application does not provide emergency medical services''',
      '''• Aplikasi ini hanya untuk tujuan maklumat dan penilaian sahaja
• Penilaian risiko MCI (Kemerosotan Kognitif Ringan) bukanlah diagnosis perubatan
• Keputusan tidak boleh menggantikan nasihat perubatan profesional, diagnosis, atau rawatan
• Sentiasa berunding dengan profesional penjagaan kesihatan yang berkelayakan untuk keputusan perubatan
• Aplikasi ini tidak menyediakan perkhidmatan perubatan kecemasan''');
  String get userResponsibilities =>
      _t('3. User Responsibilities', '3. Tanggungjawab Pengguna');
  String get termsResponsibilities => _t(
      '''• Provide accurate and truthful information during assessments
• Use the application responsibly and in good faith
• Do not share your IC number or personal data with unauthorized parties
• Report any technical issues or concerns through appropriate channels
• Keep your device and application updated for security''',
      '''• Berikan maklumat yang tepat dan benar semasa penilaian
• Gunakan aplikasi dengan bertanggungjawab dan dengan niat baik
• Jangan berkongsi nombor kad pengenalan atau data peribadi anda dengan pihak yang tidak dibenarkan
• Laporkan sebarang isu teknikal atau kebimbangan melalui saluran yang sesuai
• Pastikan peranti dan aplikasi anda dikemas kini untuk keselamatan''');
  String get limitationsOfService =>
      _t('4. Limitations of Service', '4. Had Perkhidmatan');
  String get termsLimitations => _t(
      '''• Assessment results are based on provided information and may vary
• The application may not be suitable for all individuals or conditions
• Technical issues or device limitations may affect functionality
• We reserve the right to update or modify the application as needed''',
      '''• Keputusan penilaian adalah berdasarkan maklumat yang diberikan dan mungkin berbeza
• Aplikasi mungkin tidak sesuai untuk semua individu atau keadaan
• Isu teknikal atau had peranti mungkin menjejaskan fungsi
• Kami berhak untuk mengemas kini atau mengubah suai aplikasi mengikut keperluan''');
  String get intellectualProperty =>
      _t('5. Intellectual Property', '5. Harta Intelek');
  String get termsIp => _t(
      '''• All content, design, and functionality are protected by copyright
• You may not copy, modify, or distribute the application without permission
• Assessment methodologies and algorithms are proprietary''',
      '''• Semua kandungan, reka bentuk, dan fungsi dilindungi oleh hak cipta
• Anda tidak boleh menyalin, mengubah suai, atau mengedarkan aplikasi tanpa kebenaran
• Metodologi dan algoritma penilaian adalah hakmilik''');
  String get acceptanceOfTerms =>
      _t('6. Acceptance of Terms', '6. Penerimaan Terma');
  String get termsAcceptance => _t(
      'By clicking "I Agree", you acknowledge that you have read, understood, and agree to be bound by these Terms and Conditions. If you do not agree, please do not use this application.',
      'Dengan mengklik "Saya Setuju", anda mengakui bahawa anda telah membaca, memahami, dan bersetuju untuk terikat dengan Terma dan Syarat ini. Jika anda tidak bersetuju, sila jangan gunakan aplikasi ini.');
  String get iAgree => _t('I Agree', 'Saya Setuju');
  String get iHaveReadAndAgree => _t(
      'I have read and agree to the Terms and Conditions',
      'Saya telah membaca dan bersetuju dengan Terma dan Syarat');

  // Tests
  String get gdsTest => _t('GDS Test', 'Ujian GDS');
  String get adlTest => _t('ADL Test', 'Ujian ADL');
  String get iadlTest => _t('IADL Test', 'Ujian IADL');
  String get myMinddDiet => _t('MY-MINDD Diet Score', 'Skor Diet MY-MINDD');
  String get score => _t('Score', 'Skor');
  String get completed => _t('Completed', 'Selesai');
  String get notCompleted => _t('Not Completed', 'Belum Selesai');
  String get startTest => _t('Start Test', 'Mula Ujian');
  String get continueTest => _t('Continue Test', 'Teruskan Ujian');
  String get retakeTest => _t('Retake Test', 'Ulang Ujian');

  // Prediction
  String get predictionResults => _t('Prediction Results', 'Keputusan Ramalan');
  String get mciRiskAssessment =>
      _t('MCI Risk Assessment', 'Penilaian Risiko MCI');
  String get lowRisk => _t('Low Risk', 'Risiko Rendah');
  String get moderateRisk => _t('Moderate Risk', 'Risiko Sederhana');
  String get highRisk => _t('High Risk', 'Risiko Tinggi');
  String get mciRisk => _t('MCI Risk', 'Risiko MCI');
  String get lowMciRisk => _t('Low MCI Risk', 'Risiko MCI Rendah');
  String get moderateMciRisk => _t('Moderate MCI Risk', 'Risiko MCI Sederhana');
  String get highMciRisk => _t('High MCI Risk', 'Risiko MCI Tinggi');
  String get confidence => _t('Confidence', 'Keyakinan');
  String get confidenceLow => _t('Low', 'Rendah');
  String get confidenceModerate => _t('Moderate', 'Sederhana');
  String get confidenceHigh => _t('High', 'Tinggi');
  String get recommendations => _t('Recommendations', 'Cadangan');
  String get viewDetailedResults =>
      _t('View Detailed Results', 'Lihat Keputusan Terperinci');

  // Prediction Page
  String get assessmentSummary =>
      _t('Assessment Summary', 'Ringkasan Penilaian');
  String get highRiskFactors => _t('High Risk Factors', 'Faktor Risiko Tinggi');
  String get gdsScore => _t('GDS Score', 'Skor GDS');
  String get iadlScore => _t('IADL Score', 'Skor IADL');
  String get adlScore => _t('ADL Score', 'Skor ADL');
  String get generalHealthTips =>
      _t('General Health Tips', 'Petua Kesihatan Umum');
  String get returnToHome => _t('Return to Home', 'Kembali ke Laman Utama');
  String get mciRiskLabelGauge => _t('MCI RISK', 'RISIKO MCI');
  String get na => _t('N/A', 'Tidak Tersedia');
  String get noHealthConditionsRecorded =>
      _t('No health conditions recorded', 'Tiada keadaan kesihatan direkodkan');
  String get healthHistoryInformation =>
      _t('Health History Information', 'Maklumat Sejarah Kesihatan');
  String get riskOfFunctionalImpairment =>
      _t('Risk of Functional Impairment', 'Risiko Kecacatan Fungsian');
  String get lowMyMinddDietScore =>
      _t('Low MY-MINDD Diet Score', 'Skor Diet MY-MINDD Rendah');
  String get highBmi => _t('High BMI', 'BMI Tinggi');
  String get highDepressionScore =>
      _t('High Depression Score', 'Skor Kemurungan Tinggi');
  String get notRegularSocialActivity =>
      _t('Not Regular Social Activity', 'Aktiviti Sosial Tidak Kerap');
  String get notRegularPhysicalActivity =>
      _t('Not Regular Physical Activity', 'Aktiviti Fizikal Tidak Kerap');

  // Profile
  String get editProfile => _t('Edit Profile', 'Edit Profil');
  String get accountSettings => _t('Account Settings', 'Tetapan Akaun');
  String get changeLanguage => _t('Change Language', 'Tukar Bahasa');
  String get profileTitle => _t('Profile', 'Profil');
  String get user => _t('User', 'Pengguna');
  String get ageLabel => _t('Age', 'Umur');
  String get icNumberLabel => _t('IC Number', 'Nombor Kad Pengenalan');
  String get genderLabel => _t('Gender', 'Jantina');
  String get phoneNumberLabel => _t('Phone Number', 'Nombor Telefon');
  String get workingStatusLabel => _t('Working Status', 'Status Pekerjaan');
  String get raceLabel => _t('Race', 'Bangsa');
  String get maritalStatusLabel => _t('Marital Status', 'Status Perkahwinan');
  String get educationLabel => _t('Education', 'Pendidikan');
  String get educationYearsLabel => _t('Education Years', 'Tahun Pendidikan');
  String get stateLabel => _t('State', 'Negeri');
  String get districtLabel => _t('District', 'Daerah');
  String get householdIncomeLabel =>
      _t('Household Income', 'Pendapatan Isi Rumah');
  String get lifestyleLabel => _t('Lifestyle', 'Gaya Hidup');
  String get physicalActivityLabel =>
      _t('Physical Activity', 'Aktiviti Fizikal');
  String get physicalActivityCategory =>
      _t('Physical Activity Category', 'Kategori Aktiviti Fizikal');
  String get physicalActivityScore =>
      _t('Physical Activity Score', 'Skor Aktiviti Fizikal');
  String get socialActivityLabel => _t('Social Activity', 'Aktiviti Sosial');
  String get socialActivityScore =>
      _t('Social Activity Score', 'Skor Aktiviti Sosial');
  String get smokingLabel => _t('Smoking', 'Merokok');
  String get alcoholLabel => _t('Alcohol', 'Alkohol');
  String get healthSummary => _t('Health Summary', 'Ringkasan Kesihatan');
  String get hypertensionLabel => _t('Hypertension', 'Hipertensi');
  String get hyperlipidemiaLabel => _t('Hyperlipidemia', 'Hiperlipidemia');
  String get diabetesLabel => _t('Diabetes', 'Diabetes');
  String get noData => _t('No data', 'Tiada data');
  String get completeHealthHistory =>
      _t('Complete health history', 'Lengkapkan sejarah kesihatan');
  String get bmiLabel => _t('BMI', 'BMI');
  String get weightLabel => _t('Weight', 'Berat');
  String get heightLabel => _t('Height', 'Tinggi');
  String get notProvided => _t('Not provided', 'Tidak dinyatakan');

  // Lifestyle Page - Additional
  String get smokingStatusDescription => _t(
      'Choose the option that best matches your current smoking habit.',
      'Pilih pilihan yang paling sepadan dengan tabiat merokok semasa anda.');
  String get exSmokerOption => _t('Ex-Smoker', 'Bekas Perokok');
  String get nonSmokerOption => _t('Non-Smoker', 'Bukan Perokok');
  String get smokerOption => _t('Smoker', 'Perokok');
  String get alcoholConsumptionTitle =>
      _t('Alcohol Consumption', 'Pengambilan Alkohol');
  String get alcoholDescription => _t(
      'Let us know if you currently drink alcoholic beverages.',
      'Beritahu kami jika anda mengambil minuman beralkohol.');
  String get socialActivityAssessment =>
      _t('Social Activity Assessment', 'Penilaian Aktiviti Sosial');
  String get socialActivityDescription => _t(
      'Complete the questionnaire to measure how often you engage with family, friends, hobbies, and community events.',
      'Lengkapkan soal selidik untuk mengukur kekerapan anda berinteraksi dengan keluarga, rakan, hobi, dan aktiviti komuniti.');
  String get physicalActivityAssessment =>
      _t('Physical Activity Assessment', 'Penilaian Aktiviti Fizikal');
  String get physicalActivityDescription => _t(
      'Complete the questionnaire to measure your physical activity levels.',
      'Lengkapkan soal selidik untuk mengukur tahap aktiviti fizikal anda.');
  String get noQuestionnaireYet => _t(
      'No questionnaire result yet. Tap the button below to start.',
      'Tiada keputusan soal selidik lagi. Tekan butang di bawah untuk mula.');
  String get startLifestyleQuestionnaire =>
      _t('Start Lifestyle Questionnaire', 'Mula Soal Selidik Gaya Hidup');
  String get retakeLifestyleQuestionnaire =>
      _t('Retake Lifestyle Questionnaire', 'Ulang Soal Selidik Gaya Hidup');
  String get startPhysicalActivityQuestionnaire => _t(
      'Start Physical Activity Questionnaire',
      'Mula Soal Selidik Aktiviti Fizikal');
  String get retakePhysicalActivityQuestionnaire => _t(
      'Retake Physical Activity Questionnaire',
      'Ulang Soal Selidik Aktiviti Fizikal');
  String get saveLifestyleInfo =>
      _t('Save Lifestyle Info', 'Simpan Maklumat Gaya Hidup');
  String get saving => _t('Saving...', 'Menyimpan...');
  String get lifestyleInfoSaved =>
      _t('Lifestyle information saved.', 'Maklumat gaya hidup disimpan.');
  String get pleaseCompleteAllLifestyle => _t(
      'Please complete all lifestyle selections.',
      'Sila lengkapkan semua pilihan gaya hidup.');
  String get regular => _t('Regular', 'Kerap');
  String get notRegular => _t('Not Regular', 'Tidak Kerap');

  // Lifestyle Page - Additional labels
  String get scoreLabel => _t('Score', 'Skor');
  String get notCompletedLabel => _t('Not completed', 'Tidak dilengkapkan');
  String get lifestyleQuestionnaireSaved => _t(
      'Lifestyle questionnaire saved as',
      'Soal selidik gaya hidup disimpan sebagai');
  String get physicalActivityQuestionnaireSaved => _t(
      'Physical activity questionnaire saved as',
      'Soal selidik aktiviti fizikal disimpan sebagai');

  // Questionnaire - Likert Scale Options
  String get verySeldom => _t('Very Seldom (at least once a year)',
      'Sangat Jarang (sekurang-kurangnya sekali setahun)');
  String get seldom => _t('Seldom (at least once a month)',
      'Jarang (sekurang-kurangnya sekali sebulan)');
  String get often => _t('Often (at least once a week)',
      'Kerap (sekurang-kurangnya sekali seminggu)');
  String get veryOften =>
      _t('Very Often (almost every day)', 'Sangat Kerap (hampir setiap hari)');
  String get questionLabel => _t('Question', 'Soalan');
  String get ofLabel => _t('of', 'daripada');
  String get useLikertScale => _t(
      'Use the Likert scale from 0 (Never) to 4 (Very Often).',
      'Gunakan skala Likert dari 0 (Tidak pernah) hingga 4 (Sangat Kerap).');
  String get previousQuestionLabel =>
      _t('Previous Question', 'Soalan Sebelumnya');
  String get progressLabel => _t('Progress', 'Kemajuan');
  String get pleaseAnswerAllActivities => _t(
      'Please answer all activities before finishing.',
      'Sila jawab semua aktiviti sebelum selesai.');
  String get complete => _t('Complete', 'Selesai');
  String get totalScore => _t('Total Score', 'Jumlah Skor');
  String get saveAndContinue => _t('Save & Continue', 'Simpan & Teruskan');
  String get previousQuestion => _t('Previous Question', 'Soalan Sebelumnya');

  // Social Activity Questions
  String get socialQ1 => _t("Dining out in hawker's stall or restaurant",
      'Makan di gerai atau restoran');
  String get socialQ2 => _t('Visiting relatives, neighbours, or friends',
      'Melawat saudara, jiran, atau rakan');
  String get socialQ3 => _t(
      'Attending or organizing parties', 'Menghadiri atau menganjurkan majlis');
  String get socialQ4 => _t(
      'Attending religious classes, motivational talks, workshops',
      'Menghadiri kelas agama, ceramah motivasi, bengkel');
  String get socialQ5 => _t(
      'Going to morning market, night market, shopping complex',
      'Pergi ke pasar pagi, pasar malam, kompleks membeli-belah');
  String get socialQ6 => _t(
      'Involved in club, society or neighbourhood association meeting',
      'Terlibat dalam mesyuarat kelab, persatuan atau persatuan kejiranan');
  String get socialQ7 => _t(
      'Involved in voluntary activities', 'Terlibat dalam aktiviti sukarela');
  String get socialQ8 => _t(
      'Going for vacation either in local or foreign countries',
      'Pergi bercuti sama ada di dalam atau luar negara');

  // Physical Activity Questions
  String get physicalQ1 => _t('Driving or riding bicycle, motorcycle, car, van',
      'Memandu atau menunggang basikal, motosikal, kereta, van');
  String get physicalQ2 =>
      _t('Gardening or rearing animals', 'Berkebun atau menternak haiwan');
  String get physicalQ3 => _t(
      'Involved in walking, cycling, tai chi, aerobic, poco poco, dancing',
      'Terlibat dalam berjalan, berbasikal, tai chi, aerobik, poco poco, menari');
  String get physicalQ4 => _t(
      'Involved in recreational activities such as golf, bowling, wau, or kite',
      'Terlibat dalam aktiviti rekreasi seperti golf, boling, wau, atau layang-layang');
  String get physicalQ5 =>
      _t('Help with household chores', 'Membantu dengan kerja rumah');
  String get physicalQ6 => _t('Prepare or assist in preparing food at home',
      'Menyediakan atau membantu menyediakan makanan di rumah');

  // History Page - Health Conditions
  String get hypertensionQuestion => _t(
      'Have you ever been diagnosed with high blood pressure?',
      'Adakah anda pernah didiagnosis dengan tekanan darah tinggi?');
  String get hyperlipidemiaQuestion => _t(
      'Have you ever been diagnosed with high cholesterol?',
      'Adakah anda pernah didiagnosis dengan kolesterol tinggi?');
  String get diabetesQuestion => _t(
      'Have you ever been diagnosed with diabetes?',
      'Adakah anda pernah didiagnosis dengan diabetes?');
  String get saved => _t('Saved!', 'Disimpan!');

  // Antropometri Page - Additional
  String get basicMeasurement => _t('Basic Measurement', 'Pengukuran Asas');
  String get physicalMeasurements =>
      _t('Physical Measurements', 'Pengukuran Fizikal');
  String get bmiKgM2 => _t('BMI (kg/m²)', 'BMI (kg/m²)');
  String get bmiVisualIndicator =>
      _t('BMI Visual Indicator', 'Penunjuk Visual BMI');
  String get bmiRangeGuide => _t('BMI Range Guide', 'Panduan Julat BMI');
  String get underweight => _t('Underweight', 'Kurang Berat');
  String get normal => _t('Normal', 'Normal');
  String get overweight => _t('Overweight', 'Berat Berlebihan');
  String get enterHeightAndWeight =>
      _t('Enter height and weight', 'Masukkan tinggi dan berat');
  String get pleaseEnterHeightAndWeight =>
      _t('Please enter height and weight', 'Sila masukkan tinggi dan berat');
  String get physicalMeasurementsSaved => _t(
      'Physical measurements saved successfully!',
      'Pengukuran fizikal berjaya disimpan!');
  String get maintainHealthyBmi => _t(
      'Maintain a healthy BMI between 22-27 for optimal health',
      'Kekalkan BMI yang sihat antara 22-27 untuk kesihatan optimum');
  String get heightTooltip => _t('Height in centimeters (cm). Example: 165.5',
      'Tinggi dalam sentimeter (cm). Contoh: 165.5');
  String get weightTooltip => _t('Weight in kilograms (kg). Example: 65.2',
      'Berat dalam kilogram (kg). Contoh: 65.2');

  // Test Navigation Page - Additional
  String get completeAllThreeAssessments => _t(
      'Complete all three assessments to continue',
      'Lengkapkan ketiga-tiga penilaian untuk meneruskan');
  String get gdsTitle => _t('GDS', 'GDS');
  String get gdsSubtitle =>
      _t('Geriatric Depression Scale', 'Skala Kemurungan Geriatrik');
  String get iadlTitle => _t('IADL', 'IADL');
  String get iadlSubtitle => _t('Instrumental Activity of Daily Living',
      'Aktiviti Instrumental Kehidupan Harian');
  String get adlTitle => _t('ADL', 'ADL');
  String get adlSubtitle =>
      _t('Activity of Daily Living', 'Aktiviti Kehidupan Harian');

  // Additional common messages
  String get confirmExit => _t('Confirm Exit', 'Sahkan Keluar');
  String get exitMessage =>
      _t('Are you sure you want to exit?', 'Adakah anda pasti mahu keluar?');
  String get dataWillBeLost => _t('Your unsaved data will be lost.',
      'Data anda yang tidak disimpan akan hilang.');

  // ADL Test Page
  String get adlAssessment => _t('ADL Assessment', 'Penilaian ADL');
  String get adlTestComplete => _t('ADL Test Complete', 'Ujian ADL Selesai');
  String get yourScore => _t('Your Score', 'Skor Anda');
  String get independent => _t('Independent', 'Berdikari');
  String get dependent =>
      _t('Dependent on others', 'Bergantung pada orang lain');
  String questionOf(int current, int total) =>
      _t('Question $current of $total', 'Soalan $current daripada $total');

  // ADL Questions
  String get adlBathing => _t('Bathing', 'Mandi');
  String get adlDressing => _t('Dressing', 'Memakai pakaian');
  String get adlToilet => _t('Moving to toilet (including cleaning)',
      'Pergerakan ke tandas (termasuk membersihkan)');
  String get adlSitStand => _t('Sit and stand', 'Bangun dan duduk');
  String get adlExcretion => _t('Excretion', 'Pembuangan air kencing/najis');
  String get adlEating => _t('Eating', 'Makan');

  // ADL Interpretations
  String get adlExcellent => _t('Excellent independence in daily activities.',
      'Kebebasan yang sangat baik dalam aktiviti harian.');
  String get adlGood => _t('Good independence with some assistance needed.',
      'Kebebasan yang baik dengan beberapa bantuan diperlukan.');
  String get adlSignificant => _t(
      'Significant assistance required for daily activities.',
      'Bantuan yang ketara diperlukan untuk aktiviti harian.');

  // GDS Test Page
  String get gdsDepressionScale =>
      _t('Geriatric Depression Scale', 'Skala Kemurungan Geriatrik');
  String get gdsTestComplete => _t('GDS Test Complete', 'Ujian GDS Selesai');

  // GDS Questions
  String get gdsQ1 => _t('Are you satisfied with your life?',
      'Adakah anda berpuas hati dengan kehidupan anda?');
  String get gdsQ2 => _t(
      'Have you dropped many of your activities and interests?',
      'Adakah kegiatan harian anda semakin berkurangan?');
  String get gdsQ3 => _t('Do you feel that your life is not meaningful?',
      'Adakah anda rasa kehidupan anda tidak bermakna?');
  String get gdsQ4 => _t(
      'Do you often get bored?', 'Adakah anda sering berasa jemu atau bosan?');
  String get gdsQ5 => _t('Are you in good spirits most of the time?',
      'Adakah anda selalu dalam keadaan ceria?');
  String get gdsQ6 => _t(
      'Are you afraid that something bad is going to happen to you?',
      'Adakah anda berasa bimbang sesuatu yang tidak baik akan berlaku kepada diri anda?');
  String get gdsQ7 => _t('Do you feel happy most of the time?',
      'Adakah anda berasa gembira selalu?');
  String get gdsQ8 => _t(
      'Do you often feel helpless?', 'Adakah anda selalu berasa tidak upaya?');
  String get gdsQ9 => _t(
      'Do you prefer to stay at home rather than going out and doing new things?',
      'Adakah anda lebih suka duduk di rumah sahaja daripada keluar dan mencuba sesuatu yang baru?');
  String get gdsQ10 => _t(
      'Do you feel you have more problems with memory than others?',
      'Adakah anda rasa bermasalah dari segi ingatan berbanding orang lain?');
  String get gdsQ11 => _t('Do you think it is lucky to be in your life now?',
      'Adakah anda berasa bertuah dalam kehidupan sekarang?');
  String get gdsQ12 => _t('Do you feel pretty worthless the way you are now?',
      'Adakah anda kadang-kadang merasa diri anda sudah tidak berguna?');
  String get gdsQ13 =>
      _t('Do you feel full of energy?', 'Adakah anda berasa penuh tenaga?');
  String get gdsQ14 => _t(
      'Do you feel that your current situation is hopeless?',
      'Adakah anda merasa tiada harapan dalam keadaan sekarang?');
  String get gdsQ15 => _t(
      'Do you think that most people are better off than you are?',
      'Adakah anda rasa keadaan orang lain lebih baik daripada anda?');

  // GDS Interpretations
  String get gdsNormal => _t('Normal mood. No significant depression symptoms.',
      'Mood normal. Tiada simptom kemurungan yang ketara.');
  String get gdsMild => _t('Mild depression. Consider monitoring your mood.',
      'Kemurungan ringan. Pertimbangkan untuk memantau mood anda.');
  String get gdsSevere => _t(
      'Moderate to severe depression. Consider seeking professional help.',
      'Kemurungan sederhana hingga teruk. Pertimbangkan untuk mendapatkan bantuan profesional.');

  // Demographic Form Labels
  String get demographicInfo =>
      _t('Demographic Information', 'Maklumat Demografi');
  String get enterFullName =>
      _t('Enter your full name', 'Masukkan nama penuh anda');
  String get selectYourGender => _t('Select your gender', 'Pilih jantina anda');
  String get selectYourRace => _t('Select your race', 'Pilih bangsa anda');
  String get selectYourMaritalStatus =>
      _t('Select your marital status', 'Pilih status perkahwinan anda');
  String get educationYears => _t('Years of Education', 'Tahun Pendidikan');
  String get selectYourEducationLevel =>
      _t('Select your education level', 'Pilih tahap pendidikan anda');
  String get selectYourState => _t('Select your state', 'Pilih negeri anda');
  String get selectYourDistrict =>
      _t('Select your district', 'Pilih daerah anda');
  String get enterPhoneNo =>
      _t('Enter your phone number', 'Masukkan nombor telefon anda');
  String get firstSelectState =>
      _t('First select a state', 'Pilih negeri terlebih dahulu');

  // IADL Test Page
  String get iadlAssessment => _t('IADL Assessment', 'Penilaian IADL');
  String get iadlTestComplete => _t('IADL Test Complete', 'Ujian IADL Selesai');

  // IADL Questions
  String get iadlQ1 => _t('Can you use the mobile phone?',
      'Adakah anda boleh menggunakan telefon bimbit?');
  String get iadlQ2 => _t('Can you go shopping for groceries and clothes?',
      'Adakah anda boleh keluar membeli barang keperluan harian atau pakaian, sekiranya ada kemudahan pengangkutan?');
  String get iadlQ3 =>
      _t('Can you do housework?', 'Adakah anda boleh melakukan kerja rumah?');
  String get iadlQ4 => _t(
      'Can you go somewhere further away? (more than 100m)?',
      'Bolehkah anda pergi ke suatu tempat yang jauh, lebih 100 meter, contohnya jarak 5 buah rumah teres?');
  String get iadlQ5 => _t('Can you handle your own money?',
      'Dalam pengurusan wang, adakah anda boleh menguruskan wang sendiri?');
  String get iadlQ6 => _t('Can you prepare your own meals?',
      'Adakah anda boleh menyediakan makanan sendiri?');
  String get iadlQ7 =>
      _t('Can you do your own laundry?', 'Adakah anda boleh membasuh sendiri?');
  String get iadlQ8 => _t('Can you take your own medicine?',
      'Adakah anda boleh mengambil ubat sendiri?');

  // IADL Answer Options
  String get canDoItMyself => _t('Can do it myself', 'Boleh buat sendiri');
  String get withLittleHelp =>
      _t('With a little help', 'Dengan sedikit bantuan');
  String get unableTo => _t('Unable to', 'Tidak boleh');

  // IADL Interpretations
  String get iadlExcellent => _t('Excellent instrumental independence.',
      'Kebebasan instrumental yang sangat baik.');
  String get iadlGood => _t(
      'Good instrumental independence with some assistance.',
      'Kebebasan instrumental yang baik dengan sedikit bantuan.');
  String get iadlModerate => _t(
      'Moderate assistance needed for instrumental activities.',
      'Bantuan sederhana diperlukan untuk aktiviti instrumental.');
  String get iadlSignificant => _t(
      'Significant assistance required for instrumental activities.',
      'Bantuan yang ketara diperlukan untuk aktiviti instrumental.');

  // Demographic Form - Additional
  String get genderAutoCalculated => _t(
      'Gender is automatically determined from your IC number and cannot be changed',
      'Jantina ditentukan secara automatik dari nombor IC anda dan tidak boleh diubah');
  String get yearsOfFormalEducation =>
      _t('Years of Formal Education', 'Tahun Pendidikan Formal');
  String get genderWillBeAutoFilled => _t(
      'Gender will be auto-filled from IC number',
      'Jantina akan diisi secara automatik dari nombor IC');
  String get selectGender => _t('Select gender', 'Pilih jantina');
  String get maritalStatus => _t('Marital Status', 'Status Perkahwinan');

  // Diet Assessment - MY-MINDD
  String get dietAssessment =>
      _t('MY-MINDD© Diet Assessment', 'Penilaian Diet MY-MINDD©');
  String get brainHealthyFoods =>
      _t('Brain-Healthy Foods', 'Makanan Sihat Otak');
  String get limitForBrainHealth =>
      _t('Limit for Brain Health', 'Had untuk Kesihatan Otak');
  String get wholeGrains => _t('Whole Grains', 'Bijirin Penuh');
  String get greenLeafyVegetables =>
      _t('Green Leafy Vegetables', 'Sayuran Berdaun Hijau');
  String get flavonoidRichFruits =>
      _t('Flavonoid-rich Fruits', 'Buah-buahan Kaya Flavonoid');
  String get dessertsSweetened =>
      _t('Desserts & Sweetened Beverages', 'Pencuci Mulut & Minuman Manis');
  String get friedFastFoods =>
      _t('Fried/Fast Foods', 'Makanan Bergoreng/Segera');
  String get notScored => _t('Not scored', 'Tidak dinilai');
  String get instructionText1 => _t(
      '1. Please report your consumption of each food item in this group.',
      '1. Sila laporkan pengambilan anda bagi setiap jenis makanan dalam kumpulan ini.');
  String get instructionText2 => _t('2. Skip any food that you do not take.',
      '2. Langkau sebarang makanan yang anda tidak ambil.');
  String get submitSaveScore =>
      _t('Submit & Save Score', 'Hantar & Simpan Skor');
  String get totalDietScore =>
      _t('Total MY-MINDD© Diet Score', 'Jumlah Skor Diet MY-MINDD©');
  String get pleaseFillAllFoods => _t(
      'Please report all food items before submitting',
      'Sila laporkan semua item makanan sebelum menghantar');
  String get assessmentIncomplete =>
      _t('Assessment Incomplete', 'Penilaian Tidak Lengkap');
  String get mustCompleteAll => _t(
      'You must complete all food assessments before proceeding.',
      'Anda mesti melengkapkan semua penilaian makanan sebelum meneruskan.');
  String completeMore(int n) =>
      _t('Complete $n more assessments', 'Lengkapkan $n lagi penilaian');
  String get continueAssessment =>
      _t('Continue Assessment', 'Teruskan Penilaian');

  // Helper methods to translate database values
  String translateGender(String? gender) {
    if (gender == null) return '—';
    if (Language.code == 'ms') {
      if (gender == 'Male') return 'Lelaki';
      if (gender == 'Female') return 'Perempuan';
    }
    return gender;
  }

  String translateWorkingStatus(String? status) {
    if (status == null) return notProvided;
    if (Language.code == 'ms') {
      if (status == 'Working') return 'Bekerja';
      if (status == 'Not Working') return 'Tidak Bekerja';
      if (status == 'Retired') return 'Bersara';
      if (status == 'Yes') return 'Ya';
      if (status == 'No') return 'Tidak';
    }
    return status;
  }

  String translateMaritalStatus(String? status) {
    if (status == null) return '—';
    if (Language.code == 'ms') {
      if (status == 'Married') return 'Berkahwin';
      if (status == 'Widowed/Divorced') return 'Balu/Bercerai';
      if (status == 'Single') return 'Bujang';
      if (status == 'Separated') return 'Berpisah';
    }
    return status;
  }

  String translateRace(String? race) {
    if (race == null) return '—';
    if (Language.code == 'ms') {
      if (race == 'Malay') return 'Melayu';
      if (race == 'Chinese') return 'Cina';
      if (race == 'Indian') return 'India';
    }
    return race;
  }

  String translateSmokingStatus(String? status) {
    if (status == null) return '—';
    if (Language.code == 'ms') {
      if (status == 'Smoker') return smokerOption;
      if (status == 'Ex-Smoker' || status == 'Former smoker')
        return exSmokerOption;
      if (status == 'Non-Smoker' || status == 'Non-smoker')
        return nonSmokerOption;
    }
    return status;
  }

  String translateAlcoholConsumption(String? status) {
    if (status == null) return '—';
    if (Language.code == 'ms') {
      // English to Malay
      if (status == 'Yes') return 'Ya';
      if (status == 'No') return 'Tidak';
    } else {
      // Malay to English
      if (status == 'Ya') return 'Yes';
      if (status == 'Tidak') return 'No';
    }
    return status;
  }

  String translateEducationLevel(String? level) {
    if (level == null) return notProvided;
    if (Language.code == 'ms') {
      switch (level) {
        case 'No Schooling':
          return 'Tiada Persekolahan';
        case 'Primary School':
          return 'Sekolah Rendah';
        case 'Secondary School/PMR/SPM':
          return 'Sekolah Menengah/PMR/SPM';
        case 'Diploma':
          return 'Diploma';
        case 'Certificate/Degree':
          return 'Sijil/Ijazah';
        case 'Master':
          return 'Sarjana';
        case 'PhD':
          return 'PhD';
      }
    }
    return level;
  }

  String translateActivityLevel(String? level) {
    if (level == null) return notProvided;
    if (Language.code == 'ms') {
      if (level == 'Frequent') return 'Kerap';
      if (level == 'Sometimes') return 'Kadang-kadang';
      if (level == 'Never') return 'Tidak pernah';
      if (level == 'Rarely') return 'Jarang';
      if (level == 'Regular') return 'Kerap';
      if (level == 'Not Regular') return 'Tidak Kerap';
    }
    return level;
  }

  String translateHealthCondition(String? condition) {
    if (condition == null) return '—';
    if (Language.code == 'ms') {
      if (condition == 'Yes') return 'Ya';
      if (condition == 'No') return 'Tidak';
    }
    return condition;
  }

  String translateBMICategory(String category) {
    if (Language.code == 'ms') {
      if (category == 'Overweight') return 'Berat Berlebihan';
      if (category == 'Normal') return 'Normal';
      if (category == 'Underweight') return 'Kurang Berat';
    }
    return category;
  }

  // History Test Page
  String get yourTestHistory => _t('Your Test History', 'Sejarah Ujian Anda');
  String get yourTestProgress =>
      _t('Your Test Progress', 'Kemajuan Ujian Anda');
  String get trackYourAssessmentHistory =>
      _t('Track your assessment history', 'Jejak sejarah penilaian anda');
  String get noHistoryYet => _t('No History Yet', 'Tiada Sejarah Lagi');
  String get completeFirstAssessmentMessage => _t(
      'Complete your first assessment to see\nyour test history and track progress over time.',
      'Lengkapkan penilaian pertama anda untuk melihat\nsejarah ujian anda dan jejak kemajuan dari masa ke masa.');
  String get assessmentHistory => _t('Assessment History', 'Sejarah Penilaian');
  String get noAssessmentsYet =>
      _t('No assessments yet', 'Tiada penilaian lagi');
  String get testSession => _t('Test Session', 'Sesi Ujian');
  String get test => _t('test', 'ujian');
  String get mciRiskLabel => _t('MCI Risk', 'Risiko MCI');
  String get assessmentDetails => _t('Assessment Details', 'Butiran Penilaian');
  String get testSessionDetails =>
      _t('Test Session Details', 'Butiran Sesi Ujian');
  String get dateLabel => _t('Date', 'Tarikh');
  String get assessmentScores => _t('Assessment Scores', 'Skor Penilaian');
  String get smokingStatusLabel => _t('Smoking Status', 'Status Merokok');
  String get alcoholConsumptionLabel =>
      _t('Alcohol Consumption', 'Pengambilan Alkohol');

  // Food Pages - Common
  String get wholeGrainsIntake =>
      _t('Whole Grains Intake', 'Pengambilan Bijirin Penuh');
  String get reportConsumption => _t(
      'Report your consumption of each whole grain food item',
      'Laporkan pengambilan anda bagi setiap item makanan bijirin penuh');
  String get yourMyMinddScore =>
      _t('Your MY-MINDD Score', 'Skor MY-MINDD Anda');
  String get wholeGrain => _t('Whole Grain', 'Bijirin Penuh');
  String get continueToNextAssessment =>
      _t('Continue to Next Assessment', 'Teruskan ke Penilaian Seterusnya');
  String get howOftenConsume =>
      _t('How often do you consume this?', 'Berapa kerap anda mengambil ini?');
  String get daily => _t('Daily', 'Harian');
  String get weekly => _t('Weekly', 'Mingguan');
  String get monthly => _t('Monthly', 'Bulanan');
  String get skip => _t('Skip', 'Langkau');
  String howManyTimesPer(String period) =>
      _t('How many times per $period?', 'Berapa kali setiap $period?');
  String get howMuchConsume =>
      _t('How much do you consume?', 'Berapa banyak yang anda ambil?');
  String get servingSizeGuide =>
      _t('Serving Size Guide', 'Panduan Saiz Hidangan');
  String get notConsumed => _t('Not consumed', 'Tidak diambil');
  String servingEquals(String description) =>
      _t('1 serving = $description', '1 hidangan = $description');
  String get times => _t('times', 'kali');
  String timeOrTimes(int count) =>
      _t(count == 1 ? 'time' : 'times', count == 1 ? 'kali' : 'kali');
  String get serving => _t('serving', 'hidangan');
  String get servings => _t('servings', 'hidangan');
  String servingOrServings(int count) => _t(count == 1 ? 'serving' : 'servings',
      count == 1 ? 'hidangan' : 'hidangan');
  String get scrollToSubmit => _t('Scroll to Submit', 'Tatal untuk Hantar');
  String get alertTitle => _t('Alert!', 'Amaran!');
  String get nonFriedFishNote => _t('Only include non-fried fish.',
      'Hanya masukkan ikan yang tidak digoreng.');
  String get nonFriedPoultryNote => _t('Only include non-fried poultry.',
      'Hanya masukkan ayam yang tidak digoreng.');
  String get iUnderstand => _t('I Understand', 'Saya Faham');

  // Whole Grains - Food Items
  String get brownRice => _t('Brown Rice', 'Beras Perang');
  String get chapati => _t('Chapati', 'Chapati');
  String get corn => _t('Corn', 'Jagung');
  String get breakfastCereal => _t('Breakfast Cereal', 'Bijirin Sarapan');
  String get instantOats => _t('Instant Oats', 'Oat Segera');
  String get wholeGrainBread => _t('Whole Grain Bread', 'Roti Bijirin Penuh');
  String get wholeMealBread => _t('Whole Meal Bread', 'Roti Gandum Penuh');
  String get wholemealCracker => _t('Wholemeal Cracker', 'Biskut Gandum Penuh');
  String get millet => _t('Millet', 'Milet');
  String get rolledOats => _t('Rolled Oats', 'Rolled Oats');
  String get cornflakesEmpingJagung => _t('Cornflakes', 'Emping Jagung');
  String get nestum => _t('Nestum', 'Nestum');
  String get oatCrackers => _t('Oat Crackers', 'Biskut Oat');

  // Whole Grains - Serving Descriptions
  String get brownRiceServing1 =>
      _t('1 serving = 1 small bowl', '1 hidangan = 1 mangkuk kecil');
  String get brownRiceServing2 =>
      _t('1 serving = 2 scoops (flat)', '1 hidangan = 2 sudu (rata)');
  String get chapatiServing =>
      _t('1 serving = 1 piece', '1 hidangan = 1 keping');
  String get cornServing => _t('1 serving = 1 piece', '1 hidangan = 1 keping');
  String get breakfastCerealServing =>
      _t('1 serving = 1 cup', '1 hidangan = 1 cawan');
  String get instantOatsServing => _t('1 serving = 6 tablespoons (heap) (40g)',
      '1 hidangan = 6 sudu besar (penuh) (40g)');
  String get wholeGrainBreadServing =>
      _t('1 serving = 2 slice', '1 hidangan = 2 keping');
  String get wholeMealBreadServing =>
      _t('1 serving = 2 slice', '1 hidangan = 2 keping');
  String get wholemealCrackerServing =>
      _t('1 serving = 6 pieces', '1 hidangan = 6 keping');
  String get milletServing => _t(
      '1 serving = 3 tablespoon (heap)', '1 hidangan = 3 sudu besar (penuh)');
  String get rolledOatsServing => _t(
      '1 serving = 3 tablespoon (heap)', '1 hidangan = 3 sudu besar (penuh)');
  String get cornflakesServing =>
      _t('1 serving = 1 cup (30g)', '1 hidangan = 1 cawan (30g)');
  String get nestumServing => _t('1 serving = 6 tablespoons (heap) (40g)',
      '1 hidangan = 6 sudu besar (penuh) (40g)');
  String get oatCrackersServing =>
      _t('1 serving = 6 pieces', '1 hidangan = 6 keping');

  // Green Leafy Vegetables - Food Items
  String get greenLeafyVegetablesIntake =>
      _t('Green Leafy Vegetables Intake', 'Pengambilan Sayuran Berdaun Hijau');
  String get reportGreenLeafyConsumption => _t(
      'Report your consumption of each green leafy vegetable item',
      'Laporkan pengambilan anda bagi setiap item sayuran berdaun hijau');
  String get chineseCabbage => _t('Chinese cabbage', 'Kobis Cina');
  String get spinach => _t('Spinach', 'Bayam');
  String get lettuceLeaves => _t('Lettuce leaves', 'Daun Salad');
  String get chineseKale => _t('Chinese kale', 'Kailan');
  String get waterSpinach => _t('Water spinach', 'Kangkung');
  String get tapiocaLeaves => _t('Tapioca leaves', 'Pucuk Ubi');
  String get mustardGreens => _t('Mustard greens', 'Sawi');
  String get watercress => _t('Watercress', 'Selada Air');
  String get bokChoy => _t('Bok choy', 'Bok Choy');
  String get choysum => _t('Choysum', 'Sawi Cina');
  String get pegaga => _t('Pegaga', 'Pegaga');
  String get brazilianSpinach => _t('Brazilian spinach', 'Bayam Brazil');
  String get daunSelom => _t('Daun Selom', 'Daun Selom');
  String get cekurManis => _t('Cekur Manis', 'Cekur Manis');

  // Green Leafy Vegetables - Serving Descriptions
  String get greenLeafyServing =>
      _t('1 serving = 1/2 cup (cooked)', '1 hidangan = 1/2 cawan (dimasak)');
  String get greenLeafyServingRaw =>
      _t('1 serving = 1 cup (raw)', '1 hidangan = 1 cawan (mentah)');

  // Other Vegetables - Common
  String get otherVegetablesIntake =>
      _t('Other Vegetables Intake', 'Pengambilan Sayuran Lain');
  String get reportOtherVegetablesConsumption => _t(
      'Report your consumption of each other vegetable item',
      'Laporkan pengambilan anda bagi setiap item sayuran lain');
  String get otherVegetables => _t('Other Vegetables', 'Sayuran Lain');
  String get otherVegetablesServing => _t(
      '1 serving = 1/2 cup (cooked vegetables)',
      '1 hidangan = 1/2 cawan (sayuran dimasak)');

  // Other Vegetables - Food Items (common ones that might be reused)
  String get broccoli => _t('Broccoli', 'Brokoli');
  String get cauliflower => _t('Cauliflower', 'Bunga Kobis');
  String get cabbage => _t('Cabbage', 'Kobis Bulat');
  String get okra => _t('Okra', 'Bendi');
  String get greenBean => _t('Green bean', 'Kacang Botor');
  String get spongeGourd => _t('Sponge gourd', 'Petola');
  String get bambooShoots => _t('Bamboo shoots', 'Rebung');
  String get lotusRoot => _t('Lotus root', 'Akar Teratai');
  String get bottleGourd => _t('Bottle gourd', 'Labu Air');
  String get ulamRaja => _t('Ulam raja', 'Ulam Raja');
  String get cucumber => _t('Cucumber', 'Timun');
  String get petai => _t('Petai', 'Petai');
  String get jering => _t('Jering', 'Jering');
  String get potato => _t('Potato', 'Ubi Kentang');
  String get sweetPotato => _t('Sweet potato', 'Ubi Keledek');
  String get tomato => _t('Tomato', 'Tomato');
  String get brinjal => _t('Brinjal', 'Terung');
  String get pumpkin => _t('Pumpkin', 'Labu');
  String get bitterGourd => _t('Bitter gourd', 'Peria');
  String get jantungPisang => _t('Jantung pisang', 'Jantung Pisang');
  String get carrot => _t('Carrot', 'Lobak Merah');
  String get pucukGajus => _t('Pucuk Gajus', 'Pucuk Gajus');
  String get pucukBetik => _t('Pucuk Betik', 'Pucuk Betik');
  String get basil => _t('Basil', 'Selasih');
  String get kesum => _t('Kesum', 'Kesum');

  // Flavonoid Fruits - Common
  String get flavonoidFruitsIntake => _t(
      'Flavonoid-rich Fruits Intake', 'Pengambilan Buah-buahan Kaya Flavonoid');
  String get reportFlavonoidConsumption => _t(
      'Report your consumption of each flavonoid-rich fruit item',
      'Laporkan pengambilan anda bagi setiap item buah-buahan kaya flavonoid');
  String get flavonoidFruits =>
      _t('Flavonoid-rich Fruits', 'Buah-buahan Kaya Flavonoid');

  // Deep Sea Fish - Common
  String get deepSeaFishIntake =>
      _t('Deep-sea Fish Intake', 'Pengambilan Ikan Laut Dalam');
  String get reportDeepSeaFishConsumption => _t(
      'Report your consumption of each deep-sea fish item',
      'Laporkan pengambilan anda bagi setiap item ikan laut dalam');
  String get deepSeaFish => _t('Deep-sea Fish', 'Ikan Laut Dalam');

  // Legumes & Soy - Common
  String get legumesSoyIntake =>
      _t('Legumes & Soy Intake', 'Pengambilan Kekacang & Soya');
  String get reportLegumesSoyConsumption => _t(
      'Report your consumption of each legume and soy item',
      'Laporkan pengambilan anda bagi setiap item kekacang dan soya');
  String get legumesSoy => _t('Legumes & Soy', 'Kekacang & Soya');

  // Poultry - Common
  String get poultryIntake => _t('Poultry Intake', 'Pengambilan Ayam');
  String get reportPoultryConsumption =>
      _t('Report your poultry consumption', 'Laporkan pengambilan ayam anda');
  String get poultry => _t('Poultry', 'Ayam');

  // Desserts - Common
  String get dessertsIntake => _t('Desserts & Sweetened Beverages Intake',
      'Pengambilan Pencuci Mulut & Minuman Manis');
  String get reportDessertsConsumption => _t(
      'Report your consumption of each dessert and sweetened beverage item',
      'Laporkan pengambilan anda bagi setiap item pencuci mulut dan minuman manis');
  String get desserts =>
      _t('Desserts & Sweetened Beverages', 'Pencuci Mulut & Minuman Manis');

  // Butter & Margarine - Common
  String get butterMargarineIntake =>
      _t('Butter & Margarine Intake', 'Pengambilan Mentega & Marjerin');
  String get reportButterMargarineConsumption => _t(
      'Report your consumption of each butter and margarine item',
      'Laporkan pengambilan anda bagi setiap item mentega dan marjerin');
  String get butterMargarine => _t('Butter & Margarine', 'Mentega & Marjerin');

  // Red Meat - Common
  String get redMeatIntake => _t('Red Meat Intake', 'Pengambilan Daging Merah');
  String get reportRedMeatConsumption => _t(
      'Report your consumption of each red meat item',
      'Laporkan pengambilan anda bagi setiap item daging merah');
  String get redMeat => _t('Red Meat', 'Daging Merah');

  // Fried Foods - Common
  String get friedFoodsIntake =>
      _t('Fried/Fast Foods Intake', 'Pengambilan Makanan Bergoreng/Segera');
  String get reportFriedFoodsConsumption => _t(
      'Report your consumption of each fried/fast food item',
      'Laporkan pengambilan anda bagi setiap item makanan bergoreng/segera');
  String get friedFoods => _t('Fried Foods', 'Makanan Bergoreng');

  // Flavonoid Fruits - Food Items (Malay values to be filled)
  String get pomegranate => _t('Pomegranate', 'Delima');
  String get plum => _t('Plum', 'Plum');
  String get orange => _t('Orange', 'Oren');
  String get peachWithSkin => _t('Peach with Skin', 'Pic Berkulit');
  String get redGreenApple => _t('Red/Green Apple', 'Epal Merah/Hijau');
  String get roselle => _t('Roselle', 'Roselle');
  String get blueberry => _t('Blueberry', 'Blueberi');
  String get banana => _t('Banana', 'Pisang');
  String get blackGrape => _t('Black Grape', 'Anggur Hitam');
  String get redDragonFruit => _t('Red Dragon Fruit', 'Buah Naga Merah');
  String get driedPrune => _t('Dried Prune', 'Prun Kering');
  String get driedFigs => _t('Dried Figs', 'Buah Tin Kering');
  String get date => _t('Date', 'Kurma');
  String get raisin => _t('Raisin', 'Kismis');

  // Deep-sea Fish - Food Items (Malay values to be filled)
  String get tenggiri => _t('Tenggiri', 'Tenggiri');
  String get salmon => _t('Salmon', 'Salmon');
  String get sardine => _t('Sardine', 'Sardin');
  String get indianMackerel => _t('Indian mackerel', 'Kembung');
  String get selayang => _t('Selayang', 'Selayang');
  String get selarKuning => _t('Selar kuning', 'Selar kuning');
  String get lolong => _t('Lolong', 'Lolong');
  String get terubok => _t('Terubok', 'Terubok');
  String get cencaru => _t('Cencaru', 'Cencaru');
  String get senanging => _t('Senanging', 'Senanging');
  String get ikanCermin => _t('Ikan cermin', 'Ikan cermin');
  String get bawalHitam => _t('Bawal hitam', 'Bawal hitam');
  String get catfish => _t('Catfish', 'Ikan Keli');

  // Legumes & Soy - Food Items (Malay values to be filled)
  String get peanuts => _t('Peanuts', 'Kacang Tanah');
  String get almond => _t('Almond', 'Badam');
  String get pecans => _t('Pecans', 'Pecan');
  String get walnut => _t('Walnut', 'Walnut');
  String get cashewNuts => _t('Cashew nuts', 'Kacang Gajus');
  String get sunflowerSeed => _t('Sunflower seed', 'Kuaci');
  String get pistachio => _t('Pistachio', 'Kacang Pistachio');
  String get pumpkinSeed => _t('Pumpkin seed', 'Biji Labu');
  String get chickpeas => _t('Chickpeas', 'Kacang Kuda');
  String get bakedBeans => _t('Baked beans', 'Kacang Panggang');
  String get tempeh => _t('Tempeh', 'Tempeh');
  String get tauhu => _t('Tauhu', 'Tauhu');
  String get softTauhu => _t('Soft tauhu', 'Tauhu lembut');
  String get tauKua => _t('Tau kua', 'Tau kua');
  String get fucok => _t('Fucok', 'Fucok');
  String get dhalGravy => _t('Dhal gravy', 'Kuah Dhal');
  String get peanutGravy => _t('Peanut gravy', 'Kuah Kacang');

  // Poultry - Food Items (Malay values to be filled)
  String get chicken => _t('Chicken', 'Ayam');

  // Butter & Margarine - Food Items (Malay values to be filled)
  String get butter => _t('Butter', 'Mentega');
  String get margarine => _t('Margarine', 'Marjerin');

  // Red Meat - Food Items (Malay values to be filled)
  String get beef => _t('Beef', 'Daging Lembu');
  String get pork => _t('Pork', 'Daging Babi');
  String get lamb => _t('Lamb', 'Daging Kambing');

  // Fried Foods - Food Items (Malay values to be filled)
  String get keropokIkan => _t('Keropok ikan', 'Keropok ikan');
  String get pisangGoreng => _t('Pisang goreng', 'Pisang goreng');
  String get keropokLekor => _t('Keropok lekor', 'Keropok lekor');
  String get kerepekUbiKayu => _t('Kerepek ubi kayu/ubi kentang/bawang/pisang',
      'Kerepek ubi kayu/ubi kentang/bawang/pisang');
  String get rempeyek => _t('Rempeyek', 'Rempeyek');
  String get cempedakGoreng => _t('Cempedak goreng', 'Cempedak goreng');
  String get cucurUdang => _t('Cucur udang', 'Cucur udang');
  String get cucurBawang => _t('Cucur bawang', 'Cucur bawang');
  String get cucurBilis => _t('Cucur bilis', 'Cucur bilis');
  String get karipap => _t('Karipap', 'Karipap');
  String get popia => _t('Popia', 'Popia');
  String get vadai => _t('Vadai', 'Vadai');
  String get hamChimPeng => _t('Ham-chim-peng', 'Ham-chim-peng');
  String get puri => _t('Puri', 'Puri');
  String get keria => _t('Keria', 'Keria');
  String get peneram => _t('Peneram', 'Peneram');
  String get friedDoughstick => _t('Fried doughstick', 'Char Kue');
  String get frenchFries => _t('French fries', 'Kentang goreng');
  String get nugget => _t('Nugget', 'Nugget');
  String get samosa => _t('Samosa', 'Samosa');
  String get cucurBadak => _t('Cucur badak', 'Cucur badak');
  String get cekodokPisang => _t('Cekodok pisang', 'Cekodok pisang');
  String get cekMek => _t('Cek mek', 'Cek mek');
  String get keledekGoreng => _t('Keledek goreng', 'Keledek goreng');
  String get kasturi => _t('Kasturi', 'Kasturi');
  String get rotiGoreng => _t('Roti goreng', 'Roti goreng');
  String get muruku => _t('Muruku', 'Muruku');
  String get beefChickenBurger =>
      _t('Beef/Chicken Burger', 'Burger daging/ayam');
  String get friedChicken => _t('Fried chicken', 'Ayam goreng');
  String get fishSquidBalls => _t('Fish/Squid balls', 'Bebola ikan/sotong');
  String get sausage => _t('Sausage', 'Sosej');
  String get pizza => _t('Pizza', 'Piza');

  // Desserts & Sweetened Beverages - Food Items (Malay values to be filled)
  String get pulutPanggang => _t('Pulut panggang', 'Pulut panggang');
  String get kuihApam => _t('Kuih apam', 'Kuih apam');
  String get pauKaya =>
      _t('Pau kaya/kacang merah/kelapa', 'Pau kaya/kacang merah/kelapa');
  String get kuihTalam => _t(
      'Kuih talam/kasui/kuih lapis/seri muka/bingka/sekaya pulut',
      'Kuih talam/kasui/kuih lapis/seri muka/bingka/sekaya pulut');
  String get lepatUbiPisang =>
      _t('Lepat ubi/lepat pisang', 'Lepat ubi/lepat pisang');
  String get ketayap => _t('Ketayap', 'Ketayap');
  String get tepungPelita => _t('Tepung pelita', 'Tepung pelita');
  String get carbonatedDrinks => _t('Carbonated drinks', 'Minuman Berkarbonat');
  String get energyIsotonicDrinks =>
      _t('Energy/Isotonic drinks', 'Minuman Bertenaga/Isotonik');
  String get fruitJuiceSugar =>
      _t('Fruit juice (with sugar)', 'Jus Buah (dengan gula)');
  String get condensedMilk => _t('Condensed milk', 'Susu Pekat Manis');
  String get sugar => _t('Sugar', 'Gula');
  String get honey => _t('Honey', 'Madu');
  String get fruitsJam => _t('Fruits jam', 'Jem Buah-Buahan');
  String get kaya => _t('Kaya', 'Kaya');
  String get chocolateSpread => _t('Chocolate spread', 'Sapuan Coklat');
  String get iceCream => _t('Ice-cream', 'Aiskrim');
  String get chocolateBar => _t('Chocolate bar', 'Bar Coklat');
  String get sweets => _t('Sweets', 'Gula-gula');
  String get tehSusu => _t('Teh susu', 'Teh susu');
  String get threeInOneDrinks => _t('3 in 1 drinks', 'Minuman 3 Dalam 1');
  String get maltedMilkDrink =>
      _t('Malted milk drink', 'Minuman Susu Bermalta');
  String get kuihAngKool => _t('Kuih ang-kool', 'Kuih ang-kool');
  String get putuPiring => _t('Putu piring', 'Putu piring');
  String get putuMayam => _t('Putu mayam', 'Putu mayam');
  String get kuihKoci => _t('Kuih koci', 'Kuih koci');
  String get sekaya => _t('Sekaya', 'Sekaya');
  String get nagasari => _t('Nagasari', 'Nagasari');
  String get buburKacang => _t(
      'Bubur kacang hijau/durian/jagung/kacang merah/pulut hitam',
      'Bubur kacang hijau/durian/jagung/kacang merah/pulut hitam');
  String get pengatPisang =>
      _t('Pengat pisang/keledek', 'Pengat pisang/keledek');
  String get agarAgar => _t('Puding/agar-agar', 'Puding/agar-agar');
  String get aisKacang => _t('Ais kacang', 'Ais kacang');
  String get laddoo => _t('Laddoo', 'Laddoo');
  String get cendol => _t('Cendol', 'Cendol');
  String get kuihLapis => _t('kuih lapis', 'Kuih lapis');
  String get sweetPotatoSoup => _t('Sweet potato soup', 'Sup ubi keledek');
  String get pulutInti => _t('Pulut inti', 'Pulut inti');
  String get chocolateCheeseCake =>
      _t('Chocolate/cheese/butter/sponge cake', 'Kek coklat/keju/mentega/span');
  String get doughnutDonut => _t('Doughnut/Donut', 'Donat');
  String get kopiSusu => _t('Kopi susu', 'Kopi susu');
  String get cocoaDrinks => _t('Cocoa drinks', 'Minuman berkoko');
  String get kopiO => _t("Kopi 'O'", "Kopi 'O'");
  String get tehO => _t("Teh 'O'", "Teh 'O'");

  // Serving Size Guide Descriptions - Fried Foods
  String get serving1Piece =>
      _t('1 serving = 1 piece', '1 hidangan = 1 keping');
  String get servingOneThirdPiece =>
      _t('1 serving = 1/3 piece', '1 hidangan = 1/3 keping');
  String get serving2Pieces =>
      _t('1 serving = 2 pieces', '1 hidangan = 2 keping');
  String get serving3Pieces =>
      _t('1 serving = 3 pieces', '1 hidangan = 3 keping');
  String get serving6Pieces =>
      _t('1 serving = 6 pieces', '1 hidangan = 6 keping');
  String get serving1Plate =>
      _t('1 serving = 1 plate', '1 hidangan = 1 pinggan');
  String get serving1SmallPlate =>
      _t('1 serving = 1 small plate', '1 hidangan = 1 pinggan kecil');
  String get servingHalfCup =>
      _t('1 serving = 1/2 cup', '1 hidangan = 1/2 cawan');

  // Serving Size Guide Descriptions - Desserts
  String get serving3SmallPieces =>
      _t('1 serving = 3 small pieces', '1 hidangan = 3 biji kecil');
  String get servingHalfGlass =>
      _t('1 serving = 1/2 glass', '1 hidangan = 1/2 gelas');
  String get serving1Glass => _t('1 serving = 1 glass', '1 hidangan = 1 gelas');
  String get serving3TbspFlat =>
      _t('1 serving = 3 tablespoon (flat)', '1 hidangan = 3 sudu besar (rata)');
  String get serving1TbspHeap => _t(
      '1 serving = 1 tablespoon (heap)', '1 hidangan = 1 sudu besar (penuh)');
  String get serving2Tbsp =>
      _t('1 serving = 2 tablespoon', '1 hidangan = 2 sudu besar');
  String get serving1MediumBar =>
      _t('1 serving = 1 medium bar', '1 hidangan = 1 bar sederhana');
  String get serving1Cup =>
      _t('1 serving = 1 cup (130g)', '1 hidangan = 1 cawan (130g)');
  String get serving1Sachet =>
      _t('1 serving = 1 sachet', '1 hidangan = 1 paket');
  String get serving2TbspFlat =>
      _t('1 serving = 2 tablespoon (flat)', '1 hidangan = 2 sudu besar (rata)');
  String get serving1SmallBowl =>
      _t('1 serving = 1 small bowl', '1 hidangan = 1 mangkuk kecil');
  String get servingHalfSmallBowl =>
      _t('1 serving = 1/2 small bowl', '1 hidangan = 1/2 mangkuk kecil');
  String get servingHalfPiece =>
      _t('1 serving = 1/2 piece', '1 hidangan = 1/2 keping');
  String get serving5Squares =>
      _t('1 serving = 5 squares', '1 hidangan = 5 petak');
  String get serving3PiecesStick =>
      _t('1 serving = 3 pieces (1 stick)', '1 hidangan = 3 biji (1 lidi)');
  String get serving1RegularSlice =>
      _t('1 serving = 1 regular slice', '1 hidangan = 1 keping biasa');

  // Serving Size Guide Descriptions - Flavonoid Fruits
  String get servingHalfWhole =>
      _t('1 serving = 1/2 whole', '1 hidangan = 1/2 biji');
  String get serving2Whole => _t('1 serving = 2 whole', '1 hidangan = 2 biji');
  String get serving1Whole => _t('1 serving = 1 whole', '1 hidangan = 1 biji');
  String get serving1CuppedHand =>
      _t('1 serving = 1 cupped hand (100g)', '1 hidangan = 1 genggam (100g)');
  String get serving8Piece =>
      _t('1 serving = 8 piece', '1 hidangan = 8 keping');
  String get serving3Slice => _t('1 serving = 3 slice', '1 hidangan = 3 hiris');
  String get serving3SmallPiece =>
      _t('1 serving = 3 small piece', '1 hidangan = 3 keping kecil');
  String get serving4SmallPieces =>
      _t('1 serving = 4 small pieces', '1 hidangan = 4 biji kecil');

  // Serving Size Guide Descriptions - Deep Sea Fish
  String get serving1Slice => _t('1 serving = 1 slice', '1 hidangan = 1 hiris');

  // Serving Size Guide Descriptions - Legumes & Soy
  String get servingHalfCupCuppedHand => _t(
      '1 serving = 1/2 cup @ 1 cupped hand',
      '1 hidangan = 1/2 cawan @ 1 genggam');
  String get serving10pcOr2DessertSpoon => _t(
      '1 serving = @10 pieces / 2 dessert spoons',
      '1 hidangan = @10 biji / 2 sudu pencuci mulut');
  String get serving1PieceNut =>
      _t('1 serving = 1 piece', '1 hidangan = 1 biji');
  String get serving2DessertSpoons15g => _t(
      '1 serving = 2 dessert spoons (15g)',
      '1 hidangan = 2 sudu pencuci mulut (15g)');
  String get serving1CupCooked =>
      _t('1 serving = 1 cup (cooked)', '1 hidangan = 1 cawan (dimasak)');
  String get serving1HalfCupCooked =>
      _t('1 serving = 1 ½ cup (cooked)', '1 hidangan = 1 ½ cawan (dimasak)');
  String get serving2Piece =>
      _t('1 serving = 2 piece', '1 hidangan = 2 keping');
  String get serving1HalfPiece =>
      _t('1 serving = 1 ½ piece', '1 hidangan = 1 ½ keping');
  String get serving1Box => _t('1 serving = 1 box', '1 hidangan = 1 kotak');

  // Serving Size Guide Descriptions - Red Meat
  String get serving2KepingMatchbox => _t(
      '1 serving = 2 keping (saiz kotak mancis)',
      '1 hidangan = 2 keping (saiz kotak mancis)');

  // Serving Size Guide Descriptions - Poultry
  String get serving1Keping =>
      _t('1 serving = 1 keping', '1 hidangan = 1 keping');

  // Serving Size Guide Descriptions - Butter & Margarine
  String get serving1TeaspoonFlat =>
      _t('1 serving = 1 teaspoon (flat)', '1 hidangan = 1 sudu teh (rata)');

  String _t(String en, String ms) => Language.code == 'ms' ? ms : en;
}
