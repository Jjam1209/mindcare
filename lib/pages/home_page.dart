import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_page.dart';
import 'home_menu_page.dart';
import 'history_test_page.dart';
import '../services/mymindd_notification_service.dart';
import '../services/mymindd_plan_store.dart';
import '../services/mymindd_reward_service.dart';
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';
import 'demographic_page.dart';
import 'lifestyle_page.dart';
import 'history_page.dart';
import 'antropometri_page.dart';
import 'test_navi_page.dart';
import 'mymind_test_page.dart';
import 'prediction_page.dart';
import 'landing_page.dart';
import 'coin_shop_page.dart';
import 'food_examples_page.dart';
import 'goal_recipes_page.dart';
import 'goal_setting_page.dart';
import 'track_page.dart';
import '../data/mymindd_example_photos.dart';
import '../data/mymindd_food_groups.dart';
import '../data/mymindd_recipe_photos.dart';
import '../data/mymindd_sheet_recipe_text.dart';
import '../data/mymindd_sheet_recipes.dart';
import '../widgets/food_group_icon.dart';
import 'recipe_detail_page.dart';
import 'saved_recipes_page.dart';
import '../widgets/goal_ui.dart';
import '../widgets/mymindd_plant_card.dart';
import '../widgets/main_bottom_nav.dart';

class HomePage extends StatefulWidget {
  static const String routeName = '/home';

  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController _revealController;
  bool _showConfetti = false;
  bool _confettiShown = false;
  bool _canPredict = false; // Track if user can predict based on database

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    // Check if user has completed assessments, redirect if not
    _checkAssessmentCompletion();

    // Trigger celebration if all sections are done
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await MyMinddNotificationService.sync();
      if (!mounted) return;
      _maybeNudge();
      final bool allDone = _computeNextStep().isAllDone;
      if (allDone && !_confettiShown) {
        setState(() {
          _showConfetti = true;
          _confettiShown = true;
        });
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (!mounted) return;
          setState(() => _showConfetti = false);
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when returning to this page
    _checkAssessmentCompletion();
  }

  Future<void> _maybeNudge() async {
    if (!mounted || ProgressState.icNumber == null) return;
    final prefs = await SharedPreferences.getInstance();
    final ic = ProgressState.icNumber ?? 'device';
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final seenKey = 'mymindd_nudge_$ic';
    if (prefs.getString(seenKey) == stamp) return;
    final tracked = prefs.getString('mymindd_track_${ic}_$stamp') != null;
    final reminder = await MyMinddPlanStore.loadReminder();
    final due = reminder != null && reminder.isDue(now);
    if (!mounted) return;
    if (tracked && !due) {
      await prefs.setString(seenKey, stamp);
      return;
    }
    await prefs.setString(seenKey, stamp);
    if (!mounted) return;
    final lines = <String>[
      if (!tracked) 'You have not tracked your food today.',
      if (due) reminder.sentence,
    ];
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Reminder',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          content: Text(
            lines.join('\n\n'),
            style: const TextStyle(fontSize: 18, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'OK',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  // Check if assessments are completed, redirect to assessment menu if not
  Future<void> _checkAssessmentCompletion() async {
    if (ProgressState.icNumber == null) {
      // No IC number, redirect to landing
      if (mounted) {
        Navigator.pushReplacementNamed(context, LandingPage.routeName);
      }
      return;
    }

    try {
      final db = await AppDatabase.open();
      final hasCompleted =
          await db.hasCompletedAllAssessments(ProgressState.icNumber!);

      // Update canPredict state
      if (mounted) {
        setState(() {
          _canPredict = hasCompleted;
        });
      }

      if (!hasCompleted && mounted) {
        // Assessments not complete - redirect to assessment menu
        Navigator.pushReplacementNamed(context, HomeMenuPage.routeName);
      }
    } catch (e) {
      print('Error checking assessment completion: $e');
      // On error, redirect to assessment menu to be safe
      if (mounted) {
        Navigator.pushReplacementNamed(context, HomeMenuPage.routeName);
      }
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: Colors.transparent,
      drawer: Drawer(
        backgroundColor: const Color(0xFFF7FBFD),
        surfaceTintColor: Colors.transparent,
        child: _HomeDrawer(
          onLanguageChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/picture/home_wp.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: Colors.white.withValues(alpha: 0.42),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _HomeTopBar(
                    onMenu: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.0,
                            end: 0.3,
                            child: _WelcomeHeader(),
                          ),
                          const SizedBox(height: 16),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.12,
                            end: 0.4,
                            child: _IslandTabPanel(
                              canPredict: _canPredict,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.16,
                            end: 0.45,
                            child: const _TodayCard(),
                          ),
                          const SizedBox(height: 16),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.2,
                            end: 0.5,
                            child: const MyMinddPlantCard(),
                          ),
                          const SizedBox(height: 24),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.25,
                            end: 0.55,
                            child: _MotivationalQuotesSection(),
                          ),
                          const SizedBox(height: 20),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.3,
                            end: 0.6,
                            child: _RecentTestsSection(),
                          ),
                          const SizedBox(height: 20),
                          _StaggeredReveal(
                            controller: _revealController,
                            start: 0.5,
                            end: 0.9,
                            child: const _GoalHomeSection(),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                  const MainBottomNav(currentIndex: 0),
                ],
              ),
            ),
            if (_showConfetti) const _ConfettiBurst(),
          ],
        ),
      ),
      ),
    );
  }

  _NextStep _computeNextStep() {
    if (!ProgressState.demographicDone) {
      return const _NextStep(
          label: 'Maklumat Diri',
          routeName: DemographicPage.routeName,
          isAllDone: false);
    }
    if (!ProgressState.lifestyleDone) {
      return const _NextStep(
          label: 'Gaya Hidup',
          routeName: LifestylePage.routeName,
          isAllDone: false);
    }
    if (!ProgressState.historyDone) {
      return const _NextStep(
          label: 'Sejarah Kesihatan',
          routeName: HistoryPage.routeName,
          isAllDone: false);
    }
    if (!ProgressState.antropometriDone) {
      return const _NextStep(
          label: 'Pengukuran Asas',
          routeName: AntropometriPage.routeName,
          isAllDone: false);
    }
    if (!ProgressState.testsDone) {
      return const _NextStep(
          label: 'Ujian Psikososial & Kefungsian',
          routeName: TestNaviPage.routeName,
          isAllDone: false);
    }
    if (!ProgressState.myMindDietDone) {
      return const _NextStep(
          label: 'Ujian MYMIND Diet',
          routeName: MyMindTestPage.routeName,
          isAllDone: false);
    }
    return const _NextStep(label: 'All Done', routeName: null, isAllDone: true);
  }
}

