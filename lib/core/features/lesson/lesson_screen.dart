import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:petualangansiagabumi/core/constants/app_colors.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/lesson_card.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/progress_bar.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';

import 'drag_drop_screen.dart';
import 'ppt_screen.dart';
import 'video_screen.dart';

final List<Map<String, dynamic>> lessons = [
  {
    'title': 'Apa itu Bencana?',
    'icon': Icons.warning_rounded,
    'content': 'Bencana adalah kejadian yang berbahaya bagi manusia dan lingkungan.',
  },
  {
    'title': 'Jenis Bencana',
    'icon': Icons.public_rounded,
    'content': 'Ada beberapa jenis bencana seperti banjir, gempa, dan longsor.',
  },
  {
    'title': 'Mitigasi',
    'icon': Icons.shield_rounded,
    'content': 'Mitigasi adalah cara mengurangi dampak bencana sebelum kejadian terjadi.',
  },
  {
    'title': 'Evakuasi',
    'icon': Icons.directions_run_rounded,
    'content': 'Evakuasi adalah langkah menyelamatkan diri menuju tempat aman.',
  },
];

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  String? animatingCard;
  bool showXp = false;
  int xpValue = 0;

  final AudioPlayer player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    player.setAsset('assets/sounds/click.mp3');
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> playSound() async {
    try {
      player.stop();
      await player.seek(Duration.zero);
      player.play();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final progress = (game.openedCards.length / lessons.length).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF4FBEA),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFE7F8D5),
                    Color(0xFFF7FCEB),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                      Expanded(
                        child: ProgressBar(progress: progress),
                      ),
                      const SizedBox(width: 12),
                      _badge(
                        icon: Icons.favorite,
                        text: '${game.hearts}',
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.96),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppColors.border,
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1458CC02),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppColors.primaryDark,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'UNIT 1',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Belajar dasar siaga bencana',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _badge(
                              icon: Icons.bolt,
                              text: '${game.xp} XP',
                              color: AppColors.secondaryDark,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Selesaikan semua kartu materi, lalu lanjut ke tantangan berikutnya.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                color: AppColors.secondaryDark,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${game.openedCards.length}/${lessons.length} misi selesai',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 8),
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final item = lessons[index];
                    final title = item['title'].toString();
                    final opened = game.openedCards.contains(title);

                    return KeyedSubtree(
                      key: ValueKey(title),
                      child: LessonCard(
                        title: title,
                        icon: item['icon'] as IconData,
                        opened: opened,
                        isAnimating: animatingCard == title,
                        onTap: () async {
                          if (animatingCard != null) return;

                          await playSound();

                          if (opened) {
                            _showDetail(context, item);
                            return;
                          }

                          setState(() {
                            animatingCard = title;
                            showXp = true;
                            xpValue = 5;
                          });

                          ref.read(gameProvider.notifier).openCard(title);

                          Future.delayed(const Duration(milliseconds: 700), () {
                            if (!mounted) return;

                            setState(() {
                              showXp = false;
                              animatingCard = null;
                            });

                            _showDetail(context, item);
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _menuButton(
                        color1: AppColors.accent,
                        color2: AppColors.accentDark,
                        icon: Icons.slideshow_rounded,
                        label: 'Ringkasan',
                        onTap: () async {
                          await playSound();
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PPTScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _menuButton(
                        color1: const Color(0xFFFF8F45),
                        color2: const Color(0xFFFF6B3D),
                        icon: Icons.play_circle_fill_rounded,
                        label: 'Video',
                        onTap: () async {
                          await playSound();
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const VideoScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: game.openedCards.length == lessons.length
                          ? () async {
                              await playSound();
                              ref.read(gameProvider.notifier).unlockNextLevel();
                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DragDropScreen(),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.play_arrow_rounded, size: 28),
                      label: Text(
                        game.openedCards.length == lessons.length
                            ? 'Lanjut ke POS 2'
                            : 'Selesaikan semua kartu dulu',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showXp) XpPopup(xp: xpValue),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, Map item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 6,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Text(
                  item['title'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item['content'],
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _badge({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuButton({
    required Color color1,
    required Color color2,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              top: 7,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color2,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
            Container(
              height: 78,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color1, color2],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ).animate().scale(duration: 150.ms).fadeIn(),
      ),
    );
  }
}
