import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/test_state.dart';
import '../utils/l10n.dart';
import '../data/local/db.dart';
import '../services/database_service.dart';
import 'home_page.dart';
import 'home_menu_page.dart';
import 'language_page.dart';

const _textOnPhotoShadow = <Shadow>[
  Shadow(color: Color(0xCCFFFFFF), offset: Offset(0, 0), blurRadius: 10),
  Shadow(color: Color(0x59000000), offset: Offset(0, 1), blurRadius: 3),
];

const _inkBlack = Color(0xFF000000);
const _inkDark = Color(0xFF121212);
const _inkMuted = Color(0xFF2B2B2B);

class LandingPage extends StatefulWidget {
  static const String routeName = '/';

  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with TickerProviderStateMixin {
  final TextEditingController _icController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late AnimationController _logoController;
  late AnimationController _welcomeController;
  late AnimationController _formController;
  late AnimationController _backgroundController;
  late AnimationController _wallpaperController;
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;
  late Animation<double> _welcomeFade;
  late Animation<Offset> _welcomeSlide;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _subtitleFade;
  late Animation<Offset> _subtitleSlide;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _formScale;
  late Animation<double> _backgroundOpacity;
  late Animation<double> _wallpaperOpacity;
  late Animation<double> _wallpaperScale;
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    // Add listener to update counter
    _icController.addListener(() {
      setState(() {});
    });
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _welcomeController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _formController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _wallpaperController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );

