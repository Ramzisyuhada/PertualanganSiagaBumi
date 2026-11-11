import 'package:flutter/material.dart';

/// Kartu materi Pos 1: ikon berwarna, judul, dan status sudah/belum dibaca.
class LessonCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool opened;
  final bool isAnimating;
  final VoidCallback onTap;

  const LessonCard({
    super.key,
    required this.title,
    required this.icon,
    required this.opened,
    required this.onTap,
    required this.isAnimating,
    this.color = const Color(0xFFFF8A65),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isAnimating ? 1.04 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Material(
          color: opened ? const Color(0xFFE8F5E9) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          elevation: isAnimating ? 6 : 2,
          shadowColor: Colors.black26,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: opened || isAnimating ? const Color(0xFF66BB6A) : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
                    child: Icon(icon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(
                          opened ? 'Sudah dibaca' : 'Ketuk untuk membaca',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: opened ? const Color(0xFF2E7D32) : const Color(0xFF78909C),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    opened ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                    color: opened ? const Color(0xFF43A047) : const Color(0xFFB0BEC5),
                    size: 30,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
