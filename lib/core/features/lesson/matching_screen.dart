import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/features/lesson/decision_screen.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/confetti_widget.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/kid_ui.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';
import 'package:petualangansiagabumi/data/models/matching_model.dart';

import '../result/game_over_screen.dart';

class MatchingScreen extends ConsumerStatefulWidget {
  const MatchingScreen({super.key});

  @override
  ConsumerState<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends ConsumerState<MatchingScreen> {
  late final List<MatchingModel> data;
  late final List<String> rightItems;

  String? selectedLeft;
  String? wrongRight;
  final Map<String, String> matched = {};

  bool showXp = false;
  bool shake = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    data = ref.read(matchingProvider).getData();
    rightItems = data.map((e) => e.right).toList()..shuffle();
  }

  Future<void> _play(SoundEffect e) => ref.read(audioControllerProvider).playEffect(e);

  void selectLeft(String value) {
    if (_busy) return;
    unawaited(ref.read(audioControllerProvider).stopNarration());
    unawaited(_play(SoundEffect.click));
    setState(() {
      selectedLeft = value;
      wrongRight = null;
    });
  }

  Future<void> selectRight(String value) async {
    final left = selectedLeft;
    if (left == null || _busy) {
      if (left == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Pilih dulu bencana di kolom kiri, ya!'),
          ));
      }
      return;
    }
    _busy = true;

    final isCorrect = data.firstWhere((e) => e.left == left).right == value;

    if (isCorrect) {
      unawaited(_play(SoundEffect.correct));
      ref.read(gameProvider.notifier).correctAnswer();
      setState(() {
        matched[left] = value;
        selectedLeft = null;
        showXp = true;
      });
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => showXp = false);
      });

      if (matched.length == data.length) {
        ref.read(gameProvider.notifier).completeLevel(3);
        await Future.delayed(const Duration(milliseconds: 900));
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DecisionScreen()),
        );
        return;
      }
    } else {
      unawaited(_play(SoundEffect.wrong));
      ref.read(gameProvider.notifier).wrongAnswer();
      setState(() {
        shake = true;
        wrongRight = value;
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) setState(() => shake = false);
      });

      if (ref.read(gameProvider).hearts <= 0) {
        await ref.read(audioControllerProvider).stopNarration();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const GameOverScreen()),
        );
        return;
      }
      setState(() => selectedLeft = null);
    }
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);

    return PosScaffold(
      title: 'Pos 3 · Cocokkan Dampak',
      subtitle: 'Ketuk bencana, lalu ketuk dampaknya',
      color: PosColors.pos3,
      hearts: game.hearts,
      xp: game.xp,
      progress: matched.length / data.length,
      progressLabel: '${matched.length} dari ${data.length} pasangan cocok',
      narration: const AudioNarrationButton(
        assetPath: 'assets/sounds/narasi/matching_instruction.m4a',
        tooltip: 'Dengarkan instruksi',
        autoPlay: true,
      ),
      overlays: [
        if (showXp) const XpPopup(xp: 10),
        if (showXp) const ConfettiWidgetCustom(),
      ],
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: shake ? Matrix4.translationValues(8, 0, 0) : Matrix4.identity(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    const _ColumnTitle(text: 'Bencana', icon: Icons.warning_amber_rounded),
                    for (final e in data)
                      MatchCard(
                        key: ValueKey('L-${e.left}'),
                        text: e.left,
                        state: matched.containsKey(e.left)
                            ? MatchState.done
                            : selectedLeft == e.left
                                ? MatchState.selected
                                : MatchState.idle,
                        isLeft: true,
                        onTap: matched.containsKey(e.left) ? null : () => selectLeft(e.left),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    const _ColumnTitle(text: 'Dampak', icon: Icons.house_siding_rounded),
                    for (final r in rightItems)
                      MatchCard(
                        key: ValueKey('R-$r'),
                        text: r,
                        state: matched.containsValue(r)
                            ? MatchState.done
                            : wrongRight == r
                                ? MatchState.wrong
                                : MatchState.idle,
                        isLeft: false,
                        onTap: matched.containsValue(r) ? null : () => selectRight(r),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColumnTitle extends StatelessWidget {
  final String text;
  final IconData icon;

  const _ColumnTitle({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: PosColors.dark(PosColors.pos3)),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontWeight: FontWeight.w900, color: PosColors.dark(PosColors.pos3))),
        ],
      ),
    );
  }
}

enum MatchState { idle, selected, done, wrong }

class MatchCard extends StatelessWidget {
  final String text;
  final MatchState state;
  final bool isLeft;
  final VoidCallback? onTap;

  const MatchCard({
    super.key,
    required this.text,
    required this.state,
    required this.isLeft,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final base = isLeft ? Colors.white : const Color(0xFF7E57C2);
    final (Color bg, Color fg, Color border) = switch (state) {
      MatchState.done => (const Color(0xFF66BB6A), Colors.white, const Color(0xFF43A047)),
      MatchState.selected => (const Color(0xFFFFA726), Colors.white, const Color(0xFFEF6C00)),
      MatchState.wrong => (const Color(0xFFEF5350), Colors.white, const Color(0xFFC62828)),
      MatchState.idle => (base, isLeft ? const Color(0xFF37474F) : Colors.white,
          isLeft ? const Color(0xFFD1C4E9) : const Color(0xFF5E35B1)),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 66),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: state == MatchState.selected ? 3 : 2),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 3))],
          ),
          child: Row(
            children: [
              if (state == MatchState.done)
                const Padding(
                  padding: EdgeInsets.only(right: 4),
                  child: Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                ),
              Expanded(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
