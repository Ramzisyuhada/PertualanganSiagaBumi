import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';

/// Tombol untuk memainkan rekaman narasi dari asset.
///
/// Simpan rekaman narasi pada path yang diberikan [assetPath]. Bila rekaman belum
/// tersedia, pengguna mendapat pesan yang ramah alih-alih aplikasi berhenti.
class AudioNarrationButton extends ConsumerStatefulWidget {
  const AudioNarrationButton({
    super.key,
    required this.assetPath,
    this.tooltip = 'Dengarkan',
    this.autoPlay = false,
    this.stopOnDispose = true,
  });

  final String assetPath;
  final String tooltip;
  final bool autoPlay;
  final bool stopOnDispose;

  @override
  ConsumerState<AudioNarrationButton> createState() => _AudioNarrationButtonState();
}

class _AudioNarrationButtonState extends ConsumerState<AudioNarrationButton> {
  @override
  void initState() {
    super.initState();

    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _play();
      });
    }
  }

  @override
  void didUpdateWidget(covariant AudioNarrationButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.autoPlay && oldWidget.assetPath != widget.assetPath) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _play();
      });
    }
  }

  @override
  void dispose() {
    if (widget.stopOnDispose) {
      ref
          .read(audioControllerProvider)
          .stopNarrationIfCurrent(widget.assetPath);
    }

    super.dispose();
  }

  Future<void> _play() async {
    try {
      await ref.read(audioControllerProvider).toggleNarration(widget.assetPath);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio narasi belum tersedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.watch(audioControllerProvider);
    final isLoading = audio.isNarrationLoading(widget.assetPath);
    final isPlaying = audio.isNarrationPlaying(widget.assetPath);

    return IconButton(
      tooltip: isPlaying ? 'Hentikan audio' : widget.tooltip,
      onPressed: isLoading ? null : _play,
      icon: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              isPlaying ? Icons.stop_circle_rounded : Icons.volume_up_rounded,
            ),
    );
  }
}