class _NextStep {
  final String label;
  final String? routeName;
  final bool isAllDone;
  const _NextStep(
      {required this.label, required this.routeName, required this.isAllDone});
}

Future<bool> _confirmOpenTests(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          L10n.of().t('Take the tests?', 'Ambil ujian?'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        content: Text(
          L10n.of().t(
            'A new test can change the result already saved. Continue only if you mean to take the test.',
            'Ujian baru boleh mengubah keputusan yang sudah disimpan. Teruskan hanya jika anda mahu mengambil ujian.',
          ),
          style: const TextStyle(fontSize: 18, height: 1.4, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              L10n.of().cancel,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3085B0),
              minimumSize: const Size(128, 52),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            child: Text(L10n.of().t('Continue', 'Teruskan')),
          ),
        ],
      );
    },
  );
  return yes == true;
}

class _HomeDrawer extends StatelessWidget {
  final VoidCallback onLanguageChanged;

  const _HomeDrawer({required this.onLanguageChanged});

  static const _ink = Color(0xFF1A3A4A);
  static const _brand = Color(0xFF3085B0);
  static const _accent = Color(0xFF3AA48F);

  void _open(BuildContext context, String route) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushNamed(route);
  }

  Future<void> _switchLanguage(BuildContext context) async {
    final newCode = Language.code == 'en' ? 'ms' : 'en';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', newCode);
    Language.code = newCode;
    if (!context.mounted) return;
    Navigator.pop(context);
    onLanguageChanged();
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    navigator.pop();
    final confirm = await showDialog<bool>(
      context: navigator.context,
      builder: (context) => AlertDialog(
        title: Text(
          L10n.of().logout,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        content: Text(
          L10n.of().logoutConfirm,
          style: const TextStyle(fontSize: 18, height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              L10n.of().cancel,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              minimumSize: const Size(120, 52),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: Text(L10n.of().logout),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ProgressState.forgetSignedIn();
    ProgressState.demographicDone = false;
    ProgressState.lifestyleDone = false;
    ProgressState.historyDone = false;
    ProgressState.antropometriDone = false;
    ProgressState.myMindDietDone = false;
    TestState.adlScore = null;
    TestState.gdsScore = null;
    TestState.iadlScore = null;
    CollectedData.reset();
    navigator.pushNamedAndRemoveUntil(
      LandingPage.routeName,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    return SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_brand, _accent],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      'assets/picture/mind.jpg',
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const SizedBox(
                          width: 72,
                          height: 72,
                          child: Icon(
                            Icons.favorite_rounded,
                            color: _brand,
                            size: 36,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MINDCARE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Cognitive AI Risk Evaluation',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              children: [
                _DrawerRow(
                  icon: Icons.home_rounded,
                  label: L10n.of().home,
                  selected: true,
                  onTap: () => Navigator.pop(context),
                ),
                _DrawerRow(
                  icon: Icons.person_rounded,
                  label: L10n.of().profile,
                  onTap: () => _open(context, ProfilePage.routeName),
                ),
                _DrawerRow(
                  icon: Icons.psychology_rounded,
                  label: L10n.of().tests,
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    final yes = await _confirmOpenTests(context);
                    if (!yes) return;
                    navigator.pop();
                    navigator.pushNamed(HomeMenuPage.routeName);
                  },
                ),
                _DrawerRow(
                  icon: Icons.history_rounded,
                  label: L10n.of().history,
                  onTap: () => _open(context, HistoryTestPage.routeName),
                ),
                const SizedBox(height: 6),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () => _switchLanguage(context),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 76),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFD7E8F0)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F3F8),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.language_rounded,
                              color: _brand,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  L10n.of().language,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: _ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  malay ? L10n.of().malay : L10n.of().english,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: _accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            malay ? 'Tukar' : 'Change',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _brand,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFC62828),
                  side: const BorderSide(color: Color(0xFFC62828), width: 2),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded, size: 26),
                label: Text(L10n.of().logout),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const _DrawerRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? const Color(0xFFE7F4F1) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? const Color(0xFF3AA48F)
                    : const Color(0xFFD7E8F0),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3F8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: const Color(0xFF3085B0), size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A3A4A),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF3085B0),
                  size: 30,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeTopBar extends StatefulWidget {
  final VoidCallback onMenu;

  const _HomeTopBar({required this.onMenu});

  @override
  State<_HomeTopBar> createState() => _HomeTopBarState();
}

class _HomeTopBarState extends State<_HomeTopBar> {
  int? _coins;

  @override
  void initState() {
    super.initState();
    MyMinddPlantSignals.tick.addListener(_load);
  }

