import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import 'package:petualangansiagabumi/core/utils/providers.dart';

const String kLessonVideoAsset = 'assets/video/belajar_siaga_bencana.mp4';

class VideoScreen extends ConsumerStatefulWidget {
  const VideoScreen({super.key});

  @override
  ConsumerState<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends ConsumerState<VideoScreen> {
  late final VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Narasi lain dihentikan agar suara video terdengar jelas.
    unawaited(ref.read(audioControllerProvider).stopNarration());
    _controller = VideoPlayerController.asset(kLessonVideoAsset);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller.play();
    }).catchError((Object e) {
      debugPrint('Video gagal dimuat: $e');
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    final v = _controller.value;
    if (v.isPlaying) {
      _controller.pause();
    } else {
      if (v.position >= v.duration) _controller.seekTo(Duration.zero);
      _controller.play();
    }
  }

  void _seekBy(int seconds) {
    final v = _controller.value;
    var target = v.position + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (target > v.duration) target = v.duration;
    _controller.seekTo(target);
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('Video Edukasi'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: _failed
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Video belum bisa diputar. Coba buka kembali halaman ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                )
              : !_controller.value.isInitialized
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 12),
                        Text('Memuat video...', style: TextStyle(color: Colors.white70)),
                      ],
                    )
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 8, 20, 14),
                            child: Text(
                              'Belajar Siaga Bencana',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                          ),
                          GestureDetector(
                            onTap: _togglePlay,
                            child: AspectRatio(
                              aspectRatio: _controller.value.aspectRatio,
                              child: VideoPlayer(_controller),
                            ),
                          ),
                          ValueListenableBuilder<VideoPlayerValue>(
                            valueListenable: _controller,
                            builder: (context, v, _) => _Controls(
                              value: v,
                              position: _fmt(v.position),
                              duration: _fmt(v.duration),
                              onToggle: _togglePlay,
                              onBack: () => _seekBy(-10),
                              onForward: () => _seekBy(10),
                              onSeek: (ms) => _controller.seekTo(Duration(milliseconds: ms.round())),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  final VideoPlayerValue value;
  final String position;
  final String duration;
  final VoidCallback onToggle;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final ValueChanged<double> onSeek;

  const _Controls({
    required this.value,
    required this.position,
    required this.duration,
    required this.onToggle,
    required this.onBack,
    required this.onForward,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final total = value.duration.inMilliseconds.toDouble();
    final pos = value.position.inMilliseconds.clamp(0, value.duration.inMilliseconds).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: const Color(0xFFFF5252),
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
            ),
            child: Slider(value: total > 0 ? pos : 0, max: total > 0 ? total : 1, onChanged: onSeek),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(position, style: const TextStyle(color: Colors.white70)),
                Text(duration, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundIcon(icon: Icons.replay_10_rounded, onTap: onBack, tooltip: 'Mundur 10 detik'),
              const SizedBox(width: 20),
              _RoundIcon(
                icon: value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                onTap: onToggle,
                big: true,
                tooltip: value.isPlaying ? 'Jeda' : 'Putar',
              ),
              const SizedBox(width: 20),
              _RoundIcon(icon: Icons.forward_10_rounded, onTap: onForward, tooltip: 'Maju 10 detik'),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool big;
  final String tooltip;

  const _RoundIcon({required this.icon, required this.onTap, required this.tooltip, this.big = false});

  @override
  Widget build(BuildContext context) {
    final size = big ? 76.0 : 56.0;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: big ? const Color(0xFFE53935) : Colors.white12,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: big ? 44 : 30),
          ),
        ),
      ),
    );
  }
}
