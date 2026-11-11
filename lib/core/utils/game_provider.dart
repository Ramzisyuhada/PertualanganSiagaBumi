import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/utils/providers.dart';

class GameState {
  final int hearts;
  final int xp;
  final int level;
  final Set<String> openedCards;

  GameState({
    required this.hearts,
    required this.xp,
    required this.level,
    required this.openedCards,
  });

  GameState copyWith({
    int? hearts,
    int? xp,
    int? level,
    Set<String>? openedCards,
  }) {
    return GameState(
      hearts: hearts ?? this.hearts,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      openedCards: openedCards ?? this.openedCards,
    );
  }
}

class GameNotifier extends StateNotifier<GameState> {
  GameNotifier(this.ref) : super(_loadInitialState(ref));

  final Ref ref;

  static const String _heartsKey = 'game_hearts';
  static const String _xpKey = 'game_xp';
  static const String _levelKey = 'game_level';
  static const String _openedCardsKey = 'game_opened_cards';

  static GameState _loadInitialState(Ref ref) {
    final prefs = ref.read(sharedPreferencesProvider);

    return GameState(
      hearts: prefs.getInt(_heartsKey) ?? 3,
      xp: prefs.getInt(_xpKey) ?? 0,
      level: prefs.getInt(_levelKey) ?? 1,
      openedCards: (prefs.getStringList(_openedCardsKey) ?? <String>[]).toSet(),
    );
  }

  void _persistState() {
    final prefs = ref.read(sharedPreferencesProvider);

    unawaited(prefs.setInt(_heartsKey, state.hearts));
    unawaited(prefs.setInt(_xpKey, state.xp));
    unawaited(prefs.setInt(_levelKey, state.level));
    unawaited(prefs.setStringList(_openedCardsKey, state.openedCards.toList()));
  }

  /// =========================
  /// ❤️ GAME OVER CHECK
  /// =========================
  bool isGameOver() {
    return state.hearts <= 0;
  }

  /// =========================
  /// 🔄 RESET TOTAL (jarang dipakai)
  /// =========================
  void resetGame() {
    state = GameState(
      hearts: 3,
      xp: 0,
      level: 1,
      openedCards: {},
    );
    _persistState();
  }

  /// =========================
  /// 💀 GAME OVER (TAPI SIMPAN PROGRESS)
  /// =========================
  void gameOverButKeepProgress() {
    state = state.copyWith(
      hearts: 3, // reset nyawa saja
    );
    _persistState();
  }

  /// =========================
  /// 🔓 UNLOCK NEXT LEVEL
  /// =========================
  void unlockNextLevel() {
    if (state.level < 5) { // 🔥 batas max level (POS 5)
      state = state.copyWith(
        level: state.level + 1,
      );

      _persistState();
    }
  }

  /// =========================
  /// ✅ POS SELESAI
  /// Membuka pos berikutnya tanpa melompati tahap. Memainkan ulang
  /// pos lama tidak menaikkan tahap lagi.
  /// =========================
  void completeLevel(int pos) {
    final target = (pos + 1).clamp(1, 5);
    if (target > state.level) {
      state = state.copyWith(level: target);
      _persistState();
    }
  }

  /// =========================
  /// 📚 OPEN LESSON CARD
  /// =========================
  void openCard(String title) {
    if (state.openedCards.contains(title)) return;

    final newSet = {...state.openedCards, title};

    state = state.copyWith(
      openedCards: newSet,
      xp: state.xp + 5,
    );
    _persistState();
  }

  /// =========================
  /// ✅ JAWABAN BENAR
  /// =========================
  void correctAnswer() {
    state = state.copyWith(
      xp: state.xp + 10,
    );
    _persistState();
  }

  /// =========================
  /// ❌ JAWABAN SALAH
  /// =========================
  void wrongAnswer() {
    state = state.copyWith(
      hearts: state.hearts - 1,
    );
    _persistState();
  }

  /// =========================
  /// 📌 CHECK CARD
  /// =========================
  bool isCardOpened(String title) {
    return state.openedCards.contains(title);
  }

  bool isAllOpened(int total) {
    return state.openedCards.length >= total;
  }
}

/// =========================
/// PROVIDER
/// =========================
final gameProvider =
    StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier(ref);
});