  @override
  void dispose() {
    MyMinddPlantSignals.tick.removeListener(_load);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) _load();
  }

  Future<void> _load() async {
    final rewards = await MyMinddRewards.load();
    if (!mounted || rewards.balance == _coins) return;
    setState(() => _coins = rewards.balance);
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          _circleButton(
            icon: Icons.menu_rounded,
            tooltip: malay ? 'Menu' : 'Menu',
            onPressed: widget.onMenu,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
          Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFE0A100),
                    size: 28,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _coins == null ? '–' : '$_coins',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: GoalUi.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _circleButton(
            icon: Icons.storefront_rounded,
            tooltip: malay ? 'Kedai' : 'Shop',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CoinShopPage(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          _circleButton(
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFFE2556A),
            tooltip: malay ? 'Resepi disimpan' : 'Saved recipes',
            onPressed: () {
              Navigator.pushNamed(context, SavedRecipesPage.routeName);
            },
          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    Color iconColor = GoalUi.ink,
  }) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black26,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: iconColor, size: 26),
        style: IconButton.styleFrom(
          minimumSize: const Size(52, 52),
          padding: const EdgeInsets.all(12),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2B7EAB), Color(0xFF3AA48F)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3085B0).withValues(alpha: 0.32),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            const Positioned(
              right: -28,
              top: -36,
              child: _WelcomeOrb(size: 140, alpha: 0.16),
            ),
            const Positioned(
              left: -20,
              bottom: -46,
              child: _WelcomeOrb(size: 110, alpha: 0.12),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'assets/picture/mind.jpg',
                            width: 84,
                            height: 84,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const SizedBox(
                                width: 84,
                                height: 84,
                                child: Icon(
                                  Icons.favorite_rounded,
                                  color: Color(0xFF3085B0),
                                  size: 42,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              L10n.of().t('Hello', 'Helo'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              L10n.of().welcomeToMindcareShort,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      L10n.of().completeYourAssessment,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeOrb extends StatelessWidget {
  final double size;
  final double alpha;

  const _WelcomeOrb({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

// (Removed) _AssessmentProgressCard – tips are now based on prediction factors

// (Removed) _ProgressChip – no longer needed without progress card

class _RecentTestsSection extends StatefulWidget {
  @override
  State<_RecentTestsSection> createState() => _RecentTestsSectionState();
}

class _RecentTestsSectionState extends State<_RecentTestsSection>
    with WidgetsBindingObserver {
  List<_TestItem> _completedTests = [];
  bool _loading = true;
  String _currentLanguage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentLanguage = Language.code;
    _loadRecentTests();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild when language changes (name getter will return new translation)
    if (_currentLanguage != Language.code) {
      _currentLanguage = Language.code;
      setState(() {}); // Trigger rebuild to update translated names
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reload when app comes back to foreground
      _loadRecentTests();
    }
  }

  Future<void> _loadRecentTests() async {
    if (ProgressState.icNumber == null) {
      setState(() {
        _completedTests = [];
        _loading = false;
      });
      return;
    }

    try {
      final db = await AppDatabase.open();
      final ic = ProgressState.icNumber!;
      final assessments = await db.listAssessments(ic);

      final List<_TestItem> completedTests = [];
      final Map<String, AssessmentWithBreakdown> latestAssessments = {};

      // Deduplicate: Keep only the latest assessment of each kind
      for (final assessmentWithBreakdown in assessments) {
        final assessment = assessmentWithBreakdown.assessment;
        final kind = assessment.kind;

        if (!latestAssessments.containsKey(kind) ||
            assessment.createdAt
                .isAfter(latestAssessments[kind]!.assessment.createdAt)) {
          latestAssessments[kind] = assessmentWithBreakdown;
        }
      }

      // Load assessments from database (only latest of each kind)
      for (final assessmentWithBreakdown in latestAssessments.values) {
        final assessment = assessmentWithBreakdown.assessment;
        final kind = assessment.kind;
        final score = assessment.score;
        final maxScore = assessment.maxScore;
        final date = assessment.createdAt;

        IconData icon;
        Color color;

        switch (kind) {
          case 'GDS':
            icon = Icons.psychology;
            color = Colors.green;
            break;
          case 'IADL':
            icon = Icons.handyman;
            color = Colors.blue;
            break;
          case 'ADL':
            icon = Icons.accessibility_new;
            color = Colors.orange;
            break;
          case 'MYMINDD':
            icon = Icons.restaurant;
            color = Colors.purple;
            break;
          default:
            continue; // Skip unknown assessment types
        }

        // Force IADL maxScore to 16.0 for display
        final displayMaxScore = (kind == 'IADL') ? 16.0 : maxScore;

        completedTests.add(_TestItem(
          kind: kind,
          score: score,
          maxScore: displayMaxScore,
          date: date,
          icon: icon,
          color: color,
        ));
      }

      // Sort by date (most recent first)
      completedTests.sort((a, b) => b.date.compareTo(a.date));

      if (mounted) {
        setState(() {
          _completedTests = completedTests;
          _loading = false;
        });
      }
    } catch (e) {
      print('Error loading recent tests: $e');
      if (mounted) {
        setState(() {
          _completedTests = [];
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.history,
                  color: Colors.purple.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  L10n.of().recentTests,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A3A4A),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, HistoryTestPage.routeName);
                },
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(L10n.of().viewAll),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF3085B0),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (_completedTests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 64,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      L10n.of().noTestsCompletedYet,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      L10n.of().completeAssessmentsToSeeHere,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._completedTests.map((test) => _TestCard(test: test)),
        ],
      ),
    );
  }
}

class _TestItem {
  final String kind; // Store kind instead of translated name
  final double score;
  final double maxScore;
  final DateTime date;
  final IconData icon;
  final Color color;

  _TestItem({
    required this.kind,
    required this.score,
    required this.maxScore,
    required this.date,
    required this.icon,
    required this.color,
  });

  // Get translated name based on current language
  String get name {
    switch (kind) {
      case 'GDS':
        return L10n.of().gdsTest;
      case 'IADL':
        return L10n.of().iadlTest;
      case 'ADL':
        return L10n.of().adlTest;
      case 'MYMINDD':
        return L10n.of().myMinddDiet;
      default:
        return kind;
    }
  }
}

class _TestCard extends StatelessWidget {
  final _TestItem test;

  const _TestCard({required this.test});

  @override
  Widget build(BuildContext context) {
    final double percentage = (test.score / test.maxScore) * 100;
    // Always show actual score value without rounding
    final String formattedScore =
        '${test.score.toStringAsFixed(1)}/${test.maxScore.toStringAsFixed(1)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: test.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: test.color.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: test.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              test.icon,
              color: test.color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A3A4A),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      formattedScore,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: test.color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 6,
                          backgroundColor: test.color.withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(test.color),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.check_circle,
            color: test.color,
            size: 24,
          ),
        ],
      ),
    );
  }
}

