import 'package:flutter/material.dart';

/// Tombol level di peta, didesain seperti "pulau kecil" yang bisa
/// ditap anak-anak — bentuknya bulat besar dengan ikon, nomor langkah,
/// dan badge bintang kalau sudah pernah dikerjakan.
class LevelBubble extends StatelessWidget {
  final String title;
  final IconData icon;
  final int stepNumber;
  final bool unlocked;
  final bool isCurrent;
  final VoidCallback onTap;

  const LevelBubble({
    super.key,
    required this.title,
    required this.icon,
    required this.stepNumber,
    required this.unlocked,
    required this.onTap,
    this.isCurrent = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color bubbleColor = unlocked
        ? (isCurrent ? const Color(0xFFFFB300) : const Color(0xFF42A5F5))
        : const Color(0xFFBDBDBD);

    final Color labelColor = unlocked
        ? const Color(0xFF263238)
        : const Color(0xFF9E9E9E);

    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Bayangan "dudukan pulau" di bawah bubble
              Container(
                width: 86,
                height: 86,
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
              ),

              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: bubbleColor,
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: bubbleColor.withOpacity(0.5),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: unlocked
                      ? Icon(icon, color: Colors.white, size: 34)
                      : const Icon(Icons.lock_rounded,
                          color: Colors.white, size: 30),
                ),
              ),

              // Badge nomor langkah, pojok kiri atas
              Positioned(
                top: -4,
                left: -4,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: unlocked
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF9E9E9E),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$stepNumber',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: unlocked
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF9E9E9E),
                    ),
                  ),
                ),
              ),

              // Bintang kecil menandakan "sedang main di sini"
              if (isCurrent)
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFC107),
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 6),

          // Label judul level, dibungkus pil putih biar terbaca
          // di atas background peta yang ramai.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