    // Logo animations
    _logoScale = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    ));

    _logoRotation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutCubic,
    ));

    _logoOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeIn,
    ));

    // Welcome animations
    _welcomeFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: Curves.easeInOut,
    ));

    _welcomeSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: Curves.easeOutBack,
    ));

    // Title animations (staggered)
    _titleFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeInOut),
    ));

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    ));

    // Subtitle animations (staggered)
    _subtitleFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeInOut),
    ));

    _subtitleSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _welcomeController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
    ));

    // Form animations
    _formFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeInOut,
    ));

    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutCubic,
    ));

    _formScale = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutBack,
    ));

    // Background animation
    _backgroundOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));

    // Wallpaper animations
    _wallpaperOpacity = Tween<double>(
      begin: 0.0,
      end: 0.3,
    ).animate(CurvedAnimation(
      parent: _wallpaperController,
      curve: Curves.easeInOut,
    ));

    _wallpaperScale = Tween<double>(
      begin: 1.1,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _wallpaperController,
      curve: Curves.easeOutCubic,
    ));

    // Start animation sequence
    _startAnimationSequence();
  }

  void _startAnimationSequence() {
    // Start wallpaper first
    _wallpaperController.forward();

    // Start background
    _backgroundController.forward();

    // Start logo after a brief delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _logoController.forward();
    });

    // Start welcome after logo
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _welcomeController.forward();
    });

    // Show form after welcome animation
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        setState(() {
          _showForm = true;
        });
        _formController.forward();
      }
    });
  }

  @override
  void dispose() {
    _icController.dispose();
    _logoController.dispose();
    _welcomeController.dispose();
    _formController.dispose();
    _backgroundController.dispose();
    _wallpaperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          onPressed: () {
            Navigator.pushReplacementNamed(context, LanguagePage.routeName);
          },
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
          'MINDCARE',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 2.0,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
              Shadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Animated Wallpaper Background
          AnimatedBuilder(
            animation: _wallpaperController,
            builder: (context, child) {
              return Transform.scale(
                scale: _wallpaperScale.value,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200], // Fallback color
                    image: DecorationImage(
                      image: AssetImage('assets/picture/landingpage.jpg'),
                      fit: BoxFit.cover,
                      alignment: Alignment.centerLeft,
                      onError: (exception, stackTrace) {
                        print('Error loading landingpage.jpg: $exception');
                      },
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black
                          .withOpacity(_wallpaperOpacity.value * 0.5),
                    ),
                  ),
                ),
              );
            },
          ),
          // Gradient Overlay
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF3085B0)
                          .withOpacity(0.25 * _backgroundOpacity.value + 0.05),
                      const Color(0xFF3AA48F)
                          .withOpacity(0.20 * _backgroundOpacity.value + 0.03),
                      Colors.white.withOpacity(0.08),
                    ],
                    stops: const [0.0, 0.6, 1.0],
                  ),
                ),
              );
            },
          ),
          // Content
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: _FrostedCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Logo at the top
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTapDown: (_) => _logoController.forward(),
                        onTapUp: (_) => _logoController.reverse(),
                        onTapCancel: () => _logoController.reverse(),
                        child: AnimatedBuilder(
                          animation: _logoController,
                          builder: (context, child) {
                            return FadeTransition(
                              opacity: _logoOpacity,
                              child: Transform.scale(
                                scale: _logoScale.value,
                                child: Transform.rotate(
                                  angle: _logoRotation.value * 2 * 3.14159,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.asset(
                                        'assets/picture/mindcare.jpg',
                                        width: (MediaQuery.sizeOf(context).width * 0.28)
                                            .clamp(88.0, 120.0),
                                        height: (MediaQuery.sizeOf(context).width * 0.28)
                                            .clamp(88.0, 120.0),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Welcome Animation
                      FadeTransition(
                        opacity: _welcomeFade,
                        child: SlideTransition(
                          position: _welcomeSlide,
                          child: Column(
                            children: [
                              FadeTransition(
                                opacity: _titleFade,
                                child: SlideTransition(
                                  position: _titleSlide,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      L10n.of().welcomeToMindcare,
                                      style: theme.textTheme.headlineLarge?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: _inkBlack,
                                        fontSize: 28,
                                        height: 1.2,
                                        shadows: _textOnPhotoShadow,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              FadeTransition(
                                opacity: _subtitleFade,
                                child: SlideTransition(
                                  position: _subtitleSlide,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      L10n.of().earlyCognitiveImpairmentInsight,
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: _inkDark,
                                        letterSpacing: 0.2,
                                        fontSize: 18,
                                        height: 1.35,
                                        shadows: _textOnPhotoShadow,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Form Animation
                      if (_showForm)
                        FadeTransition(
                          opacity: _formFade,
                          child: SlideTransition(
                            position: _formSlide,
                            child: Transform.scale(
                              scale: _formScale.value,
                              child: Column(
                                children: [
                                  const SizedBox(height: 24),
                    Form(
                      key: _formKey,
                      child: TextFormField(
                        controller: _icController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: _inkBlack,
                          letterSpacing: 1.6,
                          height: 1.2,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.52),
                          labelText: L10n.of().icNumber,
                          floatingLabelStyle:
                              theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: _inkBlack,
                            fontSize: 18,
                          ),
                          labelStyle:
                              theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: _inkBlack,
                            fontSize: 20,
                            letterSpacing: 0.2,
                          ),
                          hintText: '000000000000',
                          hintStyle: const TextStyle(
                            color: _inkMuted,
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                            letterSpacing: 1.4,
                          ),
                          prefixIcon: const Icon(
                              Icons.badge_outlined,
                              size: 28,
                              color: _inkDark),
                          suffixIcon: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _icController,
                            builder: (context, value, child) {
                              if (value.text.isEmpty) return const SizedBox.shrink();
                              final digitCount = value.text.replaceAll(RegExp(r'[^0-9]'), '').length;
                              return Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: Center(
                                  widthFactor: 1.0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: digitCount == 12
                                          ? Colors.green.withOpacity(0.1)
                                          : Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$digitCount/12',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: digitCount == 12
                                            ? Colors.green.shade700
                                            : Colors.orange.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          helperText: L10n.of().enterExactly12Digits,
                          helperStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _inkDark,
                            height: 1.35,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF666666),
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Color(0xFF666666),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Color.lerp(
                                theme.primaryColor,
                                Colors.black,
                                0.25,
                              )!,
                              width: 2.5,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 2,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: Colors.red,
                              width: 3,
                            ),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 20,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return L10n.of().icNumberRequired;
                          }
                          final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
                          if (digitsOnly.length != 12) {
                            return L10n.of().icNumberMustBe12Digits;
                          }
                          return null;
                        },
                        onChanged: (value) {
                          // Counter updates automatically via controller listener
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                                            vertical: 20, horizontal: 24),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        elevation: 6,
                        ),
                        onPressed: () async {
                          // Validate form
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }

                          final String ic = _icController.text.trim();
                          
                          // Normalize IC (remove dashes, keep only digits)
                          final String normalizedIc = ic.replaceAll(RegExp(r'[^0-9]'), '');
                          
                          // Double check it's exactly 12 digits
                          if (normalizedIc.length != 12) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('IC number must be exactly 12 digits'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // Store IC and calculate age globally, and keep it on this phone.
                          ProgressState.setIcAndCalculateAge(normalizedIc);
                          await ProgressState.rememberSignedIn();

                          try {
                            // Check if user exists (checks both local DB and Firebase)
                            // This will also sync user from Firebase to local DB if found
                            final userExists = await DatabaseService.userExists(normalizedIc);

                            if (userExists) {
                              // User exists - get user data (from local or synced from Firebase)
                              final user = await DatabaseService.getUserByIc(normalizedIc);
                              if (user != null) {
                                if (user.age != null) {
                                  ProgressState.calculatedAge = user.age;
                                }
                                // Set gender from calculated or existing user data
                                if (ProgressState.calculatedGender != null) {
                                  CollectedData.gender = ProgressState.calculatedGender;
                                } else if (user.gender != null) {
                                  CollectedData.gender = user.gender;
                                }
                              }
                              
                              // Check if user has completed all assessments
                              final db = await AppDatabase.open();
                              final hasCompleted = await db.hasCompletedAllAssessments(normalizedIc);
                              
                              if (mounted) {
                                if (hasCompleted) {
                                  // All assessments done - go to home page
                                  Navigator.pushReplacementNamed(
                                    context,
                                    HomePage.routeName,
                                  );
                                } else {
                                  // Assessments not complete - go to assessment menu
                                  Navigator.pushReplacementNamed(
                                    context,
                                    HomeMenuPage.routeName,
                                  );
                                }
                              }
                            } else {
                              // New user - register and go to home menu page (must complete assessments)
                              final age = ProgressState.calculatedAge;
                              final gender = ProgressState.calculatedGender;
                              
                              // Set gender in CollectedData for use in demographic page
                              if (gender != null) {
                                CollectedData.gender = gender;
                              }
                              
                              // Create user using DatabaseService (saves to both local and Firebase)
                              await DatabaseService.upsertUser(
                                ic: normalizedIc,
                                age: age,
                                gender: gender,
                              );
                              if (mounted) {
                                Navigator.pushReplacementNamed(
                                  context,
                                  HomeMenuPage.routeName,
                                );
                              }
                            }
                          } catch (e) {
                            // If database error, still allow navigation but show warning
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: $e'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              // Still navigate to home menu as fallback
                              Navigator.pushReplacementNamed(
                                context,
                                HomeMenuPage.routeName,
                              );
                            }
                          }
                        },
                                      icon: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 28),
                                      label: Text(
                                        L10n.of().letsStart,
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.shield_moon_rounded,
                                        size: 20,
                                        color: _inkDark),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                        L10n.of().balancedModelEnabled,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          color: _inkDark,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                          height: 1.35,
                                          shadows: _textOnPhotoShadow,
                                        ),
                                      ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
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
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostedCard extends StatelessWidget {
  final Widget child;
  const _FrostedCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      child: child,
    );
  }
}
