import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Tombol untuk memainkan rekaman narasi dari asset.
///
/// Simpan rekaman MP3 pada path yang diberikan [assetPath]. Bila rekaman belum
/// tersedia, pengguna mendapat pesan yang ramah alih-alih aplikasi berhenti.
class AudioNarrationButton extends StatefulWidget {
  const AudioNarrationButton({
    super.key,
    required this.assetPath,
    this.tooltip = 'Dengarkan',
  });

  final String assetPath;
  final String tooltip;

  @override
  State<AudioNarrationButton> createState() => _AudioNarrationButtonState();
}

class _AudioNarrationButtonState extends State<AudioNarrationButton> {
  final AudioPlayer _player = AudioPlayer();
  bool _isLoading = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      await _player.stop();
      await _player.setAsset(widget.assetPath);
      await _player.seek(Duration.zero);
      await _player.play();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio narasi belum tersedia.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: widget.tooltip,
      onPressed: _isLoading ? null : _play,
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.volume_up_rounded),
    );
  }
}
