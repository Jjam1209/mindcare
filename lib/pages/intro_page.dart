import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'recommendation_page.dart';
import '../services/wellness_journey_service.dart';
import '../utils/l10n.dart';

class IntroPage extends StatefulWidget {
  static const String routeName = '/intro';

  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  VideoPlayerController? _malayController;
  VideoPlayerController? _englishController;
  bool _isLoadingMalayVideo = true;
  bool _isLoadingEnglishVideo = true;
  String? _malayVideoError;
  String? _englishVideoError;
  int _challengeDay = 1;
  int _streakDays = 0;
  late String _selectedVideoLanguage;

  static const Color _brand = Color(0xFF3085B0);
  static const Color _accent = Color(0xFF3AA48F);

  @override
  void initState() {
    super.initState();
    _selectedVideoLanguage = Language.code == 'ms' ? 'ms' : 'en';
    _initVideos();
    _loadJourneySummary();
  }

  Future<void> _initVideos() async {
    await _initSingleVideo(
      isMalay: true,
      assetPath: 'assets/video/intro_malay.mp4',
    );
    await _initSingleVideo(
      isMalay: false,
      assetPath: 'assets/video/intro_english.mp4',
    );
  }

  Future<void> _initSingleVideo({
    required bool isMalay,
    required String assetPath,
  }) async {
    final controller = VideoPlayerController.asset(assetPath);
    try {
      await controller.initialize();
      await controller.setLooping(true);
      controller.addListener(_onVideoTick);
      if (!mounted) return;
      setState(() {
        if (isMalay) {
          _malayController = controller;
          _isLoadingMalayVideo = false;
        } else {
          _englishController = controller;
          _isLoadingEnglishVideo = false;
        }
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        if (isMalay) {
          _malayVideoError =
              'Malay video not found. Please add intro_malay.mp4 in assets/video/.';
          _isLoadingMalayVideo = false;
        } else {
          _englishVideoError =
              'English video not found. Please add intro_english.mp4 in assets/video/.';
          _isLoadingEnglishVideo = false;
        }
      });
    }
  }

  void _onVideoTick() {
    if (mounted) setState(() {});
  }

  Future<void> _loadJourneySummary() async {
    final day = await WellnessJourneyService.challengeDay();
    final streak = await WellnessJourneyService.getGardenStreak();
    if (!mounted) return;
    setState(() {
      _challengeDay = day;
      _streakDays = streak;
    });
  }

  Future<void> _startJourney() async {
    await WellnessJourneyService.startChallengeIfNeeded();
    if (!mounted) return;
    Navigator.pushNamed(context, RecommendationPage.routeName);
  }

  @override
  void dispose() {
    _malayController?.removeListener(_onVideoTick);
    _englishController?.removeListener(_onVideoTick);
    _malayController?.dispose();
    _englishController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        title: const Text('Intro'),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _brand.withValues(alpha: 0.08),
              Colors.white,
              _accent.withValues(alpha: 0.04),
            ],
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _IntroHeroHeader(brand: _brand, accent: _accent),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: const [
                  _FeatureChip(icon: Icons.psychology, label: 'Brain health'),
                  _FeatureChip(icon: Icons.restaurant, label: 'Nutrition'),
                  _FeatureChip(icon: Icons.favorite_outline, label: 'Wellness'),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Welcome to MINDCARE',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1B3A52),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Discover how this app supports cognitive wellness and healthy habits with clear, daily actions.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accent.withValues(alpha: 0.18)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _MetricChip(
                        label: 'Challenge day',
                        value: 'Day $_challengeDay',
                        icon: Icons.flag_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MetricChip(
                        label: 'Garden streak',
                        value: '$_streakDays days',
                        icon: Icons.local_florist_rounded,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _startJourney,
                icon: const Icon(Icons.rocket_launch_rounded),
                label: const Text(
                  'Start my wellness journey',
                  style:
                      TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _buildLanguageToggle(),
              const SizedBox(height: 12),
              _buildVideoSectionCard(
                title: _selectedVideoLanguage == 'ms'
                    ? 'Intro video (Malay)'
                    : 'Intro video (English)',
                video: _buildVideoArea(
                  controller: _selectedVideoLanguage == 'ms'
                      ? _malayController
                      : _englishController,
                  isLoading: _selectedVideoLanguage == 'ms'
                      ? _isLoadingMalayVideo
                      : _isLoadingEnglishVideo,
                  error: _selectedVideoLanguage == 'ms'
                      ? _malayVideoError
                      : _englishVideoError,
                ),
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _brand.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _languageButton(
              code: 'ms',
              label: 'Bahasa Melayu',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _languageButton(
              code: 'en',
              label: 'English',
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageButton({
    required String code,
    required String label,
  }) {
    final isSelected = _selectedVideoLanguage == code;
    final String flag = code == 'ms' ? '🇲🇾' : '🇬🇧';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        if (isSelected) return;
        setState(() {
          _selectedVideoLanguage = code;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? _brand : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _brand : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              flag,
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSectionCard({
    required String title,
    required Widget video,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _brand.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _brand.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.play_circle_outline,
                          color: _brand, size: 26),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B3A52),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: ColoredBox(
                    color: Colors.black87,
                    child: video,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoArea({
    required VideoPlayerController? controller,
    required bool isLoading,
    required String? error,
  }) {
    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    final activeController = controller!;
    final playing = activeController.value.isPlaying;
    final ar = activeController.value.aspectRatio;
    final safeAr = ar > 0 ? ar : 16 / 9;

    return AspectRatio(
      aspectRatio: safeAr,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          VideoPlayer(activeController),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.22),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (playing) {
                  activeController.pause();
                } else {
                  activeController.play();
                }
                setState(() {});
              },
              child: Center(
                child: Icon(
                  playing
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_filled,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.9),
                  shadows: const [
                    Shadow(blurRadius: 12, color: Colors.black45),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroHeroHeader extends StatelessWidget {
  final Color brand;
  final Color accent;

  const _IntroHeroHeader({required this.brand, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            brand,
            const Color(0xFF2A6F96),
            accent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: brand.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 56,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Positioned(
            left: -10,
            bottom: -14,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.lightbulb_outline,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your journey starts here',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A calm, guided introduction — built for clarity in clinical demos.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF3085B0).withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF3085B0)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Color(0xFF1B3A52),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF3085B0).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF3085B0)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1B3A52),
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


