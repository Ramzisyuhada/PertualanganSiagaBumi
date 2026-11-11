import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/features/quiz/quiz_screen.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/kid_ui.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';
import 'package:petualangansiagabumi/data/models/DecisionQuestion.dart';

import '../result/game_over_screen.dart';

class DecisionScreen extends ConsumerStatefulWidget {
  const DecisionScreen({super.key});

  @override
  ConsumerState<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends ConsumerState<DecisionScreen> {
  int sectionIndex = 0;
  int questionIndex = 0;

  int? selectedIndex;
  bool isLocked = false;
  bool showXp = false;

  bool get answered => selectedIndex != null;

  Future<void> playSound(SoundEffect effect) => ref.read(audioControllerProvider).playEffect(effect);

  int get totalQuestions => decisionData.fold(0, (sum, s) => sum + s.questions.length);

  int get currentQuestionNumber {
    int count = 0;
    for (int i = 0; i < sectionIndex; i++) {
      count += decisionData[i].questions.length;
    }
    return count + questionIndex + 1;
  }

  Future<void> _choose(int i, DecisionQuestion question) async {
    if (answered || isLocked) return;
    isLocked = true;
    unawaited(ref.read(audioControllerProvider).stopNarration());

    final correct = i == question.correctIndex;
    setState(() {
      selectedIndex = i;
      showXp = correct;
    });

    if (correct) {
      unawaited(playSound(SoundEffect.correct));
      ref.read(gameProvider.notifier).correctAnswer();
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => showXp = false);
      });
    } else {
      unawaited(playSound(SoundEffect.wrong));
      ref.read(gameProvider.notifier).wrongAnswer();
      if (ref.read(gameProvider).hearts <= 0) {
        await ref.read(audioControllerProvider).stopNarration();
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GameOverScreen()));
        return;
      }
    }
    isLocked = false;
  }

  void nextStep() {
    final section = decisionData[sectionIndex];
    if (questionIndex < section.questions.length - 1) {
      setState(() {
        questionIndex++;
        selectedIndex = null;
      });
    } else if (sectionIndex < decisionData.length - 1) {
      setState(() {
        sectionIndex++;
        questionIndex = 0;
        selectedIndex = null;
      });
    } else {
      ref.read(gameProvider.notifier).completeLevel(4);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const QuizScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final section = decisionData[sectionIndex];
    final question = section.questions[questionIndex];
    final isLast = currentQuestionNumber == totalQuestions;
    final wasCorrect = selectedIndex == question.correctIndex;

    return PosScaffold(
      title: 'Pos 4 · Ambil Keputusan',
      subtitle: section.title,
      color: PosColors.pos4,
      hearts: game.hearts,
      xp: game.xp,
      progress: currentQuestionNumber / totalQuestions,
      progressLabel: 'Skenario $currentQuestionNumber dari $totalQuestions',
      overlays: [if (showXp) const XpPopup(xp: 10)],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        children: [
          QuestionCard(
            key: ValueKey('q$currentQuestionNumber'),
            text: question.question,
            accent: PosColors.pos4,
            trailing: AudioNarrationButton(
              assetPath: 'assets/sounds/narasi/decision_$currentQuestionNumber.m4a',
              tooltip: 'Dengarkan skenario dan pilihan',
              autoPlay: true,
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < question.options.length; i++)
            AnswerTile(
              index: i,
              text: question.options[i],
              accent: PosColors.pos4,
              state: !answered
                  ? AnswerState.idle
                  : i == question.correctIndex
                      ? AnswerState.correct
                      : i == selectedIndex
                          ? AnswerState.wrong
                          : AnswerState.dimmed,
              onTap: answered ? null : () => _choose(i, question),
            ),
          if (answered)
            FeedbackBanner(
              correct: wasCorrect,
              message: wasCorrect
                  ? 'Hebat! Itu tindakan yang aman.'
                  : 'Belum tepat. Tindakan yang aman ditandai hijau.',
            ),
        ],
      ),
      bottom: KidButton(
        label: !answered
            ? 'Pilih satu tindakan'
            : isLast
                ? 'Lanjut ke Pos 5: Kuis'
                : 'Skenario berikutnya',
        icon: answered ? Icons.arrow_forward_rounded : Icons.touch_app_rounded,
        color: PosColors.pos4,
        onPressed: answered && !isLocked
            ? () {
                unawaited(playSound(SoundEffect.click));
                nextStep();
              }
            : null,
      ),
    );
  }
}
