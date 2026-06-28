import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:petualangansiagabumi/core/features/lesson/about_screen.dart';
import 'package:petualangansiagabumi/core/features/lesson/decision_screen.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/level_bubble.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/map_path_painter.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/game_status_bar.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';

import '../lesson/lesson_screen.dart';
import '../lesson/drag_drop_screen.dart';
import '../lesson/matching_screen.dart';
import '../quiz/quiz_screen.dart';

/// =======================
/// MODEL
/// =======================
class LevelModel {
  final String title;
  final Widget screen;

  LevelModel({
    required this.title,
    required this.screen,
  });
}

/// =======================
/// MAP SCREEN
/// =======================
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;
  bool isNavigating = false;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    /// 🔥 PRELOAD AUDIO (ANTI LAG)
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  /// 🔊 AUDIO SMOOTH
  Future<void> playClick() async {
    await ref.read(audioControllerProvider).playEffect(SoundEffect.click);
  }

  /// 🎬 NAVIGATION ANIMATION
  void goToScreen(Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.0)
                  .animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              )),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// 📍 POSITION
  Offset getPosition(int index, double width) {
    double spacing = 160;

    final x = (index % 2 == 0) ? 70.0 : width - 70;
    final y = index * spacing + 80;

    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);

    final levels = [
      LevelModel(title: "Kenali bencana", screen: const LessonScreen()),
      LevelModel(title: "Pilah ancaman", screen: const DragDropScreen()),
      LevelModel(title: "Cocokkan dampak", screen: const MatchingScreen()),
      LevelModel(title: "Ambil keputusan", screen: const DecisionScreen()),
      LevelModel(title: "Uji kesiapsiagaan", screen: QuizScreen()),
    ];

    final avatarPos = getPosition(
      (game.level - 1).clamp(0, levels.length - 1),
      MediaQuery.of(context).size.width,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 8,
                children: [
                  GameStatusBar(hearts: game.hearts, xp: game.xp),
                  _levelChip(game.level),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AudioNarrationButton(
                        assetPath: 'assets/sounds/narasi/map_welcome.m4a',
                        tooltip: 'Dengarkan petunjuk peta',
                        autoPlay: true,
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline),
                        onPressed: () async {
                          await ref.read(audioControllerProvider).stopNarration();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            /// MAP
            Expanded(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return Stack(
                    children: [

                      const MapBackground(),

                      Positioned.fill(
                        child: CustomPaint(
                          painter: MapPathPainter(
                            total: levels.length,
                            animationValue: controller.value,
                          ),
                        ),
                      ),

                      /// LEVEL LIST
                      ListView.builder(
                        itemCount: levels.length,
                        itemBuilder: (context, index) {
                          final isLeft = index % 2 == 0;
                          final unlocked = index < game.level;
                          return Padding(
                            padding: EdgeInsets.only(
                              top: index == 0 ? 20 : 60,
                              left: isLeft ? 20 : 0,
                              right: isLeft ? 0 : 20,
                            ),
                            child: Align(
                              alignment: isLeft
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: LevelBubble(
                                title: levels[index].title,
                                unlocked: unlocked,
                                onTap: () async {
                                  if (!unlocked || isNavigating) return;

                                  isNavigating = true;

                                  await playClick();
                                  await ref.read(audioControllerProvider).stopNarration();

                                  await Future.delayed(
                                      const Duration(milliseconds: 120));

                                  goToScreen(levels[index].screen);

                                  isNavigating = false;
                                },
                              ),
                            ),
                          );
                        },
                      ),

                      /// AVATAR
                      _Avatar(position: avatarPos),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelChip(int level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.terrain_rounded, size: 17, color: Colors.green),
          const SizedBox(width: 6),
          Text(
            'Tahap $level',
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// =======================
/// AVATAR
/// =======================
class _Avatar extends StatelessWidget {
  final Offset position;

  const _Avatar({required this.position});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx - 20,
      top: position.dy - 20,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        child: const CircleAvatar(
          radius: 20,
          backgroundColor: Colors.orange,
          child: Icon(Icons.hiking_rounded, color: Colors.white),
        ),
      ).animate().scale(duration: 300.ms),
    );
  }
}

/// =======================
/// BACKGROUND
/// =======================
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
              colors: [
                Color(0xFFB3E5FC),
                Color(0xFFE1F5FE),
              ],
            ),
          ),
        ),

        Positioned(
          top: 80,
          left: cloudOffset % width,
          child: _cloud(),
        ),

        Positioned(
          top: 150,
          left: (cloudOffset + 150) % width,
          child: _cloud(),
        ),

        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: CustomPaint(
            size: const Size(double.infinity, 200),
            painter: MountainPainter(),
          ),
        ),
      ],
    );
  }

  Widget _cloud() {
    return Container(
      width: 80,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
    );
  }
}

/// =======================
/// MOUNTAIN
/// =======================
class MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.green.shade400;

    final path = Path();

    path.moveTo(0, size.height);
    path.lineTo(size.width * 0.2, size.height * 0.5);
    path.lineTo(size.width * 0.4, size.height);
    path.lineTo(size.width * 0.6, size.height * 0.6);
    path.lineTo(size.width * 0.8, size.height);
    path.lineTo(size.width, size.height * 0.7);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