/// Home hub sections: Quick Actions, Prediction, and Wellness (all on Home).
class _IslandTabPanel extends StatelessWidget {
  final bool canPredict;

  const _IslandTabPanel({
    required this.canPredict,
  });

  static const Color _brand = Color(0xFF3085B0);

  @override
  Widget build(BuildContext context) {
    return _buildHome(context);
  }

  Widget _buildHome(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          L10n.of().quickActions,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF14384F),
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.35,
          children: [
            _QuickActionCard(
              icon: Icons.psychology_rounded,
              label: L10n.of().startTests,
              color: const Color(0xFF3085B0),
              onTap: () async {
                final yes = await _confirmOpenTests(context);
                if (!yes || !context.mounted) return;
                Navigator.pushNamed(context, HomeMenuPage.routeName);
              },
            ),
            _QuickActionCard(
              icon: Icons.flag_rounded,
              label: L10n.of().t('Smart Goal', 'Matlamat SMART'),
              color: const Color(0xFF3AA48F),
              onTap: () {
                Navigator.pushReplacementNamed(
                  context,
                  GoalSettingPage.routeName,
                );
              },
            ),
            _QuickActionCard(
              icon: Icons.analytics_outlined,
              label: canPredict
                  ? L10n.of().viewPrediction
                  : L10n.of().prediction,
              color: canPredict
                  ? const Color(0xFF2E7D4F)
                  : const Color(0xFF8AA0AB),
              onTap: canPredict
                  ? () {
                      Navigator.pushNamed(context, PredictionPage.routeName);
                    }
                  : null,
            ),
            _QuickActionCard(
              icon: Icons.fact_check_outlined,
              label: L10n.of().history,
              color: _brand,
              onTap: () {
                Navigator.pushNamed(context, HistoryTestPage.routeName);
              },
            ),
          ],
        ),
      ],
    );
  }
}


class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: enabled
                  ? color.withValues(alpha: 0.35)
                  : const Color(0xFFE4EEF3),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF14384F).withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: enabled ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: enabled ? const Color(0xFF14384F) : color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _RemindersSection extends StatefulWidget {
  final String? icNumber;

  const _RemindersSection({required this.icNumber});

  @override
  State<_RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<_RemindersSection> {
  List<_ReminderItem> _reminders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    if (widget.icNumber == null) {
      setState(() {
        _reminders = [];
        _loading = false;
      });
      return;
    }

    try {
      final db = await AppDatabase.open();
      final ic = widget.icNumber!;

      final demographic = await db.getDemographicData(ic);
      final lifestyle = await db.getLifestyleData(ic);
      final history = await db.getHistoryData(ic);
      final antropometri = await db.getAntropometriData(ic);
      final assessments = await db.listAssessments(ic);
      final hasCompletedAll = await db.hasCompletedAllAssessments(ic);

      final reminders = <_ReminderItem>[];

      // Check for incomplete assessments based on database
      if (demographic == null) {
        reminders.add(_ReminderItem(
          icon: Icons.person,
          title: 'Complete Demographic Information',
          description: 'Fill in your personal details to continue',
          color: Colors.blue,
          priority: 'high',
        ));
      }

      if (lifestyle == null) {
        reminders.add(_ReminderItem(
          icon: Icons.fitness_center,
          title: 'Complete Lifestyle Information',
          description: 'Share your daily habits and activities',
          color: Colors.orange,
          priority: 'high',
        ));
      }

      if (history == null) {
        reminders.add(_ReminderItem(
          icon: Icons.medical_services,
          title: 'Complete Health History',
          description: 'Record your medical conditions',
          color: Colors.red,
          priority: 'high',
        ));
      }

      if (antropometri == null) {
        reminders.add(_ReminderItem(
          icon: Icons.monitor_weight,
          title: 'Complete Physical Measurements',
          description: 'Record your height, weight, and BMI',
          color: Colors.purple,
          priority: 'high',
        ));
      }

      // Check test completion
      final testKinds = assessments.map((a) => a.assessment.kind).toSet();
      if (!testKinds.contains('GDS') ||
          !testKinds.contains('IADL') ||
          !testKinds.contains('ADL')) {
        reminders.add(_ReminderItem(
          icon: Icons.psychology,
          title: 'Complete Cognitive Tests',
          description: 'GDS, IADL, and ADL tests are pending',
          color: Colors.purple,
          priority: 'high',
        ));
      }

      if (!testKinds.contains('MYMINDD')) {
        reminders.add(_ReminderItem(
          icon: Icons.restaurant,
          title: 'Complete MY-MINDD Diet Assessment',
          description: 'Track your dietary habits for better health insights',
          color: Colors.green,
          priority: 'medium',
        ));
      }

      // If all assessments are complete, show maintenance reminders
      if (hasCompletedAll) {
        // Check last assessment date
        if (assessments.isNotEmpty) {
          final lastAssessment = assessments
              .map((a) => a.assessment.createdAt)
              .reduce((a, b) => a.isAfter(b) ? a : b);
          final monthsSince =
              DateTime.now().difference(lastAssessment).inDays ~/ 30;

          if (monthsSince >= 3) {
            reminders.add(_ReminderItem(
              icon: Icons.update,
              title: 'Update Your Assessment',
              description:
                  'It\'s been $monthsSince months since your last assessment. Consider updating your information.',
              color: Colors.teal,
              priority: 'medium',
            ));
          }
        }

        reminders.add(_ReminderItem(
          icon: Icons.local_hospital,
          title: 'Schedule Health Check-up',
          description: 'Regular check-ups help monitor your health status',
          color: Colors.red,
          priority: 'medium',
        ));
      }

      setState(() {
        _reminders = reminders;
        _loading = false;
      });
    } catch (e) {
      print('Error loading reminders: $e');
      setState(() {
        _reminders = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox.shrink();
    }

    final reminders = _reminders;

    if (reminders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notifications_active,
                  color: Colors.orange.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Reminders & Notifications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...reminders.map((reminder) => _ReminderCard(reminder: reminder)),
        ],
      ),
    );
  }
}

