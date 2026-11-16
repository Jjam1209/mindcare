import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/landing_page.dart';
import 'pages/prediction_page.dart';
import 'pages/demographic_page.dart';
import 'pages/lifestyle_page.dart';
import 'pages/history_page.dart';
import 'pages/antropometri_page.dart';
import 'pages/test_navi_page.dart';
import 'pages/adl_test_page.dart';
import 'pages/language_page.dart';
import 'pages/terms_page.dart';
import 'pages/splash_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'utils/l10n.dart';
import 'pages/gds_test_page.dart';
import 'pages/iadl_test_page.dart';
import 'pages/home_menu_page.dart';
import 'pages/mymind_test_page.dart';
import 'pages/home_page.dart';
import 'pages/profile_page.dart';
import 'pages/history_test_page.dart';
import 'pages/activity_lifestyle_questionnaire_page.dart';
import 'pages/physical_activity_questionnaire_page.dart';
import 'pages/intro_page.dart';
import 'pages/recommendation_page.dart';
import 'pages/eat_more_page.dart';
import 'pages/eat_less_page.dart';
import 'pages/recipe_page.dart';
import 'pages/menuplan_page.dart';
import 'pages/garden_page.dart';
import 'pages/guidance_page.dart';
import 'pages/track_page.dart';
import 'pages/progress_page.dart';
import 'pages/goal_setting_page.dart';
import 'pages/food_examples_page.dart';
import 'pages/goal_recipes_page.dart';
import 'pages/recipe_detail_page.dart';
import 'pages/saved_recipes_page.dart';
import 'pages/shopping_list_page.dart';
import 'pages/meal_reminder_page.dart';
import 'pages/weekly_menu_page.dart';
import 'pages/food_pages/whole_grains_page.dart';
import 'pages/food_pages/green_leafy_vegetables_page.dart';
import 'pages/food_pages/other_vegetables_page.dart';
import 'pages/food_pages/flavonoid_fruits_page.dart';
import 'pages/food_pages/deep_sea_fish_page.dart';
import 'pages/food_pages/legumes_soy_page.dart';
import 'pages/food_pages/poultry_page.dart';
import 'pages/food_pages/desserts_page.dart';
import 'pages/food_pages/butter_margarine_page.dart';
import 'pages/food_pages/red_meat_page.dart';
import 'pages/food_pages/fried_foods_page.dart';
import 'services/mymindd_notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('⚠️ Firebase initialization failed: $e');
    print('⚠️ App will continue with local database only');
    print('⚠️ Make sure you have configured Firebase (see FIREBASE_SETUP.md)');
  }

  await MyMinddNotificationService.prepare();

  // Initialize database factory for desktop platforms
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String code = prefs.getString('app_language') ?? 'en';
    setState(() {
      _locale = Locale(code);
      Language.code = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MCI App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3085B0))
            .copyWith(secondary: const Color(0xFF3AA48F)),
        useMaterial3: true,
        textTheme: ThemeData.light().textTheme.copyWith(
              headlineMedium: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w700, height: 1.25),
              titleLarge: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w600, height: 1.3),
              titleMedium: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w600, height: 1.3),
              bodyLarge: const TextStyle(fontSize: 18, height: 1.5),
              bodyMedium: const TextStyle(fontSize: 18, height: 1.45),
              labelLarge:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
        inputDecorationTheme: const InputDecorationTheme(
          contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          labelStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      locale: _locale,
      initialRoute: SplashPage.routeName,
      routes: {
        SplashPage.routeName: (_) => const SplashPage(),
        TermsPage.routeName: (_) => const TermsPage(),
        LanguagePage.routeName: (_) => const LanguagePage(),
        LandingPage.routeName: (_) => const LandingPage(),
        HomeMenuPage.routeName: (_) => const HomeMenuPage(),
        MyMindTestPage.routeName: (_) => const MyMindTestPage(),
        PredictionPage.routeName: (_) => const PredictionPage(),
        DemographicPage.routeName: (_) => const DemographicPage(),
        LifestylePage.routeName: (_) => const LifestylePage(),
        HistoryPage.routeName: (_) => const HistoryPage(),
        AntropometriPage.routeName: (_) => const AntropometriPage(),
        TestNaviPage.routeName: (_) => const TestNaviPage(),
        AdlTestPage.routeName: (_) => const AdlTestPage(),
        GdsTestPage.routeName: (_) => const GdsTestPage(),
        IadlTestPage.routeName: (_) => const IadlTestPage(),
        HomePage.routeName: (_) => const HomePage(),
        GuidancePage.routeName: (_) => const GuidancePage(),
        TrackPage.routeName: (_) => const TrackPage(),
        ProgressPage.routeName: (_) => const ProgressPage(),
        ProfilePage.routeName: (_) => const ProfilePage(),
        HistoryTestPage.routeName: (_) => const HistoryTestPage(),
        WholeGrainsPage.routeName: (_) => const WholeGrainsPage(),
        GreenLeafyVegetablesPage.routeName: (_) =>
            const GreenLeafyVegetablesPage(),
        OtherVegetablesPage.routeName: (_) => const OtherVegetablesPage(),
        FlavonoidFruitsPage.routeName: (_) => const FlavonoidFruitsPage(),
        DeepSeaFishPage.routeName: (_) => const DeepSeaFishPage(),
        LegumesSoyPage.routeName: (_) => const LegumesSoyPage(),
        PoultryPage.routeName: (_) => const PoultryPage(),
        DessertsPage.routeName: (_) => const DessertsPage(),
        ButterMargarinePage.routeName: (_) => const ButterMargarinePage(),
        RedMeatPage.routeName: (_) => const RedMeatPage(),
        FriedFoodsPage.routeName: (_) => const FriedFoodsPage(),
        LifestyleActivityQuestionnairePage.routeName: (_) =>
            const LifestyleActivityQuestionnairePage(),
        PhysicalActivityQuestionnairePage.routeName: (_) =>
            const PhysicalActivityQuestionnairePage(),
        IntroPage.routeName: (_) => const IntroPage(),
        RecommendationPage.routeName: (_) => const RecommendationPage(),
        EatMorePage.routeName: (_) => const EatMorePage(),
        EatLessPage.routeName: (_) => const EatLessPage(),
        RecipePage.routeName: (_) => const RecipePage(),
        MenuPlanPage.routeName: (_) => const MenuPlanPage(),
        GardenPage.routeName: (_) => const GardenPage(),
        GoalSettingPage.routeName: (_) => const GoalSettingPage(),
        FoodExamplesPage.routeName: (_) => const FoodExamplesPage(),
        GoalRecipesPage.routeName: (_) => const GoalRecipesPage(),
        RecipeDetailPage.routeName: (_) => const RecipeDetailPage(),
        SavedRecipesPage.routeName: (_) => const SavedRecipesPage(),
        ShoppingListPage.routeName: (_) => const ShoppingListPage(),
        MealReminderPage.routeName: (_) => const MealReminderPage(),
        WeeklyMenuPage.routeName: (_) => const WeeklyMenuPage(),
      },
    );
  }
}
