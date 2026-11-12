import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local/db.dart';
import '../utils/test_state.dart';
import 'terms_page.dart';
import 'language_page.dart';
import 'home_menu_page.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  static const String routeName = '/splash';

  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late AnimationController _rotationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    // Scale animation (pop-up effect)
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Fade animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Rotation animation
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _startAnimations();
  }

  Future<void> _startAnimations() async {
    // Start fade in
    _fadeController.forward();

    // Start rotation (subtle)
    _rotationController.repeat(reverse: true);

    // Start scale animation with delay
    await Future.delayed(const Duration(milliseconds: 200));
    _scaleController.forward();

    // Wait for animations to complete (3 seconds total), then navigate
    await Future.delayed(const Duration(milliseconds: 3000));
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    if (!mounted) return;

    // Check if terms have been accepted (first launch check)
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? termsAcceptedValue = prefs.getBool('terms_accepted');
    final bool termsAccepted = termsAcceptedValue ?? false;
    
    print('═══════════════════════════════════════');
    print('🔍 Splash Navigation:');
    print('   Terms Accepted: $termsAccepted');
    
    if (!termsAccepted) {
      print('   → Navigating to: TermsPage (first launch)');
      print('═══════════════════════════════════════');
      if (mounted) {
        Navigator.pushReplacementNamed(context, TermsPage.routeName);
      }
      return;
    }

    final restored = await ProgressState.restoreSignedIn();
    if (!mounted) return;
    if (restored) {
      var nextRoute = HomeMenuPage.routeName;
      try {
        final db = await AppDatabase.open();
        final done = await db.hasCompletedAllAssessments(ProgressState.icNumber!);
        if (done) nextRoute = HomePage.routeName;
      } catch (e) {
        print('   Signed-in restore check failed: $e');
      }
      print('   → Signed in, navigating to: $nextRoute');
      print('═══════════════════════════════════════');
      if (mounted) Navigator.pushReplacementNamed(context, nextRoute);
      return;
    }

    print('   → Navigating to: LanguagePage');
    print('═══════════════════════════════════════');
    if (mounted) {
      Navigator.pushReplacementNamed(context, LanguagePage.routeName);
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withOpacity(0.1),
              scheme.secondary.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                final shortest = MediaQuery.sizeOf(context).shortestSide;
                final logo = (shortest * 0.62).clamp(160.0, 320.0);
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Container(
                      width: logo,
                      height: logo,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: scheme.primary.withOpacity(0.3),
                            blurRadius: 50,
                            spreadRadius: 15,
                            offset: const Offset(0, 15),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 35,
                            spreadRadius: 8,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/picture/mindcare.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: scheme.primary.withOpacity(0.1),
                              child: Icon(
                                Icons.health_and_safety,
                                size: logo * 0.48,
                                color: scheme.primary,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