class _ReminderItem {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final String priority; // 'high', 'medium', 'low'

  _ReminderItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.priority,
  });
}

class _ReminderCard extends StatelessWidget {
  final _ReminderItem reminder;

  const _ReminderCard({required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: reminder.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: reminder.color.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: reminder.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(reminder.icon, color: reminder.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reminder.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: reminder.color,
                        ),
                      ),
                    ),
                    if (reminder.priority == 'high')
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'High',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  reminder.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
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

class _HealthInsightsSection extends StatefulWidget {
  final String? icNumber;

  const _HealthInsightsSection({required this.icNumber});

  @override
  State<_HealthInsightsSection> createState() => _HealthInsightsSectionState();
}

class _HealthInsightsSectionState extends State<_HealthInsightsSection> {
  List<_InsightItem> _insights = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadInsights();
  }

  Future<void> _loadInsights() async {
    if (widget.icNumber == null) {
      setState(() {
        _insights = [];
        _loading = false;
      });
      return;
    }

    try {
      final db = await AppDatabase.open();
      final ic = widget.icNumber!;

      final lifestyle = await db.getLifestyleData(ic);
      final antropometri = await db.getAntropometriData(ic);
      final assessments = await db.listAssessments(ic);
      final hasCompletedAll = await db.hasCompletedAllAssessments(ic);

      final insights = <_InsightItem>[];

      if (!hasCompletedAll) {
        insights.add(_InsightItem(
          icon: Icons.info_outline,
          message:
              'Complete your assessments to get personalized health insights and recommendations.',
          color: Colors.blue,
          type: 'suggestion',
        ));
      } else {
        // Generate insights based on actual data
        // Diet score insights
        try {
          final myMinddAssessment = assessments.firstWhere(
            (a) => a.assessment.kind == 'MYMINDD',
          );
          final dietScore = myMinddAssessment.assessment.score;
          if (dietScore >= 8.0) {
            insights.add(_InsightItem(
              icon: Icons.emoji_events,
              message:
                  'Excellent! Your MY-MINDD diet score of ${dietScore.toStringAsFixed(1)}/11.0 shows you\'re following a brain-healthy diet.',
              color: Colors.green,
              type: 'positive',
            ));
          } else if (dietScore >= 6.0) {
            insights.add(_InsightItem(
              icon: Icons.trending_up,
              message:
                  'Your diet score is ${dietScore.toStringAsFixed(1)}/11.0. Consider adding more whole grains and vegetables to boost it.',
              color: Colors.orange,
              type: 'neutral',
            ));
          } else {
            insights.add(_InsightItem(
              icon: Icons.warning,
              message:
                  'Your diet score of ${dietScore.toStringAsFixed(1)}/11.0 needs improvement. Focus on increasing healthy foods and reducing processed items.',
              color: Colors.red,
              type: 'warning',
            ));
          }
        } catch (e) {
          // MYMINDD assessment not found
        }

        // Cognitive test insights
        try {
          final gdsAssessment = assessments.firstWhere(
            (a) => a.assessment.kind == 'GDS',
          );
          final gds = gdsAssessment.assessment.score.toInt();
          if (gds <= 5) {
            insights.add(_InsightItem(
              icon: Icons.check_circle,
              message:
                  'Your GDS score of $gds indicates good mental well-being. Keep up the positive habits!',
              color: Colors.green,
              type: 'positive',
            ));
          } else if (gds <= 10) {
            insights.add(_InsightItem(
              icon: Icons.info,
              message:
                  'Your GDS score of $gds suggests moderate mood symptoms. Consider consulting with healthcare providers.',
              color: Colors.orange,
              type: 'neutral',
            ));
          }
        } catch (e) {
          // GDS assessment not found
        }

        // BMI insights
        if (antropometri?.bmi != null) {
          final bmi = antropometri!.bmi!;
          if (bmi >= 18.5 && bmi <= 24.9) {
            insights.add(_InsightItem(
              icon: Icons.thumb_up,
              message:
                  'Your BMI of ${bmi.toStringAsFixed(1)} is within the healthy range. Great work maintaining your weight!',
              color: Colors.green,
              type: 'positive',
            ));
          } else if (bmi > 27) {
            insights.add(_InsightItem(
              icon: Icons.fitness_center,
              message:
                  'Your BMI of ${bmi.toStringAsFixed(1)} is above normal. Consider gradual weight loss through diet and exercise.',
              color: Colors.orange,
              type: 'neutral',
            ));
          }
        }

        // Activity insights
        if (lifestyle?.physicalActivity == 'Never') {
          insights.add(_InsightItem(
            icon: Icons.directions_walk,
            message:
                'Start with 30 minutes of daily physical activity to improve your overall health.',
            color: Colors.blue,
            type: 'suggestion',
          ));
        } else if (lifestyle?.physicalActivity == 'Frequent') {
          insights.add(_InsightItem(
            icon: Icons.fitness_center,
            message:
                'Great job staying physically active! Regular exercise supports brain health.',
            color: Colors.green,
            type: 'positive',
          ));
        }
      }

      setState(() {
        _insights = insights;
        _loading = false;
      });
    } catch (e) {
      print('Error loading insights: $e');
      setState(() {
        _insights = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox.shrink();
    }

    final insights = _insights;

    if (insights.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.insights,
                  color: Colors.teal.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Health Insights',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...insights.map((insight) => _InsightCard(insight: insight)),
        ],
      ),
    );
  }
}

