import 'dart:math' as math;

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
  final IconData icon;

  LevelModel({
    required this.title,
    required this.screen,
    required this.icon,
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

  // Satu controller "tak terbatas" buat semua animasi looping di peta
  // (jalur, awan, avatar mengambang) -> lebih ringan daripada beberapa
  // setState/timer terpisah.
  late AnimationController controller;
  bool isNavigating = false;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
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
    double spacing = 170;

    final x = (index % 2 == 0) ? 86.0 : width - 86;
    final y = index * spacing + 110;

    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);

    final levels = [
      LevelModel(
        title: "Kenali Bencana",
        screen: const LessonScreen(),
        icon: Icons.menu_book_rounded,
      ),
      LevelModel(
        title: "Pilah Ancaman",
        screen: const DragDropScreen(),
        icon: Icons.move_down_rounded,
      ),
      LevelModel(
        title: "Cocokkan Dampak",
        screen: const MatchingScreen(),
        icon: Icons.extension_rounded,
      ),
      LevelModel(
        title: "Ambil Keputusan",
        screen: const DecisionScreen(),
        icon: Icons.alt_route_rounded,
      ),
      LevelModel(
        title: "Uji Kesiapsiagaan",
        screen: QuizScreen(),
        icon: Icons.emoji_events_rounded,
      ),
    ];

    final avatarPos = getPosition(
      (game.level - 1).clamp(0, levels.length - 1),
      MediaQuery.of(context).size.width,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFB3E5FC),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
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
                      _roundIconButton(
                        icon: Icons.info_outline_rounded,
                        onTap: () async {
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
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        MapBackground(animationValue: controller.value),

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
                          padding: const EdgeInsets.only(bottom: 140, top: 4),
                          itemCount: levels.length,
                          itemBuilder: (context, index) {
                            final isLeft = index % 2 == 0;
                            final unlocked = index < game.level;
                            final isCurrent = index == game.level - 1;

                            Widget bubble = LevelBubble(
                              title: levels[index].title,
                              icon: levels[index].icon,
                              stepNumber: index + 1,
                              unlocked: unlocked,
                              isCurrent: isCurrent,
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
                            );

                            // Lencana lucu yang "berdenyut" hanya untuk
                            // level yang sedang aktif, biar anak langsung
                            // tahu ke mana harus tap.
                            if (isCurrent) {
                              bubble = bubble
                                  .animate(onPlay: (c) => c.repeat(reverse: true))
                                  .scale(
                                    begin: const Offset(1, 1),
                                    end: const Offset(1.06, 1.06),
                                    duration: 700.ms,
                                    curve: Curves.easeInOut,
                                  );
                            }

                            return Padding(
                              padding: EdgeInsets.only(
                                top: index == 0 ? 28 : 50,
                                left: isLeft ? 18 : 0,
                                right: isLeft ? 0 : 18,
                              ),
                              child: Align(
                                alignment: isLeft
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: bubble,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelChip(int level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF4CAF50), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('⛰️', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            'Tahap $level',
            style: const TextStyle(
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: const Color(0xFF1565C0)),
        onPressed: onTap,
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
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      left: position.dx - 28,
      top: position.dy - 28,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.orange.shade400,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.hiking_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    )
        // Avatar "mengambang" pelan-pelan biar terasa hidup,
        // bukan nempel kaku di peta.
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: -10, duration: 900.ms, curve: Curves.easeInOut);
  }
}

/// =======================
/// BACKGROUND
/// =======================
class MapBackground extends StatelessWidget {
  final double animationValue; // 0..1, looping

  const MapBackground({super.key, required this.animationValue});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cloudOffset = animationValue * (width + 160) - 80;

        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF81D4FA),
                    Color(0xFFE1F5FE),
                  ],
                ),
              ),
            ),

            // Matahari kecil biar suasana ceria
            Positioned(
              top: 24,
              right: 28,
              child: _Sun(),
            ),

            _cloud(top: 70, left: cloudOffset, scale: 1.0),
            _cloud(top: 160, left: (cloudOffset + width * 0.55) % (width + 160) - 80, scale: 0.7),
            _cloud(top: 40, left: (cloudOffset + width * 0.85) % (width + 160) - 80, scale: 0.55),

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
      },
    );
  }

  Widget _cloud({required double top, required double left, double scale = 1.0}) {
    return Positioned(
      top: top,
      left: left,
      child: Transform.scale(
        scale: scale,
        child: _CloudShape(),
      ),
    );
  }
}

class _Sun extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Colors.yellow.shade200, Colors.orange.shade300],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(
          begin: const Offset(1, 1),
          end: const Offset(1.08, 1.08),
          duration: 1800.ms,
        );
  }
}

/// Bentuk awan dari beberapa lingkaran bertumpuk, lebih "lucu"
/// dibanding kotak putih dengan sudut membulat.
class _CloudShape extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 46,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 12,
            child: _puff(40),
          ),
          Positioned(
            left: 22,
            top: 0,
            child: _puff(46),
          ),
          Positioned(
            left: 50,
            top: 10,
            child: _puff(36),
          ),
        ],
      ),
    );
  }

  Widget _puff(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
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
    // Lapisan gunung jauh (lebih terang) buat efek kedalaman
    final farPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.green.shade200, Colors.green.shade300],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final farPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.15, size.height * 0.55)
      ..lineTo(size.width * 0.35, size.height * 0.85)
      ..lineTo(size.width * 0.55, size.height * 0.45)
      ..lineTo(size.width * 0.75, size.height * 0.8)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(farPath, farPaint);

    // Lapisan gunung depan (lebih gelap, dengan "puncak salju" kecil)
    final nearPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.green.shade500, Colors.green.shade700],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final nearPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * 0.2, size.height * 0.45)
      ..lineTo(size.width * 0.4, size.height)
      ..lineTo(size.width * 0.6, size.height * 0.55)
      ..lineTo(size.width * 0.8, size.height)
      ..lineTo(size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(nearPath, nearPaint);

    // Puncak kecil bersalju biar lebih playful
    final snowPaint = Paint()..color = Colors.white.withOpacity(0.9);
    _drawSnowCap(canvas, snowPaint, Offset(size.width * 0.2, size.height * 0.45), 14);
    _drawSnowCap(canvas, snowPaint, Offset(size.width * 0.6, size.height * 0.55), 11);

    // Rerumputan kecil di kaki gunung
    final grassPaint = Paint()
      ..color = Colors.green.shade800
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rnd = math.Random(7);
    for (double x = 4; x < size.width; x += 18) {
      final h = 6 + rnd.nextInt(6);
      canvas.drawLine(
        Offset(x, size.height - 2),
        Offset(x - 3, size.height - 2 - h),
        grassPaint,
      );
    }
  }

  void _drawSnowCap(Canvas canvas, Paint paint, Offset peak, double w) {
    final path = Path()
      ..moveTo(peak.dx, peak.dy)
      ..lineTo(peak.dx - w, peak.dy + w * 0.9)
      ..lineTo(peak.dx - w * 0.3, peak.dy + w * 0.5)
      ..lineTo(peak.dx, peak.dy + w * 0.95)
      ..lineTo(peak.dx + w * 0.3, peak.dy + w * 0.5)
      ..lineTo(peak.dx + w, peak.dy + w * 0.9)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
