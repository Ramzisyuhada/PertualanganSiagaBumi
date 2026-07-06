import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/confetti_widget.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/game_status_bar.dart';

import '../result/game_over_screen.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int currentIndex = 0;
  int? selectedIndex;
  bool answered = false;
  bool isLocked = false;

  int correctCount = 0;

  bool showXp = false;
  int xpGained = 0;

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
      "options": ["Hujan deras", "Pergerakan lempeng bumi", "Angin kencang", "Banjir"],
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
      "question": "Di bawah ini yang bukan bencana alam adalah.",
      "options": ["Banjir", "Longsor", "Kecelakaan motor", "Gempa bumi"],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_7.m4a"
    },
    {
      "question": "Salah satu penyebab banjir adalah.",
      "options": [
        "Udara dingin",
        "Selokan tersumbat sampah",
        "Salju mencair",
        "Musim kemarau"
      ],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_8.m4a"
    },
    {
      "question": "Ketika banjir terjadi, sebaiknya kita.",
      "options": [
        "Bermain air",
        "Pergi ke tempat yang lebih tinggi",
        "Tidur",
        "Berenang di sungai"
      ],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_9.m4a"
    },
    {
      "question": "Tanah longsor biasanya terjadi di daerah.",
      "options": [
        "Pantai",
        "Perkotaan",
        "Pegunungan atau perbukitan",
        "Sawah"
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
      "question": "Jika banyak pohon ditebang di lereng gunung, risiko ... akan meningkat.",
      "options": ["Banjir laut", "Tanah longsor", "Badai salju", "Tsunami"],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_12.m4a"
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
      "options": ["Air hujan", "Salju", "Abu vulkanik", "Es"],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_14.m4a"
    },
    {
      "question": "Setelah gunung meletus, tanah biasanya menjadi.",
      "options": ["Basah", "Subur", "Merah", "Keras"],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_15.m4a"
    },
    {
      "question": "Salah satu gunung berapi di Indonesia adalah.",
      "options": ["Everest", "Fuji", "Merapi", "Kilimanjaro"],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_16.m4a"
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
      "question": "Sebelum bencana terjadi kita sebaiknya.",
      "options": ["Panik", "Bermain", "Mengetahui jalur evakuasi", "Tidur"],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_19.m4a"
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
      "question": "Saat gempa bumi kita harus.",
      "options": ["Tetap tenang", "Berteriak", "Melompat", "Berlari"],
      "answer": 0,
      "audio": "assets/sounds/narasi/quiz_21.m4a"
    },
    {
      "question": "Ketika terjadi banjir, kita tidak boleh.",
      "options": [
        "Naik ke tempat tinggi",
        "Mengikuti arahan orang tua",
        "Bermain air banjir",
        "Menjauh dari sungai"
      ],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_22.m4a"
    },
    {
      "question": "Jika terjadi tanah longsor kita harus.",
      "options": [
        "Mendekati lereng",
        "Menjauh dari lereng",
        "Bermain tanah",
        "Memanjat tebing"
      ],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_23.m4a"
    },
    {
      "question": "Ketika gunung meletus kita harus menggunakan.",
      "options": ["Topi", "Masker", "Jas", "Sarung tangan"],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_24.m4a"
    },
    {
      "question": "Saat gunung meletus kita harus.",
      "options": [
        "Bermain abu",
        "Mendekati gunung",
        "Mengikuti arahan evakuasi",
        "Berlari ke gunung"
      ],
      "answer": 2,
      "audio": "assets/sounds/narasi/quiz_25.m4a"
    },
    {
      "question": "Kita tidak boleh panik saat bencana agar.",
      "options": [
        "Bisa bermain",
        "Bisa berpikir tenang",
        "Bisa berteriak",
        "Bisa tertawa"
      ],
      "answer": 1,
      "audio": "assets/sounds/narasi/quiz_26.m4a"
    },
    {
      "question": "Bencana alam dapat merusak.",
      "options": ["Rumah dan jalan", "Udara saja", "Langit saja", "Awan"],
      "answer": 0,
      "audio": "assets/sounds/narasi/quiz_27.m4a"
    },
    {
      "question": "Menjaga lingkungan dapat membantu mencegah.",
      "options": ["Banjir", "Gempa bumi", "Gunung meletus", "Angin"],
      "answer": 0,
      "audio": "assets/sounds/narasi/quiz_28.m4a"
    },
    {
      "question": "Indonesia berada di wilayah.",
      "options": ["Ring of Fire", "Gurun", "Kutub", "Savana"],
      "answer": 0,
      "audio": "assets/sounds/narasi/quiz_29.m4a"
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

  @override
  void initState() {
    super.initState();
    questions.shuffle(Random());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _playCurrentQuestionNarration();
    });
  }

  @override
  void dispose() {
    ref.read(audioControllerProvider).stopNarration();
    super.dispose();
  }

  Future<void> _playNarration(String assetPath) async {
    try {
      await ref.read(audioControllerProvider).playNarration(assetPath);
    } catch (e) {
      debugPrint("NARRATION AUDIO ERROR: $e");
    }
  }

  Future<void> _playEffect(SoundEffect effect) {
    return ref.read(audioControllerProvider).playEffect(effect);
  }

  Future<void> _playCurrentQuestionNarration() async {
    if (!mounted) return;
    await _playNarration(questions[currentIndex]["audio"] as String);
  }

  double get scorePercent => (correctCount / questions.length) * 100;

  Future<void> selectAnswer(int index) async {
    if (answered || isLocked) return;

    setState(() => isLocked = true);

    await ref.read(audioControllerProvider).stopNarration();
    await _playEffect(SoundEffect.click);

    if (!mounted) return;

    setState(() {
      selectedIndex = index;
      answered = true;
    });

    final correctIndex = questions[currentIndex]["answer"] as int;
    final isCorrect = index == correctIndex;

    if (isCorrect) {
      correctCount++;
      await _playEffect(SoundEffect.correct);

      ref.read(gameProvider.notifier).correctAnswer();

      if (!mounted) return;

      setState(() {
        showXp = true;
        xpGained = 15;
      });
    } else {
      await _playEffect(SoundEffect.wrong);

      ref.read(gameProvider.notifier).wrongAnswer();

      final game = ref.read(gameProvider);
      if (game.hearts <= 0) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const GameOverScreen()),
        );
        return;
      }
    }

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => showXp = false);
    });

    Future.delayed(const Duration(milliseconds: 900), () async {
      if (!mounted) return;

      if (currentIndex < questions.length - 1) {
        setState(() {
          currentIndex++;
          selectedIndex = null;
          answered = false;
        });
        await _playCurrentQuestionNarration();
      } else {
        await finishQuiz();
      }

      if (!mounted) return;
      setState(() => isLocked = false);
    });
  }

  Future<void> finishQuiz() async {
    final score = scorePercent;

    if (score >= 75) {
      await _playEffect(SoundEffect.correct);
      ref.read(gameProvider.notifier).unlockNextLevel();

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        builder: (_) => _successDialog(score),
      );

      await _playNarration('assets/sounds/narasi/quiz_passed.m4a');
    } else {
      await _playEffect(SoundEffect.wrong);

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        builder: (_) => _retryDialog(score),
      );

      await _playNarration('assets/sounds/narasi/quiz_retry.m4a');
    }
  }

  Widget _successDialog(double score) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Kamu berhasil!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              _narrationButton(
                assetPath: 'assets/sounds/narasi/quiz_passed.m4a',
                tooltip: 'Dengarkan hasil',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text("Skor akhir: ${score.toStringAsFixed(0)}%"),
          Text("$correctCount dari ${questions.length} jawaban benar"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await ref.read(audioControllerProvider).stopNarration();
              if (!mounted) return;
              Navigator.pop(context);
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text("Kembali"),
          )
        ],
      ),
    );
  }

  Widget _retryDialog(double score) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Belum berhasil",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              _narrationButton(
                assetPath: 'assets/sounds/narasi/quiz_retry.m4a',
                tooltip: 'Dengarkan pesan semangat',
              ),
            ],
          ),
          Text("Skor saat ini: ${score.toStringAsFixed(0)}%"),
          Text("$correctCount dari ${questions.length} jawaban benar"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await ref.read(audioControllerProvider).stopNarration();
              if (!mounted) return;
              Navigator.pop(context);

              setState(() {
                currentIndex = 0;
                selectedIndex = null;
                answered = false;
                correctCount = 0;
                questions.shuffle(Random());
              });

              await _playCurrentQuestionNarration();
            },
            child: const Text("Ulangi"),
          )
        ],
      ),
    );
  }

  Widget _narrationButton({
    required String assetPath,
    required String tooltip,
  }) {
    final audio = ref.watch(audioControllerProvider);
    final isLoading = audio.isNarrationLoading(assetPath);
    final isPlaying = audio.isNarrationPlaying(assetPath);

    return IconButton(
      tooltip: isPlaying ? 'Hentikan audio' : tooltip,
      onPressed: isLoading
          ? null
          : () async {
              try {
                await ref.read(audioControllerProvider).toggleNarration(assetPath);
              } catch (e) {
                debugPrint("Audio narasi gagal diputar: $e");
              }
            },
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

  Widget _buildOption({
    required int index,
    required String text,
    required bool isSelected,
    required bool isCorrect,
  }) {
    Color borderColor = Colors.grey.shade300;
    Color bgColor = Colors.white;

    if (answered) {
      if (isCorrect) {
        borderColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.12);
      } else if (isSelected) {
        borderColor = Colors.red;
        bgColor = Colors.red.withOpacity(0.12);
      }
    } else if (isSelected) {
      borderColor = const Color(0xFF4C6FFF);
      bgColor = const Color(0xFF4C6FFF).withOpacity(0.10);
    }

    return InkWell(
      onTap: answered || isLocked ? null : () => selectAnswer(index),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.4),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: borderColor,
              child: Text(
                String.fromCharCode(65 + index),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            if (answered)
              Icon(
                isCorrect
                    ? Icons.check_circle_rounded
                    : isSelected
                        ? Icons.cancel_rounded
                        : Icons.circle_outlined,
                color: isCorrect ? Colors.green : isSelected ? Colors.red : Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final question = questions[currentIndex];
    final options = List<String>.from(question["options"] as List);
    final progress = (currentIndex + 1) / questions.length;
    final correctIndex = question["answer"] as int;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(title: const Text("Uji Kesiapsiagaan")),
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GameStatusBar(hearts: game.hearts, xp: game.xp),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress),
                    const SizedBox(height: 6),
                    Text(
                      "Soal ${currentIndex + 1} dari ${questions.length} · Skor ${scorePercent.toStringAsFixed(0)}%",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFF1F5FF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          question["question"] as String,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _narrationButton(
                        assetPath: question["audio"] as String,
                        tooltip: 'Dengarkan soal dan pilihan jawaban',
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: options.length,
                  itemBuilder: (_, index) {
                    final isSelected = selectedIndex == index;
                    final isCorrect = correctIndex == index;
                    return _buildOption(
                      index: index,
                      text: options[index],
                      isSelected: isSelected,
                      isCorrect: isCorrect,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: answered
                        ? () async {
                            if (!mounted) return;

                            if (currentIndex < questions.length - 1) {
                              setState(() {
                                currentIndex++;
                                selectedIndex = null;
                                answered = false;
                              });
                              await _playCurrentQuestionNarration();
                            } else {
                              await finishQuiz();
                            }
                          }
                        : null,
                    child: Text(
                      currentIndex == questions.length - 1
                          ? "Selesai"
                          : "Lanjut",
                    ),
                  ),
                ),
              ),
            ],
          ),
          
        ],
      ),
    );
  }
}