class _InsightItem {
  final IconData icon;
  final String message;
  final Color color;
  final String type; // 'positive', 'neutral', 'warning', 'suggestion'

  _InsightItem({
    required this.icon,
    required this.message,
    required this.color,
    required this.type,
  });
}

class _InsightCard extends StatelessWidget {
  final _InsightItem insight;

  const _InsightCard({required this.insight});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: insight.color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: insight.color.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: insight.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(insight.icon, color: insight.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              insight.message,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MotivationalQuotesSection extends StatefulWidget {
  const _MotivationalQuotesSection();

  @override
  State<_MotivationalQuotesSection> createState() =>
      _MotivationalQuotesSectionState();
}

class _MotivationalQuotesSectionState
    extends State<_MotivationalQuotesSection> {
  late int _currentQuoteIndex;

  List<_QuoteItem> get _quotes {
    final l10n = L10n.of();
    return [
      _QuoteItem(
        quote: l10n.quoteHealthyMind,
        category: l10n.brainHealth,
        icon: Icons.psychology,
        color: Colors.purple,
      ),
      _QuoteItem(
        quote: l10n.quoteNutrition,
        category: l10n.nutrition,
        icon: Icons.restaurant,
        color: Colors.green,
      ),
      _QuoteItem(
        quote: l10n.quoteWellness,
        category: l10n.wellness,
        icon: Icons.favorite,
        color: Colors.red,
      ),
      _QuoteItem(
        quote: l10n.quoteHealthMonitoring,
        category: l10n.healthMonitoring,
        icon: Icons.health_and_safety,
        color: Colors.blue,
      ),
      _QuoteItem(
        quote: l10n.quoteMentalExercise,
        category: l10n.mentalExercise,
        icon: Icons.fitness_center,
        color: Colors.orange,
      ),
      _QuoteItem(
        quote: l10n.quoteDietTip,
        category: l10n.dietTip,
        icon: Icons.eco,
        color: Colors.teal,
      ),
      _QuoteItem(
        quote: l10n.quoteLifestyle,
        category: l10n.lifestyle,
        icon: Icons.group,
        color: Colors.indigo,
      ),
      _QuoteItem(
        quote: l10n.quotePrevention,
        category: l10n.prevention,
        icon: Icons.shield,
        color: Colors.amber,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    // Change quote daily based on day of year
    final dayOfYear =
        DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    _currentQuoteIndex = dayOfYear % _quotes.length;
  }

  void _nextQuote() {
    setState(() {
      _currentQuoteIndex = (_currentQuoteIndex + 1) % _quotes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuote = _quotes[_currentQuoteIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: currentQuote.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.format_quote,
                  color: currentQuote.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  L10n.of().dailyMotivation,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A3A4A),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.refresh, color: currentQuote.color, size: 28),
                onPressed: _nextQuote,
                tooltip: L10n.of().nextQuote,
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: currentQuote.color.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: currentQuote.color.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      currentQuote.icon,
                      color: currentQuote.color,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currentQuote.category,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: currentQuote.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '"${currentQuote.quote}"',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A3A4A),
                    height: 1.4,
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

class _QuoteItem {
  final String quote;
  final String category;
  final IconData icon;
  final Color color;

  _QuoteItem({
    required this.quote,
    required this.category,
    required this.icon,
    required this.color,
  });
}

/// Today's goal and whether food has been tracked.
class _TodayCard extends StatefulWidget {
  const _TodayCard();

  @override
  State<_TodayCard> createState() => _TodayCardState();
}

class _TodayCardState extends State<_TodayCard> {
  String _goal = '';
  bool _tracked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final ic = ProgressState.icNumber ?? 'device';
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final tracked =
        prefs.getString('mymindd_track_${ic}_${now.year}-$month-$day') != null;
    final goal = (prefs.getString('smart_goal_text') ?? '').trim();
    if (goal == _goal && tracked == _tracked) return;
    setState(() {
      _goal = goal;
      _tracked = tracked;
    });
  }

  String _dayLine(bool malay) {
    final now = DateTime.now();
    const en = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const ms = [
      'Isnin',
      'Selasa',
      'Rabu',
      'Khamis',
      'Jumaat',
      'Sabtu',
      'Ahad',
    ];
    const monthsEn = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const monthsMs = [
      'Jan',
      'Feb',
      'Mac',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ogos',
      'Sep',
      'Okt',
      'Nov',
      'Dis',
    ];
    final name = (malay ? ms : en)[now.weekday - 1];
    final month = (malay ? monthsMs : monthsEn)[now.month - 1];
    return '$name, ${now.day} $month';
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    final tone = _tracked ? const Color(0xFF3AA48F) : const Color(0xFF3085B0);
    final wash = _tracked ? const Color(0xFFE7F6F2) : const Color(0xFFE8F4FA);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tone.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: wash,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(23),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: tone,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _tracked
                        ? Icons.check_rounded
                        : Icons.restaurant_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        malay ? 'Hari Ini' : 'Today',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF5A6F7C),
                        ),
                      ),
                      Text(
                        _dayLine(malay),
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF14384F),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _tracked
                              ? (malay ? 'Sudah direkod' : 'Recorded')
                              : (malay ? 'Belum direkod' : 'Not recorded yet'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: tone,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.flag_rounded,
                      color: Color(0xFF3AA48F),
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _goal.isEmpty
                            ? (malay
                                ? 'Tetapkan matlamat SMART, kemudian rekod makanan hari ini.'
                                : 'Set a SMART goal, then record today’s food.')
                            : _goal,
                        style: const TextStyle(
                          fontSize: 18,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF14384F),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(
                      context,
                      TrackPage.routeName,
                    );
                  },
                  icon: Icon(
                    _tracked
                        ? Icons.visibility_rounded
                        : Icons.edit_note_rounded,
                    size: 26,
                  ),
                  label: Text(
                    _tracked
                        ? (malay ? 'Lihat rekod' : 'See today’s record')
                        : (malay ? 'Rekod hari ini' : 'Record today'),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: tone,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(58),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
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

/// Home block under Quick Actions.
/// Before a goal is saved it invites the user to set one.
/// After a goal is saved it shows that goal, a new-goal button, and recipes.
class _GoalHomeSection extends StatefulWidget {
  const _GoalHomeSection();

  @override
  State<_GoalHomeSection> createState() => _GoalHomeSectionState();
}

class _GoalHomeSectionState extends State<_GoalHomeSection> {
  static const Map<String, String> _motivationLines = {
    'I want to live with dignity and independence.':
        'Every healthy choice helps you stay independent.',
    'I want to protect my memory for my family.':
        'You are taking steps to protect your memory for the people you love.',
    'I want to stay sharp and make my own decisions.':
        'Keep going—your choices today support a sharper mind.',
    'I want to keep doing the activities I enjoy.':
        'Good progress! Stay healthy so you can keep doing what you enjoy.',
    'I want to stay healthy and enjoy more meaningful time with my loved ones.':
        'Each small step brings you closer to more meaningful time with your loved ones.',
  };

  String _goal = '';
  String _groupId = '';
  List<String> _groupIds = const [];
  String _motivationLine = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final goal = (prefs.getString('smart_goal_text') ?? '').trim();
    final groupId = (prefs.getString('smart_goal_group_id') ?? '').trim();
    final savedFoods = prefs.getStringList('smart_goal_foods') ?? const [];
    final groupIds = [
      for (final id in savedFoods)
        if (id.trim().isNotEmpty) id.trim(),
    ];
    if (groupIds.isEmpty && groupId.isNotEmpty) groupIds.add(groupId);
    final motivation = prefs.getString('smart_goal_motivation');
    final line = _motivationLines[motivation] ?? '';
    if (goal == _goal &&
        groupId == _groupId &&
        line == _motivationLine &&
        _sameIds(groupIds, _groupIds)) {
      return;
    }
    setState(() {
      _goal = goal;
      _groupId = groupId;
      _groupIds = groupIds;
      _motivationLine = line;
    });
  }

  bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _openGoal() {
    Navigator.pushNamed(
      context,
      GoalSettingPage.routeName,
      arguments: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = MyMinddFoodGroup.byId(_groupId);
    final malay = Language.code == 'ms';
    if (_goal.isEmpty || group == null) {
      return _GoalInvite(malay: malay, onSet: _openGoal);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RecipeBanner(
          group: group,
          groupIds: _groupIds,
          malay: malay,
          onOpen: () {
            Navigator.pushNamed(
              context,
              GoalRecipesPage.routeName,
              arguments: _groupId,
            );
          },
        ),
        const SizedBox(height: 16),
        _GoalBanner(
          goal: _goal,
          motivationLine: _motivationLine,
          malay: malay,
          onNewGoal: _openGoal,
        ),
      ],
    );
  }
}

class _RecipeBanner extends StatelessWidget {
  final MyMinddFoodGroup group;
  final List<String> groupIds;
  final bool malay;
  final VoidCallback onOpen;

  const _RecipeBanner({
    required this.group,
    required this.groupIds,
    required this.malay,
    required this.onOpen,
  });

  bool get _limit => group.goalType == FoodGoalType.limit;

  String _chosenNames() {
    final names = <String>[
      for (final id in groupIds)
        if (MyMinddFoodGroup.byId(id) != null) MyMinddFoodGroup.byId(id)!.name,
    ];
    if (names.isEmpty) return group.name;
    return names.join(' · ');
  }

  Widget _exampleButton(
    BuildContext context,
    bool malay,
    String groupId,
    String? groupName,
  ) {
    final label = groupName ??
        (malay ? 'Lihat contoh makanan' : 'View food examples');
    final onPressed = () {
      Navigator.pushNamed(
        context,
        FoodExamplesPage.routeName,
        arguments: groupId,
      );
    };
    final icon = const Icon(Icons.grid_view_rounded, size: 26);
    final textStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: _limit
          ? FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: GoalUi.brand,
                textStyle: textStyle,
                shape: shape,
              ),
              onPressed: onPressed,
              icon: icon,
              label: Text(label),
            )
          : OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white, width: 2),
                textStyle: textStyle,
                shape: shape,
              ),
              onPressed: onPressed,
              icon: icon,
              label: Text(label),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3085B0), Color(0xFF2E9A86)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3085B0).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: FoodGroupIcon(group: group, size: 84),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _limit
                            ? (malay ? 'Contoh makanan' : 'Food examples')
                            : (malay ? 'Resepi anda' : 'Your recipes'),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _chosenNames(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _limit
                  ? (malay
                      ? 'Makanan ini tiada resepi. Lihat contoh makanan dan saiz hidangan.'
                      : 'This food has no recipes. Look at the food examples and serving sizes.')
                  : (malay
                      ? 'Resepi dan contoh makanan untuk matlamat ini.'
                      : 'Recipes and food examples for this goal.'),
              style: const TextStyle(
                fontSize: 17,
                height: 1.35,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            if (!_limit) ...[
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: GoalUi.brand,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: onOpen,
                  icon: const Icon(Icons.menu_book_rounded, size: 26),
                  label: Text(malay ? 'Lihat resepi' : 'View recipes'),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (_limit && groupIds.length > 1)
              for (final id in groupIds) ...[
                if (id != groupIds.first) const SizedBox(height: 10),
                _exampleButton(
                  context,
                  malay,
                  id,
                  MyMinddFoodGroup.byId(id)?.name,
                ),
              ]
            else
              _exampleButton(context, malay, group.id, null),
            if (!_limit) _RecipeAdBanner(groupIds: groupIds, malay: malay),
          ],
        ),
      ),
    );
  }
}

