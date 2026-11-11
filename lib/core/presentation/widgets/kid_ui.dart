import 'package:flutter/material.dart';

import 'package:petualangansiagabumi/core/presentation/widgets/game_status_bar.dart';

/// Warna khas setiap pos, sama dengan warna gelembung di Peta.
class PosColors {
  static const pos1 = Color(0xFFFF8A65);
  static const pos2 = Color(0xFF26A69A);
  static const pos3 = Color(0xFF9575CD);
  static const pos4 = Color(0xFFEC407A);
  static const pos5 = Color(0xFFFFA000);
  static const background = Color(0xFFF4F7FB);

  static Color dark(Color c) => Color.lerp(c, Colors.black, 0.22)!;
  static Color light(Color c) => Color.lerp(c, Colors.white, 0.85)!;
}

/// Kerangka halaman pos: kepala berwarna (judul, nyawa, XP, kemajuan),
/// isi, dan tombol utama di bawah. Dipakai semua pos agar seragam.
class PosScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Color color;
  final int? hearts;
  final int? xp;
  final double? progress;
  final String? progressLabel;
  final Widget? narration;
  final Widget body;
  final Widget? bottom;
  final List<Widget> overlays;

  const PosScaffold({
    super.key,
    required this.title,
    required this.color,
    required this.body,
    this.subtitle,
    this.hearts,
    this.xp,
    this.progress,
    this.progressLabel,
    this.narration,
    this.bottom,
    this.overlays = const [],
  });

  @override
  Widget build(BuildContext context) {
    final dark = PosColors.dark(color);
    return Scaffold(
      backgroundColor: PosColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, dark],
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 12, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Kembali',
                              onPressed: () => Navigator.maybePop(context),
                              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 28),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  if (subtitle != null)
                                    Text(
                                      subtitle!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.9),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (narration != null)
                              DecoratedBox(
                                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                child: IconTheme(
                                  data: IconThemeData(color: dark),
                                  child: narration!,
                                ),
                              ),
                          ],
                        ),
                        if (hearts != null || progress != null) const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hearts != null && xp != null)
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: GameStatusBar(hearts: hearts!, xp: xp!),
                                  ),
                                ),
                              if (progress != null) ...[
                                const SizedBox(height: 10),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: progress!.clamp(0.0, 1.0)),
                                  duration: const Duration(milliseconds: 400),
                                  builder: (context, value, _) => ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: value,
                                      minHeight: 10,
                                      backgroundColor: Colors.white.withValues(alpha: 0.35),
                                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                              if (progressLabel != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  progressLabel!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: body),
              if (bottom != null)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: bottom!,
                  ),
                ),
            ],
          ),
          ...overlays,
        ],
      ),
    );
  }
}

/// Tombol utama besar dan bulat, mudah diketuk anak.
class KidButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  final VoidCallback? onPressed;

  const KidButton({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward_rounded, size: 22),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFE0E0E0),
          disabledForegroundColor: const Color(0xFF9E9E9E),
          elevation: enabled ? 4 : 0,
          shadowColor: color.withValues(alpha: 0.5),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }
}

/// Kartu putih membulat untuk pertanyaan/skenario.
class QuestionCard extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final Color accent;

  const QuestionCard({super.key, required this.text, required this.accent, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PosColors.light(accent), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.35),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

enum AnswerState { idle, correct, wrong, dimmed }

/// Pilihan jawaban dengan huruf (A, B, C, ...) dan warna umpan balik.
class AnswerTile extends StatelessWidget {
  final int index;
  final String text;
  final AnswerState state;
  final Color accent;
  final VoidCallback? onTap;

  const AnswerTile({
    super.key,
    required this.index,
    required this.text,
    required this.state,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color border = const Color(0xFFE0E0E0);
    Color bg = Colors.white;
    Color badge = accent;
    IconData? trailing;
    switch (state) {
      case AnswerState.correct:
        border = const Color(0xFF43A047);
        bg = const Color(0xFFE8F5E9);
        badge = const Color(0xFF43A047);
        trailing = Icons.check_circle_rounded;
      case AnswerState.wrong:
        border = const Color(0xFFE53935);
        bg = const Color(0xFFFFEBEE);
        badge = const Color(0xFFE53935);
        trailing = Icons.cancel_rounded;
      case AnswerState.dimmed:
        badge = const Color(0xFFBDBDBD);
      case AnswerState.idle:
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: border, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: state == AnswerState.dimmed ? const Color(0xFF9E9E9E) : const Color(0xFF263238),
                    ),
                  ),
                ),
                if (trailing != null) Icon(trailing, color: border, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pita umpan balik setelah menjawab.
class FeedbackBanner extends StatelessWidget {
  final bool correct;
  final String message;

  const FeedbackBanner({super.key, required this.correct, required this.message});

  @override
  Widget build(BuildContext context) {
    final color = correct ? const Color(0xFF43A047) : const Color(0xFFE53935);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(correct ? Icons.emoji_emotions_rounded : Icons.lightbulb_rounded, color: color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: PosColors.dark(color), fontWeight: FontWeight.w800, fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }
}
