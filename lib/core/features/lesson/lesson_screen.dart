import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:petualangansiagabumi/core/presentation/widgets/audio_narration_button.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/kid_ui.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/lesson_card.dart';
import 'package:petualangansiagabumi/core/presentation/widgets/xp_popup.dart';
import 'package:petualangansiagabumi/core/utils/audio_controller.dart';
import 'package:petualangansiagabumi/core/utils/game_provider.dart';
import 'package:petualangansiagabumi/core/utils/providers.dart';

import 'drag_drop_screen.dart';
import 'ppt_screen.dart';
import 'video_screen.dart';

class _Lesson {
  final String title;
  final IconData icon;
  final Color color;
  final String content;

  const _Lesson(this.title, this.icon, this.color, this.content);
}

/// Data materi Pos 1 (judul dipakai sebagai kunci progres yang tersimpan).
const List<_Lesson> lessons = [
  _Lesson('Apa itu Bencana?', Icons.warning_rounded, Color(0xFFFF7043),
      'Bencana adalah kejadian yang berbahaya bagi manusia dan lingkungan.'),
  _Lesson('Jenis Bencana', Icons.public_rounded, Color(0xFF29B6F6),
      'Ada beberapa jenis bencana seperti banjir, gempa, longsor.'),
  _Lesson('Mitigasi', Icons.shield_rounded, Color(0xFF66BB6A),
      'Mitigasi adalah cara mengurangi dampak bencana.'),
  _Lesson('Evakuasi', Icons.directions_run_rounded, Color(0xFFAB47BC),
      'Evakuasi adalah cara menyelamatkan diri saat bencana.'),
];

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  String? animatingCard;
  bool showXp = false;
  bool _busy = false;

  Future<void> playSound(SoundEffect effect) {
    return ref.read(audioControllerProvider).playEffect(effect);
  }

  Future<void> _onCardTap(int index) async {
    if (_busy) return;
    _busy = true;
    final item = lessons[index];
    try {
      unawaited(playSound(SoundEffect.click));
      final opened = ref.read(gameProvider).openedCards.contains(item.title);
      if (opened) {
        await _showDetail(index);
        return;
      }

      setState(() {
        animatingCard = item.title;
        showXp = true;
      });
      ref.read(gameProvider.notifier).openCard(item.title);
      unawaited(playSound(SoundEffect.correct));

      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() {
        showXp = false;
        animatingCard = null;
      });
      await _showDetail(index);
    } finally {
      _busy = false;
    }
  }

  Future<void> _open(Widget screen) async {
    unawaited(playSound(SoundEffect.click));
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final done = lessons.where((l) => game.openedCards.contains(l.title)).length;
    final allDone = done == lessons.length;

    return PosScaffold(
      title: 'Pos 1 · Kenali Bencana',
      subtitle: 'Ketuk setiap kartu untuk membaca materi',
      color: PosColors.pos1,
      hearts: game.hearts,
      xp: game.xp,
      progress: done / lessons.length,
      progressLabel: '$done dari ${lessons.length} materi sudah dibaca',
      overlays: [if (showXp) const XpPopup(xp: 5)],
      body: ListView(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        children: [
          for (int i = 0; i < lessons.length; i++)
            LessonCard(
              key: ValueKey(lessons[i].title),
              title: lessons[i].title,
              icon: lessons[i].icon,
              color: lessons[i].color,
              opened: game.openedCards.contains(lessons[i].title),
              isAnimating: animatingCard == lessons[i].title,
              onTap: () => _onCardTap(i),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Text(
              'Belajar lebih seru',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF37474F)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _MediaTile(
                  label: 'Materi PPT',
                  icon: Icons.slideshow_rounded,
                  colors: const [Color(0xFF7E57C2), Color(0xFF5E35B1)],
                  onTap: () => _open(const PPTScreen()),
                ),
                const SizedBox(width: 12),
                _MediaTile(
                  label: 'Video',
                  icon: Icons.play_circle_fill_rounded,
                  colors: const [Color(0xFFEF5350), Color(0xFFD32F2F)],
                  onTap: () => _open(const VideoScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: KidButton(
        label: allDone ? 'Lanjut ke Pos 2: Pilah Ancaman' : 'Baca semua materi dulu',
        icon: allDone ? Icons.arrow_forward_rounded : Icons.lock_rounded,
        color: const Color(0xFF43A047),
        onPressed: allDone
            ? () {
                unawaited(playSound(SoundEffect.click));
                ref.read(gameProvider.notifier).completeLevel(1);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DragDropScreen()));
              }
            : null,
      ),
    );
  }

  Future<void> _showDetail(int index) {
    final item = lessons[index];
    return showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: item.color, borderRadius: BorderRadius.circular(14)),
                      child: Icon(item.icon, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                    ),
                    AudioNarrationButton(
                      assetPath: 'assets/sounds/narasi/lesson_${index + 1}.m4a',
                      tooltip: 'Dengarkan materi',
                      autoPlay: true,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: PosColors.light(item.color),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(item.content, style: const TextStyle(fontSize: 17.5, height: 1.5)),
                ),
                const SizedBox(height: 16),
                KidButton(
                  label: 'Saya sudah paham',
                  icon: Icons.thumb_up_alt_rounded,
                  color: item.color,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MediaTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _MediaTile({required this.label, required this.icon, required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            height: 86,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: colors.first.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 34),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
