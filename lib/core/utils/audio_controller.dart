import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

enum SoundEffect {
  click('assets/sounds/click.mp3'),
  correct('assets/sounds/correct.mp3'),
  wrong('assets/sounds/wrong.mp3');

  const SoundEffect(this.assetPath);

  final String assetPath;
}

class AppAudioController extends ChangeNotifier {
  final AudioPlayer _effectPlayer = AudioPlayer();
  final AudioPlayer _narrationPlayer = AudioPlayer();
  late final StreamSubscription<PlayerState> _narrationSubscription;

  String? _currentNarrationAsset;
  bool _isNarrationLoading = false;
  bool _isNarrationPlaying = false;
  bool _disposed = false;

  AppAudioController() {
    _narrationSubscription = _narrationPlayer.playerStateStream.listen((state) {
      if (_disposed) return;

      final isDone = state.processingState == ProcessingState.completed;
      final isPlaying = state.playing && !isDone;

      if (_isNarrationPlaying != isPlaying) {
        _isNarrationPlaying = isPlaying;
        _notifyIfAlive();
      }

      if (isDone) {
        _currentNarrationAsset = null;
        _isNarrationLoading = false;
        _isNarrationPlaying = false;
        unawaited(_narrationPlayer.stop());
        _notifyIfAlive();
      }
    });
  }

  void _notifyIfAlive() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  bool isNarrationLoading(String assetPath) {
    return _currentNarrationAsset == assetPath && _isNarrationLoading;
  }

  bool isNarrationPlaying(String assetPath) {
    return _currentNarrationAsset == assetPath && _isNarrationPlaying;
  }

  Future<void> playEffect(SoundEffect effect) async {
    try {
      await _effectPlayer.stop();
      await _effectPlayer.setAsset(effect.assetPath);
      await _effectPlayer.seek(Duration.zero);
      unawaited(_effectPlayer.play());
    } catch (error) {
      debugPrint('Audio effect gagal diputar: $error');
    }
  }

  Future<void> playNarration(String assetPath) async {
    try {
      _currentNarrationAsset = assetPath;
      _isNarrationLoading = true;
      _isNarrationPlaying = false;
      _notifyIfAlive();

      await _narrationPlayer.stop();
      await _narrationPlayer.setAsset(assetPath);
      await _narrationPlayer.seek(Duration.zero);

      _isNarrationLoading = false;
      _notifyIfAlive();

      unawaited(
        _narrationPlayer.play().catchError((error) {
          debugPrint('Audio narasi gagal diputar: $error');
          _currentNarrationAsset = null;
          _isNarrationLoading = false;
          _isNarrationPlaying = false;
          _notifyIfAlive();
        }),
      );
    } catch (error) {
      _currentNarrationAsset = null;
      _isNarrationLoading = false;
      _isNarrationPlaying = false;
      _notifyIfAlive();
      debugPrint('Audio narasi gagal diputar: $error');
      rethrow;
    }
  }

  Future<void> toggleNarration(String assetPath) async {
    if (isNarrationPlaying(assetPath) || isNarrationLoading(assetPath)) {
      await stopNarration();
      return;
    }

    await playNarration(assetPath);
  }

  Future<void> stopNarration() async {
    try {
      await _narrationPlayer.stop();
    } catch (_) {
      // ignore, player bisa saja sudah berhenti / sedang dispose
    }

    _currentNarrationAsset = null;
    _isNarrationLoading = false;
    _isNarrationPlaying = false;
    _notifyIfAlive();
  }

  Future<void> stopNarrationIfCurrent(String assetPath) async {
    if (_currentNarrationAsset == assetPath) {
      await stopNarration();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _narrationSubscription.cancel();
    _effectPlayer.dispose();
    _narrationPlayer.dispose();
    super.dispose();
  }
}