class _AdSlide {
  final SheetRecipe recipe;
  final MyMinddFoodGroup group;
  final String path;
  final bool cover;

  const _AdSlide(this.recipe, this.group, this.path, this.cover);
}

class _RecipeAdBanner extends StatefulWidget {
  final List<String> groupIds;
  final bool malay;

  const _RecipeAdBanner({required this.groupIds, required this.malay});

  @override
  State<_RecipeAdBanner> createState() => _RecipeAdBannerState();
}

class _RecipeAdBannerState extends State<_RecipeAdBanner>
    with SingleTickerProviderStateMixin {
  final PageController _page = PageController();
  late final AnimationController _progress;
  int _index = 0;

  List<_AdSlide> get _slides {
    final seen = <String>{};
    final slides = <_AdSlide>[];
    for (final id in widget.groupIds) {
      final group = MyMinddFoodGroup.byId(id);
      if (group == null) continue;
      for (final recipe in MyMinddSheetRecipes.forGroup(id)) {
        if (!seen.add(recipe.id)) continue;
        final weekly = MyMinddRecipePhotos.of(recipe.id)?.hero;
        final path = weekly ?? MyMinddExamplePhotos.forRecipe(recipe.id);
        if (path == null) continue;
        slides.add(_AdSlide(recipe, group, path, weekly != null));
      }
    }
    return slides;
  }

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _advance();
      });
    _progress.forward();
  }

  @override
  void didUpdateWidget(covariant _RecipeAdBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groupIds.join('|') != widget.groupIds.join('|')) {
      _index = 0;
      if (_page.hasClients) _page.jumpToPage(0);
      _progress.forward(from: 0);
    }
  }

  void _advance() {
    final count = _slides.length;
    if (!mounted || count == 0) return;
    if (count == 1 || !_page.hasClients) {
      _progress.forward(from: 0);
      return;
    }
    _page.animateToPage(
      (_index + 1) % count,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    if (slides.isEmpty) return const SizedBox.shrink();
    final safeIndex = _index.clamp(0, slides.length - 1);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          SizedBox(
            height: 230,
            child: PageView.builder(
              controller: _page,
              itemCount: slides.length,
              onPageChanged: (value) {
                setState(() => _index = value);
                _progress.forward(from: 0);
              },
              itemBuilder: (context, index) {
                final slide = slides[index];
                final more = slide.group.goalType == FoodGoalType.eatMore;
                final action = widget.malay
                    ? (more ? 'Makan lebih' : 'Kurangkan')
                    : (more ? 'Eat more' : 'Eat less');
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: Colors.white,
                    elevation: 2,
                    shadowColor: Colors.black26,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RecipeDetailPage.routeName,
                          arguments: {'id': slide.recipe.id},
                        );
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(
                            color: Colors.white,
                            child: Image.asset(
                              slide.path,
                              fit: slide.cover ? BoxFit.cover : BoxFit.contain,
                            ),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x66000000),
                                  Color(0x00000000),
                                  Color(0xE6123040),
                                ],
                                stops: [0, 0.38, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            top: 12,
                            right: 12,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$action · ${slide.group.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF1A3A4A),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: Text(
                              slide.recipe.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: slides.length < 2 ? 1 : _progress.value,
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.35),
                  color: Colors.white,
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${safeIndex + 1} / ${slides.length}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalBanner extends StatelessWidget {
  final String goal;
  final String motivationLine;
  final bool malay;
  final VoidCallback onNewGoal;

  const _GoalBanner({
    required this.goal,
    required this.motivationLine,
    required this.malay,
    required this.onNewGoal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD7E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: GoalUi.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.flag_rounded,
                  color: GoalUi.accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  malay ? 'Matlamat SMART anda' : 'Your SMART goal',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: GoalUi.ink,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            goal,
            style: const TextStyle(
              fontSize: 20,
              height: 1.35,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          if (motivationLine.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F6F2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                motivationLine,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F6B5A),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: GoalUi.brand,
                side: const BorderSide(color: GoalUi.brand, width: 2),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onNewGoal,
              icon: const Icon(Icons.edit_rounded, size: 24),
              label: Text(malay ? 'Matlamat baharu' : 'Set a new goal'),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalInvite extends StatelessWidget {
  final bool malay;
  final VoidCallback onSet;

  const _GoalInvite({required this.malay, required this.onSet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD7E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            malay ? 'Matlamat SMART anda' : 'Your SMART goal',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            malay
                ? 'Pilih satu kumpulan makanan. Resepi untuk makanan itu akan muncul di sini.'
                : 'Choose one food group. Recipes for that food will appear here.',
            style: const TextStyle(
              fontSize: 17,
              height: 1.4,
              color: GoalUi.ink,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: GoalUi.brand,
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onSet,
              child: Text(
                malay ? 'Tetapkan matlamat SMART' : 'Set a SMART goal',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StaggeredReveal extends StatelessWidget {
  final AnimationController controller;
  final double start;
  final double end;
  final Widget child;

  const _StaggeredReveal({
    required this.controller,
    required this.start,
    required this.end,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final Animation<double> fade = CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeIn),
    );
    final Animation<Offset> slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    ));

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}

class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst();

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = [
      const Color(0xFF4CAF50),
      const Color(0xFF2196F3),
      const Color(0xFFFFC107),
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
    ];

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final double t = Curves.easeOut.transform(_controller.value);
          return Opacity(
            opacity: 1.0 - t * 0.3,
            child: Stack(
              children: List.generate(20, (i) {
                final double dx = (i % 10) / 10.0;
                final double dir = i.isEven ? -1.0 : 1.0;
                final double dy = t;
                final double sway = (1 - t) * 40.0 * dir;
                return Positioned(
                  left: MediaQuery.of(context).size.width * dx + sway,
                  top: MediaQuery.of(context).size.height * 0.25 * dy,
                  child: Transform.rotate(
                    angle: (i * 18 + t * 360) * 0.0174533,
                    child: Container(
                      width: 8 + (i % 3) * 3,
                      height: 8 + (i % 4) * 2,
                      decoration: BoxDecoration(
                        color: colors[i % colors.length],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
