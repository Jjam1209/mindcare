import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'landing_page.dart';
import '../utils/l10n.dart';

// Custom flag widgets
class UKUSFlag extends StatelessWidget {
  final double size;
  const UKUSFlag({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: ClipOval(
        child: CustomPaint(
          painter: UKUSFlagPainter(),
        ),
      ),
    );
  }
}

class MalaysiaFlag extends StatelessWidget {
  final double size;
  const MalaysiaFlag({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: ClipOval(
        child: CustomPaint(
          painter: MalaysiaFlagPainter(),
        ),
      ),
    );
  }
}

class UKUSFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Blue background
    final bluePaint = Paint()..color = const Color(0xFF012169);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bluePaint);

    // White diagonal lines (St. Andrew's Cross)
    final whitePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = size.width * 0.08
      ..style = PaintingStyle.stroke;

    // Diagonal lines
    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, size.height),
      whitePaint,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      whitePaint,
    );

    // Red diagonal lines (St. Patrick's Cross)
    final redPaint = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = size.width * 0.05
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, size.height),
      redPaint,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(0, size.height),
      redPaint,
    );

    // Red cross (St. George's Cross)
    final redCrossPaint = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = size.width * 0.08
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      redCrossPaint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      redCrossPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MalaysiaFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Blue canton (left third)
    final bluePaint = Paint()..color = const Color(0xFF010066);
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width / 3, size.height), bluePaint);

    // Red and white stripes
    final stripeHeight = size.height / 14;
    for (int i = 0; i < 14; i++) {
      final paint = Paint()
        ..color = (i % 2 == 0) ? const Color(0xFFCE1126) : Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(
          size.width / 3,
          i * stripeHeight,
          size.width * 2 / 3,
          stripeHeight,
        ),
        paint,
      );
    }

    // Yellow crescent and star
    final yellowPaint = Paint()..color = const Color(0xFFFFD700);

    // Crescent moon
    final crescentPath = Path();
    final centerX = size.width / 6;
    final centerY = size.height / 2;
    final radius = size.width * 0.08;

    crescentPath.addArc(
      Rect.fromCircle(
          center: Offset(centerX - radius * 0.3, centerY), radius: radius),
      0.3,
      3.14,
    );
    crescentPath.addArc(
      Rect.fromCircle(
          center: Offset(centerX + radius * 0.3, centerY),
          radius: radius * 0.7),
      3.14,
      3.14,
    );
    canvas.drawPath(crescentPath, yellowPaint);

    // 14-pointed star
    final starPath = Path();
    final starCenterX = centerX + radius * 0.8;
    final starRadius = size.width * 0.06;

    for (int i = 0; i < 14; i++) {
      final angle = (i * 2 * 3.14159) / 14;
      final x = starCenterX + starRadius * cos(angle);
      final y = centerY + starRadius * sin(angle);

      if (i == 0) {
        starPath.moveTo(x, y);
      } else {
        starPath.lineTo(x, y);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, yellowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LanguagePage extends StatefulWidget {
  static const String routeName = '/language';

  const LanguagePage({super.key});

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _bounceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));

    _bounceAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticInOut,
    ));

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _slideController.forward();
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      _bounceController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _select(BuildContext context, String code) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', code);
    Language.code = code;
    // For now we just navigate; localization wiring can be added later
    // based on this saved preference.
    // Navigate to landing page
    // Remove all previous routes to prevent back to language chooser.
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        LandingPage.routeName,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade50.withOpacity(0.3),
              Colors.green.shade100.withOpacity(0.2),
              scheme.primary.withOpacity(0.1),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Background wallpaper with elderly man's face
            Positioned.fill(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.green.withOpacity(0.3), // Beautiful green tint
                  BlendMode.overlay,
                ),
                child: Opacity(
                  opacity: 0.6, // Increased opacity for better visibility
                  child: Image.asset(
                    'assets/picture/elderly_man_wallpaper.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      print('Error loading wallpaper image: $error');
                      return Container(
                        color: Colors.green.shade100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported,
                                  size: 50, color: Colors.grey.shade600),
                              SizedBox(height: 10),
                              Text(
                                'Wallpaper not found',
                                style: TextStyle(
                                    color: Colors.grey.shade600, fontSize: 16),
                              ),
                              Text(
                                'Error: $error',
                                style: TextStyle(
                                    color: Colors.red.shade600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Gradient overlay for better text readability
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.2),
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.4),
                    ],
                  ),
                ),
              ),
            ),
            // Main content
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final logo = (constraints.maxWidth * 0.42).clamp(112.0, 180.0);
                  final shortScreen = constraints.maxHeight < 700;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 48,
                      ),
                      child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Welcome message with fade animation
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            // Animated logo image
                            AnimatedBuilder(
                              animation: _bounceAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _bounceAnimation.value,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(25),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              scheme.primary.withOpacity(0.4),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                        ),
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.15),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16.0),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.asset(
                                          'assets/picture/mind.jpg',
                                          width: logo,
                                          height: logo,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: shortScreen ? 20 : 32),
                            // App title - Large, bold, white text
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                              'MINDCARE',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 2.0,
                                height: 1.1,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    offset: const Offset(2, 2),
                                    blurRadius: 4,
                                  ),
                                  Shadow(
                                    color: Colors.black.withOpacity(0.3),
                                    offset: const Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            ),
                            SizedBox(height: shortScreen ? 8 : 12),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                              'Cognitive AI Risk Evaluation',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                letterSpacing: 0.8,
                                height: 1.3,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.4),
                                    offset: const Offset(1, 1),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: shortScreen ? 24 : 40),
                      // Language selection with slide animation
                      SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            Text(
                              'Choose your preferred language:',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.8,
                                height: 1.2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    offset: const Offset(1, 1),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            _LangButton(
                              color: scheme.primary,
                              icon: const _FlagIcon(path: 'uk.png', size: 28),
                              label: L10n.of().english,
                              onTap: () => _select(context, 'en'),
                            ),
                            const SizedBox(height: 20),
                            _LangButton(
                              color: scheme.primary,
                              icon:
                                  const _FlagIcon(path: 'malay.jpg', size: 28),
                              label: L10n.of().malay,
                              onTap: () => _select(context, 'ms'),
                            ),
                          ],
                        ),
                      ),
                    ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final Color color;
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _LangButton({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: FilledButton.icon(
          onPressed: onTap,
          icon: icon,
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Colors.white,
            ),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: color,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: Colors.white.withOpacity(0.25), width: 1),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagIcon extends StatelessWidget {
  final String path;
  final double size;
  const _FlagIcon({required this.path, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.9), width: 1),
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/picture/$path',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => Container(
            color: Colors.black12,
            child: const Icon(Icons.flag, size: 16, color: Colors.white70),
          ),
        ),
      ),
    );
  }
}
