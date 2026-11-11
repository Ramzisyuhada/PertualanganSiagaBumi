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
import '../result/certificate_screen.dart';

/// =======================
/// MODEL
/// =======================
class LevelModel {
  final String title;
  final WidgetBuilder builder;
  final IconData icon;
  final Color color;

  const LevelModel({
    required this.title,
    required this.builder,
    required this.icon,
    required this.color,
  });
}

/// Daftar pos dibuat sekali saja (tidak dibuat ulang setiap build).
final List<LevelModel> _levels = [
  LevelModel(
    title: 'Kenali Bencana',
    builder: (_) => const LessonScreen(),
    icon: Icons.menu_book_rounded,
    color: const Color(0xFFFF8A65),
  ),
  LevelModel(
    title: 'Pilah Ancaman',
    builder: (_) => const DragDropScreen(),
    icon: Icons.pan_tool_alt_rounded,
    color: const Color(0xFF26A69A),
  ),
  LevelModel(
    title: 'Cocokkan Dampak',
    builder: (_) => const MatchingScreen(),
    icon: Icons.extension_rounded,
    color: const Color(0xFF9575CD),
  ),
  LevelModel(
    title: 'Ambil Keputusan',
    builder: (_) => const DecisionScreen(),
    icon: Icons.alt_route_rounded,
    color: const Color(0xFFEC407A),
  ),
  LevelModel(
    title: 'Uji Kesiapsiagaan',
    builder: (_) => const QuizScreen(),
    icon: Icons.emoji_events_rounded,
    color: const Color(0xFFFFA000),
  ),
];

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
  // Hanya awan yang bergerak terus, jadi controller ini hanya
  // menggerakkan lapisan langit (dibungkus RepaintBoundary).
  late final AnimationController _cloudController;
  bool _isNavigating = false;

  // Tata letak peta. Satu sumber koordinat untuk jalur, pos, dan avatar.
  static const double _topPadding = 40;
  static const double _spacing = 158;
  static const double _bottomPadding = 190;
  static const List<double> _xFractions = [0.28, 0.72, 0.28, 0.72, 0.5];

  @override
  void initState() {
    super.initState();
    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _cloudController.dispose();
    super.dispose();
  }

  Future<void> _playClick() {
    return ref.read(audioControllerProvider).playEffect(SoundEffect.click);
  }

  /// Titik pusat gelembung pos ke-[index].
  Offset _nodeCenter(int index, double width) {
    final fraction = _xFractions[index % _xFractions.length];
    final double x = (width * fraction).clamp(70.0, math.max(70.0, width - 70.0)).toDouble();
    final y = _topPadding + index * _spacing + LevelBubble.size / 2;
    return Offset(x, y);
  }

  Future<void> _openLevel(LevelModel level) async {
    if (_isNavigating) return;
    _isNavigating = true;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    try {
      await _playClick();
      await ref.read(audioControllerProvider).stopNarration();
      if (!mounted) return;
      await Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (context, _, _) => level.builder(context),
          transitionsBuilder: (_, animation, _, child) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.0).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
                child: child,
              ),
            );
          },
        ),
      );
    } finally {
      _isNavigating = false;
    }
  }

  void _showLockedHint() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Pos ini masih terkunci. Selesaikan pos sebelumnya dulu, ya!'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final currentIndex = (game.level - 1).clamp(0, _levels.length - 1);

    return Scaffold(
      backgroundColor: const Color(0xFF81D4FA),
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              hearts: game.hearts,
              xp: game.xp,
              level: game.level,
              showCertificate: game.level >= _levels.length,
              onCertificate: () async {
                await ref.read(audioControllerProvider).stopNarration();
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CertificateScreen()),
                );
              },
              onInfo: () async {
                await ref.read(audioControllerProvider).stopNarration();
                if (!context.mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                );
              },
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final points = [
                      for (int i = 0; i < _levels.length; i++) _nodeCenter(i, width),
                    ];
                    final contentHeight = math.max(
                      constraints.maxHeight,
                      points.last.dy + LevelBubble.size / 2 + _bottomPadding,
                    );
                    final current = points[currentIndex];
                    final avatarOnRight = current.dx < width / 2;

                    return Stack(
                      children: [
                        // Langit + awan bergerak (satu-satunya bagian yang dianimasikan terus).
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: _Sky(animation: _cloudController),
                          ),
                        ),
                        SingleChildScrollView(
                          child: SizedBox(
                            width: width,
                            height: contentHeight,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Bukit dan rumput di bagian bawah peta.
                                const Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: 220,
                                  child: RepaintBoundary(
                                    child: CustomPaint(painter: _HillsPainter()),
                                  ),
                                ),
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: MapPathPainter(
                                      points: points,
                                      completedSegments: currentIndex,
                                    ),
                                  ),
                                ),
                                for (int i = 0; i < _levels.length; i++)
                                  Positioned(
                                    left: points[i].dx - 62,
                                    top: points[i].dy - LevelBubble.size / 2,
                                    width: 124,
                                    child: _buildBubble(i, game.level),
                                  ),
                                // Maskot berdiri di samping pos yang sedang aktif.
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeInOut,
                                  left: avatarOnRight
                                      ? current.dx + LevelBubble.size / 2 + 6
                                      : current.dx - LevelBubble.size / 2 - 6 - _Avatar.width,
                                  top: current.dy - 62,
                                  child: _Avatar(pointRight: !avatarOnRight),
                                ),
                              ],
                            ),
                          ),
                        ),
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

  Widget _buildBubble(int index, int level) {
    final model = _levels[index];
    final unlocked = index < level;
    final isCurrent = index == (level - 1).clamp(0, _levels.length - 1);
    final isCompleted = index < level - 1;

    Widget bubble = LevelBubble(
      title: model.title,
      icon: model.icon,
      color: model.color,
      stepNumber: index + 1,
      unlocked: unlocked,
      isCurrent: isCurrent,
      isCompleted: isCompleted,
      onTap: () => _openLevel(model),
      onLockedTap: _showLockedHint,
    );

    // Pos aktif "berdenyut" pelan supaya anak tahu harus mengetuk di mana.
    if (isCurrent) {
      bubble = bubble
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1, end: 1.06, duration: 800.ms, curve: Curves.easeInOut);
    }
    return bubble;
  }
}

