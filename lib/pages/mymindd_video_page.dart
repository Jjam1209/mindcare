import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../utils/l10n.dart';
import '../widgets/goal_ui.dart';

/// Plays the English or Malay MY-MINDD video with a standard player bar.
class MyMinddVideoPage extends StatefulWidget {
  const MyMinddVideoPage({super.key});

  @override
  State<MyMinddVideoPage> createState() => _MyMinddVideoPageState();
}

class _MyMinddVideoPageState extends State<MyMinddVideoPage> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _playing = false;
  bool _showControls = true;
  int _shownSecond = -1;
  String? _error;
  Timer? _hideTimer;

  static const String _english = 'assets/video/mymindd_english.mp4';
  static const String _malay = 'assets/video/mymindd_malay.mp4';

  @override
  void initState() {
    super.initState();
    _load(Language.code == 'ms' ? _malay : _english);
  }

  Future<void> _load(String path) async {
    final controller = VideoPlayerController.asset(path);
    try {
      await controller.initialize();
      controller.addListener(() {
        if (!mounted) return;
        final playing = controller.value.isPlaying;
        final second = controller.value.position.inSeconds;
        if (playing == _playing && second == _shownSecond) return;
        final started = playing && !_playing;
        final stopped = !playing && _playing;
        setState(() {
          _playing = playing;
          _shownSecond = second;
          if (stopped) _showControls = true;
        });
        if (started) _armHide();
        if (stopped) _hideTimer?.cancel();
      });
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _ready = true;
      });
    } catch (_) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _error = L10n.of().t(
          'The Video Could Not Be Opened.',
          'Video Tidak Dapat Dibuka.',
        );
      });
    }
  }

  Future<void> _seek(int seconds) async {
    final controller = _controller;
    if (controller == null) return;
    final next = controller.value.position + Duration(seconds: seconds);
    final total = controller.value.duration;
    if (next < Duration.zero) {
      await controller.seekTo(Duration.zero);
    } else if (next > total) {
      await controller.seekTo(total);
    } else {
      await controller.seekTo(next);
    }
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    _reveal();
  }

  void _reveal() {
    _hideTimer?.cancel();
    if (!_showControls && mounted) {
      setState(() => _showControls = true);
    }
    _armHide();
  }

  void _armHide() {
    _hideTimer?.cancel();
    if (!_playing) return;
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_playing) return;
      setState(() => _showControls = false);
    });
  }

  void _onSurfaceTap() {
    if (_showControls) {
      _hideTimer?.cancel();
      setState(() => _showControls = false);
    } else {
      _reveal();
    }
  }

  String _clock(Duration time) {
    final hours = time.inHours;
    final minutes = time.inMinutes.remainder(60);
    final seconds = time.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final malay = Language.code == 'ms';
    final controller = _controller;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F8),
      appBar: AppBar(
        title: const Text(
          'MY-MINDD Video',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        backgroundColor: Colors.white,
        foregroundColor: GoalUi.ink,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF1A2430),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: _error != null
                  ? SizedBox(
                      height: 240,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    )
                  : (!_ready || controller == null)
                      ? const SizedBox(
                          height: 240,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        )
                      : AspectRatio(
                          aspectRatio: controller.value.aspectRatio == 0
                              ? 16 / 9
                              : controller.value.aspectRatio,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              VideoPlayer(controller),
                              Positioned.fill(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _onSurfaceTap,
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  ignoring: !_showControls,
                                  child: AnimatedOpacity(
                                    opacity: _showControls ? 1 : 0,
                                    duration: const Duration(milliseconds: 220),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        const DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0x66000000),
                                                Color(0x00000000),
                                                Color(0xCC000000),
                                              ],
                                              stops: [0, 0.42, 1],
                                            ),
                                          ),
                                        ),
                                        Center(
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              _roundButton(
                                                onPressed: () {
                                                  _seek(-15);
                                                  _reveal();
                                                },
                                                child: const _SkipMark(
                                                  back: true,
                                                ),
                                              ),
                                              const SizedBox(width: 22),
                                              _roundButton(
                                                onPressed: _toggle,
                                                size: 78,
                                                child: Icon(
                                                  _playing
                                                      ? Icons.pause_rounded
                                                      : Icons.play_arrow_rounded,
                                                  color: Colors.white,
                                                  size: 46,
                                                ),
                                              ),
                                              const SizedBox(width: 22),
                                              _roundButton(
                                                onPressed: () {
                                                  _seek(15);
                                                  _reveal();
                                                },
                                                child: const _SkipMark(
                                                  back: false,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 14,
                                child: IgnorePointer(
                                  ignoring: !_showControls,
                                  child: AnimatedOpacity(
                                    opacity: _showControls ? 1 : 0,
                                    duration: const Duration(milliseconds: 220),
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'MY-MINDD',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      malay
                                          ? 'Video Bahasa Melayu'
                                          : 'English Video',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: VideoProgressIndicator(
                                            controller,
                                            allowScrubbing: true,
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            colors: const VideoProgressColors(
                                              playedColor: Colors.white,
                                              bufferedColor: Colors.white38,
                                              backgroundColor: Colors.white24,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${_clock(controller.value.position)} / ${_clock(controller.value.duration)}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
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
        ],
      ),
    );
  }

  Widget _roundButton({
    required VoidCallback onPressed,
    required Widget child,
    double size = 64,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _SkipMark extends StatelessWidget {
  final bool back;

  const _SkipMark({required this.back});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          back ? Icons.replay_rounded : Icons.forward_rounded,
          color: Colors.white,
          size: 26,
        ),
        const Text(
          '15',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ],
    );
  }
}
