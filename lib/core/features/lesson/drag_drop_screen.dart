import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/confetti_widget.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/kid_ui.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';
import 'package:petualangansiagabumi/data/models/drag_drop_model.dart';

import '../result/game_over_screen.dart';
import 'matching_screen.dart';

class _Target {
  final String name;
  final IconData icon;
  final Color color;

  const _Target(this.name, this.icon, this.color);
}

const _targets = [
  _Target('Banjir', Icons.water_rounded, Color(0xFF29B6F6)),
  _Target('Longsor', Icons.landslide_rounded, Color(0xFF8D6E63)),
  _Target('Gempa', Icons.vibration_rounded, Color(0xFFFF7043)),
];

class DragDropScreen extends ConsumerStatefulWidget {
  const DragDropScreen({super.key});

  @override
  ConsumerState<DragDropScreen> createState() => _DragDropScreenState();
}

class _DragDropScreenState extends ConsumerState<DragDropScreen> {
  int currentIndex = 0;
  int part = 1;

  late List<DragDropModel> questions;

  final Map<String, String> userAnswers = {};
  final Map<String, bool> correctnessMap = {};

  bool showXp = false;
  int xpGained = 0;
  bool shake = false;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    questions = ref.read(dragDropProvider).getQuestionsByPart(part);
  }

  Future<void> playSound(SoundEffect effect) {
    return ref.read(audioControllerProvider).playEffect(effect);
  }

  Future<void> nextStep() async {
    if (!mounted) return;
    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        userAnswers.clear();
        correctnessMap.clear();
      });
    } else if (part < 2) {
      unawaited(playSound(SoundEffect.correct));
      setState(() {
        part++;
        currentIndex = 0;
        questions = ref.read(dragDropProvider).getQuestionsByPart(part);
        userAnswers.clear();
        correctnessMap.clear();
        showXp = true;
        xpGained = 50;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Hebat! Bagian $part dimulai. Yuk lanjutkan!'),
        ),
      );
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) setState(() => showXp = false);
      });
    } else {
      ref.read(gameProvider.notifier).completeLevel(2);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MatchingScreen()),
      );
    }
    _advancing = false;
  }

  Future<void> checkAnswer(String option, String target) async {
    if (_advancing) return;
    final question = questions[currentIndex];
    final isCorrect = question.answers[option] == target;

    // Kotak yang sudah benar tidak boleh ditimpa kartu lain.
    if (correctnessMap[target] == true) return;

    setState(() {
      userAnswers.removeWhere((_, t) => t == target);
      userAnswers[option] = target;
      correctnessMap[target] = isCorrect;
    });

    if (isCorrect) {
      unawaited(playSound(SoundEffect.correct));
      ref.read(gameProvider.notifier).correctAnswer();
      setState(() {
        showXp = true;
        xpGained = 10;
      });
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) setState(() => showXp = false);
      });
    } else {
      unawaited(playSound(SoundEffect.wrong));
      ref.read(gameProvider.notifier).wrongAnswer();
      setState(() => shake = true);
      Future.delayed(const Duration(milliseconds: 400), () {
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
    }

    final allCorrect =
        correctnessMap.values.where((v) => v).length == question.options.length;
    if (allCorrect) {
      _advancing = true;
      Future.delayed(const Duration(milliseconds: 900), nextStep);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentIndex];
    final game = ref.watch(gameProvider);

    return PosScaffold(
      title: 'Pos 2 · Pilah Ancaman',
      subtitle: part == 1 ? 'Bagian 1: penyebab bencana' : 'Bagian 2: dampak bencana',
      color: PosColors.pos2,
      hearts: game.hearts,
      xp: game.xp,
      progress: ((part - 1) * questions.length + currentIndex + 1) / (questions.length * 2),
      progressLabel: 'Bagian $part · Soal ${currentIndex + 1} dari ${questions.length}',
      narration: const AudioNarrationButton(
        assetPath: 'assets/sounds/narasi/drag_instruction.m4a',
        tooltip: 'Dengarkan instruksi',
        autoPlay: true,
      ),
      overlays: [
        if (showXp) XpPopup(xp: xpGained),
        if (showXp) const ConfettiWidgetCustom(),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          children: [
            QuestionCard(text: question.question, accent: PosColors.pos2),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.touch_app_rounded, color: Color(0xFF00897B)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tekan, tahan, lalu seret kartu ke kotak yang tepat.',
                    style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF00695C)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: question.options.map<Widget>((option) {
                final placedTarget = userAnswers[option];
                final placed = placedTarget != null;
                final isWrong = placed && correctnessMap[placedTarget] == false;

                if (placed && !isWrong) {
                  return _DragChip(text: option, state: _ChipState.done);
                }
                return Draggable<String>(
                  data: option,
                  onDragStarted: () {
                    unawaited(playSound(SoundEffect.click));
                    if (userAnswers.containsKey(option)) {
                      final oldTarget = userAnswers[option];
                      setState(() {
                        userAnswers.remove(option);
                        correctnessMap.remove(oldTarget);
                      });
                    }
                  },
                  feedback: Material(
                    color: Colors.transparent,
                    child: Transform.scale(scale: 1.08, child: _DragChip(text: option, state: _ChipState.dragging)),
                  ),
                  childWhenDragging: Opacity(opacity: 0.3, child: _DragChip(text: option, state: _ChipState.idle)),
                  child: _DragChip(text: option, state: isWrong ? _ChipState.wrong : _ChipState.idle),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            for (final target in _targets) ...[
              _buildTarget(target),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTarget(_Target target) {
    final placedOption = userAnswers.entries
        .where((e) => e.value == target.name)
        .map((e) => e.key)
        .firstOrNull;
    final isCorrect = correctnessMap[target.name];

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => correctnessMap[target.name] != true,
      onAcceptWithDetails: (details) => checkAnswer(details.data, target.name),
      builder: (context, candidateData, _) {
        final hovering = candidateData.isNotEmpty;
        Color bg = PosColors.light(target.color);
        Color border = target.color;
        String label = 'Letakkan kartu ${target.name} di sini';
        IconData? status;
        if (placedOption != null && isCorrect == true) {
          bg = const Color(0xFFE8F5E9);
          border = const Color(0xFF43A047);
          label = '${target.name} sudah tepat';
          status = Icons.check_circle_rounded;
        } else if (placedOption != null && isCorrect == false) {
          bg = const Color(0xFFFFEBEE);
          border = const Color(0xFFE53935);
          label = '${target.name} belum tepat, coba lagi';
          status = Icons.cancel_rounded;
        }
        if (hovering) {
          bg = const Color(0xFFFFF8E1);
          border = const Color(0xFFFFA000);
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border, width: hovering ? 4 : 3),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: target.color, borderRadius: BorderRadius.circular(14)),
                child: Icon(target.icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(target.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (status != null) Icon(status, color: border, size: 28),
            ],
          ),
        ).animate(target: shake && isCorrect == false ? 1 : 0).shake(hz: 4);
      },
    );
  }
}

enum _ChipState { idle, dragging, wrong, done }

class _DragChip extends StatelessWidget {
  final String text;
  final _ChipState state;

  const _DragChip({required this.text, required this.state});

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = switch (state) {
      _ChipState.dragging => [const Color(0xFFFFB74D), const Color(0xFFFB8C00)],
      _ChipState.wrong => [const Color(0xFFEF5350), const Color(0xFFE53935)],
      _ChipState.done => [const Color(0xFFBDBDBD), const Color(0xFF9E9E9E)],
      _ChipState.idle => [const Color(0xFF26A69A), const Color(0xFF00897B)],
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(16),
        boxShadow: state == _ChipState.done
            ? null
            : [BoxShadow(color: colors.last.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            state == _ChipState.done ? Icons.check_rounded : Icons.drag_indicator_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
        ],
      ),
    );
  }
}
