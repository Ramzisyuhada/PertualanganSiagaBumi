import 'package:flutter/material.dart';

/// Tombol pos di peta, berbentuk "pulau" bulat besar berwarna cerah
/// supaya mudah dikenali dan diketuk anak-anak.
///
/// - Terkunci: abu-abu dengan gembok.
/// - Sedang aktif: berwarna penuh dengan label "Main di sini!".
/// - Sudah selesai: berwarna dengan lencana bintang emas.
class LevelBubble extends StatelessWidget {
  final String title;
  final IconData icon;
  final int stepNumber;
  final bool unlocked;
  final bool isCurrent;
  final bool isCompleted;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onLockedTap;

  static const double size = 86;

  const LevelBubble({
    super.key,
    required this.title,
    required this.icon,
    required this.stepNumber,
    required this.unlocked,
    required this.onTap,
    this.isCurrent = false,
    this.isCompleted = false,
    this.color = const Color(0xFF42A5F5),
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color main = unlocked ? color : const Color(0xFFB0BEC5);
    final Color light = Color.lerp(main, Colors.white, 0.35)!;
    final Color dark = Color.lerp(main, Colors.black, 0.18)!;

    return Semantics(
      button: true,
      label: unlocked ? title : '$title, terkunci',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: unlocked ? onTap : onLockedTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size + 16,
              height: size + 14,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // Bayangan "pulau" di bawah gelembung.
                  Positioned(
                    bottom: 0,
                    child: Container(
                      width: size,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                  ),
                  // Sisi bawah yang lebih gelap memberi kesan tombol timbul.
                  Positioned(
                    top: 6,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: dark),
                    ),
                  ),
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.3, -0.4),
                        radius: 0.9,
                        colors: [light, main],
                      ),
                      border: Border.all(color: Colors.white, width: 5),
                    ),
                    child: Icon(
                      unlocked ? icon : Icons.lock_rounded,
                      color: Colors.white,
                      size: unlocked ? 38 : 32,
                    ),
                  ),
                  // Nomor pos.
                  Positioned(
                    top: -4,
                    left: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: main, width: 3),
                      ),
                      child: Text(
                        '$stepNumber',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: dark),
                      ),
                    ),
                  ),
                  if (isCompleted)
                    const Positioned(
                      top: -6,
                      right: 0,
                      child: _Badge(icon: Icons.star_rounded, color: Color(0xFFFFC107)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              constraints: const BoxConstraints(maxWidth: 124),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: unlocked ? Colors.white : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: unlocked ? main : const Color(0xFFCFD8DC), width: 2),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? dark : const Color(0xFF90A4AE),
                ),
              ),
            ),
            if (isCurrent) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7043),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Main di sini!',
                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _Badge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