/// =======================
/// HEADER
/// =======================
class _Header extends StatelessWidget {
  final int hearts;
  final int xp;
  final int level;
  final bool showCertificate;
  final VoidCallback onCertificate;
  final VoidCallback onInfo;

  const _Header({
    required this.hearts,
    required this.xp,
    required this.level,
    required this.showCertificate,
    required this.onCertificate,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, Petualang Cilik!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0D47A1),
                      ),
                    ),
                    Text(
                      'Ketuk pos yang berwarna untuk bermain',
                      style: TextStyle(fontSize: 12, color: Color(0xFF1565C0)),
                    ),
                  ],
                ),
              ),
              const _RoundButton(
                child: AudioNarrationButton(
                  assetPath: 'assets/sounds/narasi/map_welcome.m4a',
                  tooltip: 'Dengarkan petunjuk peta',
                  autoPlay: true,
                ),
              ),
              const SizedBox(width: 6),
              _RoundButton(
                child: IconButton(
                  tooltip: 'Tentang aplikasi',
                  icon: const Icon(Icons.info_outline_rounded, color: Color(0xFF1565C0)),
                  onPressed: onInfo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: GameStatusBar(hearts: hearts, xp: xp),
                ),
              ),
              _Chip(
                icon: Icons.flag_rounded,
                label: 'Tahap $level',
                color: const Color(0xFF2E7D32),
              ),
              if (showCertificate)
                GestureDetector(
                  onTap: onCertificate,
                  child: const _Chip(
                    icon: Icons.workspace_premium_rounded,
                    label: 'Sertifikat',
                    color: Colors.white,
                    background: Color(0xFFFFA000),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final Widget child;

  const _RoundButton({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: child,
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  const _Chip({
    required this.icon,
    required this.label,
    required this.color,
    this.background = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// =======================
/// AVATAR (maskot aplikasi)
/// =======================
class _Avatar extends StatelessWidget {
  static const double width = 64;
  final bool pointRight;

  const _Avatar({required this.pointRight});

  @override
  Widget build(BuildContext context) {
    // Animasi mengambang ada DI DALAM AnimatedPositioned, sehingga
    // Positioned tetap menjadi anak langsung Stack.
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Ayo!',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFFFF7043)),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: ClipOval(
              child: Transform.scale(
                scale: 1.5,
                child: Image.asset('assets/game/Logo.png', cacheWidth: 200, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: -8, duration: 900.ms, curve: Curves.easeInOut);
  }
}

/// =======================
/// LANGIT (matahari tersenyum + awan bergerak)
/// =======================
class _Sky extends StatelessWidget {
  final Animation<double> animation;

  const _Sky({required this.animation});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF81D4FA), Color(0xFFE1F5FE), Color(0xFFDCEDC8)],
                  ),
                ),
              ),
            ),
            const Positioned(top: 18, right: 18, child: _SmilingSun()),
            AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final travel = width + 180;
                double x(double offset) => (animation.value * travel + offset * travel) % travel - 120;
                return Stack(
                  children: [
                    Positioned(top: 110, left: x(0.0), child: const _Cloud(scale: 1.0)),
                    Positioned(top: 300, left: x(0.45), child: const _Cloud(scale: 0.8)),
                    Positioned(top: 480, left: x(0.75), child: const _Cloud(scale: 0.65)),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _SmilingSun extends StatelessWidget {
  const _SmilingSun();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: CustomPaint(painter: _SunPainter()),
    );
  }
}

class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final rayPaint = Paint()
      ..color = const Color(0xFFFFCA28)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * 22,
        c + Offset(math.cos(a), math.sin(a)) * 30,
        rayPaint,
      );
    }
    canvas.drawCircle(c, 19, Paint()..color = const Color(0xFFFFD54F));
    final face = Paint()..color = const Color(0xFF6D4C41);
    canvas.drawCircle(c + const Offset(-6, -4), 2.4, face);
    canvas.drawCircle(c + const Offset(6, -4), 2.4, face);
    canvas.drawArc(
      Rect.fromCenter(center: c + const Offset(0, 2), width: 14, height: 10),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = const Color(0xFF6D4C41)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    final cheek = Paint()..color = const Color(0x66FF8A65);
    canvas.drawCircle(c + const Offset(-11, 3), 3, cheek);
    canvas.drawCircle(c + const Offset(11, 3), 3, cheek);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Cloud extends StatelessWidget {
  final double scale;

  const _Cloud({this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: const SizedBox(
        width: 110,
        height: 52,
        child: CustomPaint(painter: _CloudPainter()),
      ),
    );
  }
}

class _CloudPainter extends CustomPainter {
  const _CloudPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.95);
    canvas.drawCircle(Offset(size.width * 0.25, size.height * 0.62), size.height * 0.36, paint);
    canvas.drawCircle(Offset(size.width * 0.48, size.height * 0.42), size.height * 0.42, paint);
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.6), size.height * 0.34, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.55, size.width * 0.76, size.height * 0.4),
        Radius.circular(size.height * 0.2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// =======================
/// BUKIT, POHON, DAN BUNGA
/// =======================
class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    final far = Path()
      ..moveTo(0, h * 0.45)
      ..quadraticBezierTo(w * 0.25, h * 0.15, w * 0.5, h * 0.42)
      ..quadraticBezierTo(w * 0.75, h * 0.1, w, h * 0.38)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = const Color(0xFFAED581));

    final near = Path()
      ..moveTo(0, h * 0.7)
      ..quadraticBezierTo(w * 0.3, h * 0.45, w * 0.6, h * 0.68)
      ..quadraticBezierTo(w * 0.85, h * 0.52, w, h * 0.62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = const Color(0xFF7CB342));

    // Pohon bulat.
    for (final t in [0.12, 0.42, 0.88]) {
      final base = Offset(w * t, h * 0.72);
      canvas.drawRect(
        Rect.fromCenter(center: base + const Offset(0, -10), width: 8, height: 22),
        Paint()..color = const Color(0xFF8D6E63),
      );
      canvas.drawCircle(base + const Offset(0, -30), 20, Paint()..color = const Color(0xFF558B2F));
      canvas.drawCircle(base + const Offset(-8, -36), 8, Paint()..color = const Color(0x3384C441));
    }

    // Bunga kecil warna-warni.
    final colors = [const Color(0xFFFF8A80), const Color(0xFFFFF176), const Color(0xFFE1BEE7)];
    final rnd = math.Random(3);
    for (int i = 0; i < 14; i++) {
      final p = Offset(rnd.nextDouble() * w, h * (0.82 + rnd.nextDouble() * 0.14));
      final petal = Paint()..color = colors[i % colors.length];
      for (int k = 0; k < 4; k++) {
        final a = k * math.pi / 2;
        canvas.drawCircle(p + Offset(math.cos(a), math.sin(a)) * 3.5, 3, petal);
      }
      canvas.drawCircle(p, 2.2, Paint()..color = const Color(0xFFFFB300));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
