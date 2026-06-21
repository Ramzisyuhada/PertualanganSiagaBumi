import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:petualangansiagabumi/core/constants/app_colors.dart';
import 'package:petualangansiagabumi/core/features/lesson/about_screen.dart';
import 'package:petualangansiagabumi/core/features/lesson/decision_screen.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/level_bubble.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/map_path_painter.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/progress_bar.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';

import '../lesson/drag_drop_screen.dart';
import '../lesson/lesson_screen.dart';
import '../lesson/matching_screen.dart';
import '../quiz/quiz_screen.dart';

class LevelModel {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget screen;

  const LevelModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.screen,
  });
}

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  final AudioPlayer clickPlayer = AudioPlayer();
  int selectedTab = 0;
  bool isNavigating = false;

  final List<LevelModel> levels = const [
    LevelModel(
      title: 'POS 1',
      subtitle: 'Belajar dasar',
      icon: Icons.menu_book_rounded,
      screen: LessonScreen(),
    ),
    LevelModel(
      title: 'POS 2',
      subtitle: 'Tarik pasangan',
      icon: Icons.swipe_rounded,
      screen: DragDropScreen(),
    ),
    LevelModel(
      title: 'POS 3',
      subtitle: 'Cocokkan cepat',
      icon: Icons.extension_rounded,
      screen: MatchingScreen(),
    ),
    LevelModel(
      title: 'POS 4',
      subtitle: 'Ambil keputusan',
      icon: Icons.account_tree_rounded,
      screen: DecisionScreen(),
    ),
    LevelModel(
      title: 'POS 5',
      subtitle: 'Kuis akhir',
      icon: Icons.emoji_events_rounded,
      screen: QuizScreen(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    clickPlayer.setAsset('assets/sounds/click.mp3');
  }

  @override
  void dispose() {
    clickPlayer.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> playClick() async {
    try {
      clickPlayer.stop();
      await clickPlayer.seek(Duration.zero);
      clickPlayer.play();
    } catch (_) {}
  }

  void goToScreen(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Offset getPosition(int index, double width) {
    const spacing = 172.0;
    final x = index.isEven ? 86.0 : width - 86;
    final y = index * spacing + 220;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedTab,
        children: [
          _JourneyTab(
            controller: controller,
            levels: levels,
            game: game,
            onAboutTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
            getPosition: getPosition,
            isNavigating: isNavigating,
            onTapLevel: (screen) async {
              if (isNavigating) return;
              isNavigating = true;
              await playClick();
              await Future.delayed(const Duration(milliseconds: 120));
              if (!mounted) return;
              goToScreen(screen);
              isNavigating = false;
            },
          ),
          _SimpleTab(
            title: 'Latihan Harian',
            subtitle: 'Ulangi materi yang sudah kamu buka untuk jaga streak belajarmu.',
            cardTitle: 'Latihan cepat 5 menit',
            cardBody: 'Review POS 1 dan jawab ulang pertanyaan penting tentang siaga bencana.',
            accentColor: AppColors.accent,
            icon: Icons.flash_on_rounded,
          ),
          _SimpleTab(
            title: 'Misi',
            subtitle: 'Kumpulkan hadiah kecil setiap kali kamu menyelesaikan target belajar.',
            cardTitle: 'Selesaikan 1 POS hari ini',
            cardBody: 'Hadiah: 20 XP bonus dan progres streak tetap aman.',
            accentColor: AppColors.secondaryDark,
            icon: Icons.task_alt_rounded,
          ),
          _SimpleTab(
            title: 'Papan Skor',
            subtitle: 'Beri nuansa kompetitif seperti Duolingo dengan liga dan total XP mingguan.',
            cardTitle: 'Liga Petualang',
            cardBody: 'XP minggu ini: ${game.xp}. Naikkan lagi agar masuk 3 besar.',
            accentColor: const Color(0xFFFF8F45),
            icon: Icons.emoji_events_rounded,
          ),
          _SimpleTab(
            title: 'Profil',
            subtitle: 'Ringkasan progres belajarmu ada di sini.',
            cardTitle: 'Akun Siaga Bumi',
            cardBody: 'Level saat ini ${game.level} dengan ${game.hearts} hati dan ${game.xp} XP.',
            accentColor: AppColors.primaryDark,
            icon: Icons.person_rounded,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (value) {
          setState(() {
            selectedTab = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded),
            label: 'Belajar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Latihan',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_outlined),
            selectedIcon: Icon(Icons.task_rounded),
            label: 'Misi',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Liga',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _TopJourneyCard extends StatelessWidget {
  final int hearts;
  final int xp;
  final int level;
  final double progress;
  final VoidCallback onAboutTap;

  const _TopJourneyCard({
    required this.hearts,
    required this.xp,
    required this.level,
    required this.progress,
    required this.onAboutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.border,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A58CC02),
            blurRadius: 24,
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
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Petualangan Siaga Bumi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Belajar sedikit demi sedikit seperti game misi.',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onAboutTap,
                icon: const Icon(Icons.info_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatPill(
                  icon: Icons.favorite,
                  text: '$hearts',
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatPill(
                  icon: Icons.bolt,
                  text: '$xp XP',
                  color: AppColors.secondaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatPill(
                  icon: Icons.stars_rounded,
                  text: 'Lv $level',
                  color: AppColors.accentDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'PROGRES JALUR',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ProgressBar(progress: progress),
        ],
      ),
    );
  }
}

class _JourneyTab extends StatelessWidget {
  final AnimationController controller;
  final List<LevelModel> levels;
  final GameState game;
  final VoidCallback onAboutTap;
  final Offset Function(int, double) getPosition;
  final bool isNavigating;
  final Future<void> Function(Widget screen) onTapLevel;

  const _JourneyTab({
    required this.controller,
    required this.levels,
    required this.game,
    required this.onAboutTap,
    required this.getPosition,
    required this.isNavigating,
    required this.onTapLevel,
  });

  @override
  Widget build(BuildContext context) {
    final currentIndex = (game.level - 1).clamp(0, levels.length - 1);
    final avatarPos = getPosition(
      currentIndex,
      MediaQuery.of(context).size.width,
    );
    final progress = (game.level / levels.length).clamp(0.0, 1.0);

    return SafeArea(
      child: Stack(
        children: [
          const MapBackground(),
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  children: [
                    _TopJourneyCard(
                      hearts: game.hearts,
                      xp: game.xp,
                      level: game.level,
                      progress: progress,
                      onAboutTap: onAboutTap,
                    ),
                    const SizedBox(height: 14),
                    const _DailyGoalCard(),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: MapPathPainter(
                              total: levels.length,
                              animationValue: controller.value,
                            ),
                          ),
                        ),
                        ListView.builder(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 140),
                          itemCount: levels.length,
                          itemBuilder: (context, index) {
                            final level = levels[index];
                            final isLeft = index.isEven;
                            final unlocked = index < game.level;

                            return Padding(
                              padding: EdgeInsets.only(
                                top: index == 0 ? 16 : 62,
                                left: isLeft ? 18 : 0,
                                right: isLeft ? 0 : 18,
                              ),
                              child: Align(
                                alignment: isLeft
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: LevelBubble(
                                  title: level.title,
                                  subtitle: level.subtitle,
                                  icon: level.icon,
                                  unlocked: unlocked,
                                  isCurrent: index == currentIndex,
                                  onTap: () async {
                                    if (!unlocked || isNavigating) return;
                                    await onTapLevel(level.screen);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                        _Avatar(position: avatarPos),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: _BottomPracticeCard(),
          ),
        ],
      ),
    );
  }
}

class _SimpleTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final String cardTitle;
  final String cardBody;
  final Color accentColor;
  final IconData icon;

  const _SimpleTab({
    required this.title,
    required this.subtitle,
    required this.cardTitle,
    required this.cardBody,
    required this.accentColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF6FBEF),
              Color(0xFFEAF6D6),
            ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.border, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: accentColor),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cardTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cardBody,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1B6EF3),
            Color(0xFF42A5FF),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x221B6EF3),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.local_fire_department_rounded, color: Colors.white),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Target harian: selesaikan 1 level untuk menjaga streak belajar.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatPill({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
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
}

class _Avatar extends StatelessWidget {
  final Offset position;

  const _Avatar({required this.position});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - 24,
      top: position.dy - 92,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22FFC800),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.person_rounded,
          color: Colors.white,
        ),
      ).animate().scale(duration: 350.ms),
    );
  }
}

class _BottomPracticeCard extends StatelessWidget {
  const _BottomPracticeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF102312),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: const [
          Icon(
            Icons.local_fire_department_rounded,
            color: AppColors.secondary,
            size: 30,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Buka tab Latihan untuk review cepat setelah menyelesaikan jalur utama.',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MapBackground extends StatefulWidget {
  const MapBackground({super.key});

  @override
  State<MapBackground> createState() => _MapBackgroundState();
}

class _MapBackgroundState extends State<MapBackground> {
  double cloudOffset = 0;

  @override
  void initState() {
    super.initState();
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 50));
      if (!mounted) return false;
      setState(() {
        cloudOffset += 1;
      });
      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFCEEEFF),
                Color(0xFFF2FBE8),
              ],
            ),
          ),
        ),
        Positioned(
          top: 80,
          left: cloudOffset % width,
          child: _cloud(84),
        ),
        Positioned(
          top: 168,
          left: (cloudOffset + 160) % width,
          child: _cloud(68),
        ),
        Positioned(
          top: 132,
          right: 28,
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFFFE27A),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: CustomPaint(
            size: const Size(double.infinity, 240),
            painter: MountainPainter(),
          ),
        ),
      ],
    );
  }

  Widget _cloud(double width) {
    return Container(
      width: width,
      height: width * 0.45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(40),
      ),
    );
  }
}

class MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hillPaint = Paint()..color = const Color(0xFF8FD65A);
    final hillPaintDark = Paint()..color = const Color(0xFF6EC73B);

    final backHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.15, size.height * 0.45)
      ..lineTo(size.width * 0.4, size.height)
      ..lineTo(size.width * 0.65, size.height * 0.55)
      ..lineTo(size.width, size.height)
      ..close();

    final frontHill = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.18, size.height * 0.7)
      ..lineTo(size.width * 0.36, size.height)
      ..lineTo(size.width * 0.58, size.height * 0.62)
      ..lineTo(size.width * 0.84, size.height)
      ..lineTo(size.width, size.height * 0.76)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(backHill, hillPaint);
    canvas.drawPath(frontHill, hillPaintDark);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
