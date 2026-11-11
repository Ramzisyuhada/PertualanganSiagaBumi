import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/kid_ui.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';

import '../result/certificate_screen.dart';
import '../result/game_over_screen.dart';

const String _retryAudio = 'assets/sounds/narasi/quiz_retry.m4a';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int currentIndex = 0;
  int? selectedIndex;
  bool isLocked = false;
  bool _finishing = false;
  int correctCount = 0;
  bool showXp = false;

  bool get answered => selectedIndex != null;

  final List<Map<String, dynamic>> questions = [
  {
    "question": "Peristiwa alam yang dapat merusak lingkungan dan kehidupan manusia disebut.",
    "options": ["Cuaca", "Bencana alam", "Musim", "Iklim"],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_1.m4a"
  },
  {
    "question": "Salah satu contoh bencana alam yang sering terjadi di Indonesia adalah.",
    "options": ["Kapal tenggelam", "Badai salju", "Gempa bumi", "Tornado"],
    "answer": 2,
    "audio": "assets/sounds/narasi/quiz_2.m4a"
  },
  {
    "question": "Indonesia sering mengalami gempa karena berada di wilayah.",
    "options": ["Khatulistiwa", "Ring of Fire", "Gurun pasir", "Kutub"],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_3.m4a"
  },
  {
    "question": "Gempa bumi terjadi karena.",
    "options": [
      "Hujan deras",
      "Pergerakan lempeng bumi",
      "Angin kencang",
      "Banjir"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_4.m4a"
  },
  {
    "question": "Salah satu tanda yang kita rasakan saat gempa bumi adalah.",
    "options": [
      "Matahari menjadi redup",
      "Lantai terasa bergetar",
      "Langit menjadi gelap",
      "Angin berhenti"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_5.m4a"
  },
  {
    "question": "Banjir adalah peristiwa ketika.",
    "options": [
      "Tanah runtuh",
      "Air meluap dan menutupi daratan",
      "Gunung meletus",
      "Bumi bergetar"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_6.m4a"
  },
  {
    "question": "Salah satu penyebab banjir adalah.",
    "options": [
      "Udara dingin",
      "Selokan tersumbat sampah",
      "Musim kemarau",
      "Angin kencang"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_8.m4a"
  },
  {
    "question": "Tanah longsor biasanya terjadi di daerah.",
    "options": [
      "Pantai",
      "Perkotaan",
      "Pegunungan atau perbukitan",
      "Laut"
    ],
    "answer": 2,
    "audio": "assets/sounds/narasi/quiz_10.m4a"
  },
  {
    "question": "Tanah longsor terjadi karena.",
    "options": [
      "Tanah bergerak dari tempat tinggi ke tempat rendah",
      "Air laut naik",
      "Hujan salju",
      "Matahari terlalu panas"
    ],
    "answer": 0,
    "audio": "assets/sounds/narasi/quiz_11.m4a"
  },
  {
    "question": "Gunung meletus terjadi ketika.",
    "options": [
      "Air keluar dari tanah",
      "Magma keluar dari gunung berapi",
      "Angin sangat kencang",
      "Laut bergelombang"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_13.m4a"
  },
  {
    "question": "Yang keluar saat gunung meletus adalah.",
    "options": [
      "Air hujan",
      "Salju",
      "Abu vulkanik",
      "Es"
    ],
    "answer": 2,
    "audio": "assets/sounds/narasi/quiz_14.m4a"
  },
  {
    "question": "Usaha untuk mengurangi risiko bencana disebut.",
    "options": [
      "Mitigasi bencana",
      "Evakuasi",
      "Pertolongan",
      "Penyelamatan"
    ],
    "answer": 0,
    "audio": "assets/sounds/narasi/quiz_17.m4a"
  },
  {
    "question": "Salah satu contoh mitigasi bencana adalah.",
    "options": [
      "Bermain di sungai",
      "Mengikuti latihan evakuasi",
      "Membuang sampah sembarangan",
      "Berlari tanpa arah"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_18.m4a"
  },
  {
    "question": "Saat gempa bumi terjadi, kita sebaiknya.",
    "options": [
      "Berlari panik",
      "Bersembunyi di bawah meja yang kuat",
      "Bermain",
      "Keluar jendela"
    ],
    "answer": 1,
    "audio": "assets/sounds/narasi/quiz_20.m4a"
  },
  {
    "question": "Sikap yang benar saat bencana adalah.",
    "options": [
      "Panik",
      "Takut",
      "Tenang dan mengikuti arahan orang dewasa",
      "Bermain"
    ],
    "answer": 2,
    "audio": "assets/sounds/narasi/quiz_30.m4a"
  },
];


  late final AppAudioController _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioControllerProvider);
    questions.shuffle(Random());
  }

  @override
  void dispose() {
    // Hanya hentikan narasi milik kuis, supaya narasi Sertifikat
    // (halaman berikutnya) tidak ikut terpotong.
    for (final q in questions) {
      unawaited(_audio.stopNarrationIfCurrent(q['audio'] as String));
    }
    unawaited(_audio.stopNarrationIfCurrent(_retryAudio));
    super.dispose();
  }

  Future<void> _playEffect(SoundEffect effect) => _audio.playEffect(effect);

  double get scorePercent => (correctCount / questions.length) * 100;

  Future<void> selectAnswer(int index) async {
    if (answered || isLocked) return;
    isLocked = true;
    unawaited(_audio.stopNarration());

    final isCorrect = index == questions[currentIndex]['answer'] as int;
    setState(() {
      selectedIndex = index;
      if (isCorrect) {
        correctCount++;
        showXp = true;
      }
    });

    if (isCorrect) {
      unawaited(_playEffect(SoundEffect.correct));
      ref.read(gameProvider.notifier).correctAnswer();
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => showXp = false);
      });
    } else {
      unawaited(_playEffect(SoundEffect.wrong));
      ref.read(gameProvider.notifier).wrongAnswer();
      if (ref.read(gameProvider).hearts <= 0) {
        await _audio.stopNarration();
        ref.read(gameProvider.notifier).gameOverButKeepProgress();
        if (!mounted) return;
        setState(() {
          selectedIndex = null;
          isLocked = false;
        });
        Navigator.push(context, MaterialPageRoute(builder: (_) => const GameOverScreen()));
        return;
      }
    }
    if (mounted) setState(() => isLocked = false);
  }

  Future<void> _next() async {
    if (!answered || isLocked) return;
    unawaited(_playEffect(SoundEffect.click));
    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedIndex = null;
      });
    } else {
      await finishQuiz();
    }
  }

  Future<void> finishQuiz() async {
    if (_finishing) return;
    _finishing = true;
    final score = scorePercent;

    if (score >= 75) {
      unawaited(_playEffect(SoundEffect.correct));
      ref.read(gameProvider.notifier).completeLevel(5);
      await _audio.stopNarration();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CertificateScreen()));
      return;
    }

    unawaited(_playEffect(SoundEffect.wrong));
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _RetryDialog(
        score: score,
        correct: correctCount,
        total: questions.length,
        onRetry: () async {
          await _audio.stopNarration();
          if (!dialogContext.mounted) return;
          Navigator.pop(dialogContext);
        },
      ),
    );
    if (!mounted) return;
    setState(() {
      currentIndex = 0;
      selectedIndex = null;
      correctCount = 0;
      questions.shuffle(Random());
      _finishing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final question = questions[currentIndex];
    final options = List<String>.from(question['options'] as List);
    final correctIndex = question['answer'] as int;
    final isLast = currentIndex == questions.length - 1;
    final wasCorrect = selectedIndex == correctIndex;

    return PosScaffold(
      title: 'Pos 5 · Uji Kesiapsiagaan',
      subtitle: 'Jawab benar minimal 75% untuk dapat sertifikat',
      color: PosColors.pos5,
      hearts: game.hearts,
      xp: game.xp,
      progress: (currentIndex + 1) / questions.length,
      progressLabel:
          'Soal ${currentIndex + 1} dari ${questions.length} · Skor ${scorePercent.toStringAsFixed(0)}%',
      overlays: [if (showXp) const XpPopup(xp: 10)],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        children: [
          QuestionCard(
            key: ValueKey(question['audio']),
            text: question['question'] as String,
            accent: PosColors.pos5,
            trailing: AudioNarrationButton(
              assetPath: question['audio'] as String,
              tooltip: 'Dengarkan soal dan pilihan jawaban',
              autoPlay: true,
            ),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < options.length; i++)
            AnswerTile(
              index: i,
              text: options[i],
              accent: PosColors.pos5,
              state: !answered
                  ? AnswerState.idle
                  : i == correctIndex
                      ? AnswerState.correct
                      : i == selectedIndex
                          ? AnswerState.wrong
                          : AnswerState.dimmed,
              onTap: answered || isLocked ? null : () => selectAnswer(i),
            ),
          if (answered)
            FeedbackBanner(
              correct: wasCorrect,
              message: wasCorrect
                  ? 'Benar! Kamu hebat.'
                  : 'Belum tepat. Jawaban yang benar ditandai hijau.',
            ),
        ],
      ),
      bottom: KidButton(
        label: !answered ? 'Pilih satu jawaban' : (isLast ? 'Selesai & lihat hasil' : 'Soal berikutnya'),
        icon: answered
            ? (isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded)
            : Icons.touch_app_rounded,
        color: PosColors.dark(PosColors.pos5),
        onPressed: answered && !isLocked ? _next : null,
      ),
    );
  }
}

class _RetryDialog extends StatelessWidget {
  final double score;
  final int correct;
  final int total;
  final VoidCallback onRetry;

  const _RetryDialog({
    required this.score,
    required this.correct,
    required this.total,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(
              alignment: Alignment.topRight,
              child: AudioNarrationButton(
                assetPath: _retryAudio,
                tooltip: 'Dengarkan pesan semangat',
                autoPlay: true,
              ),
            ),
            const Icon(Icons.sentiment_satisfied_alt_rounded, size: 64, color: Color(0xFFFFA000)),
            const SizedBox(height: 8),
            const Text('Belum berhasil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text(
              'Tidak apa-apa! Ayo coba sekali lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF607D8B)),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    'Skor saat ini: ${score.toStringAsFixed(0)}%',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  Text('$correct dari $total jawaban benar'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            KidButton(
              label: 'Ulangi',
              icon: Icons.replay_rounded,
              color: const Color(0xFFFF8F00),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
