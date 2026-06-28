import 'package:flutter/material.dart';

/// Ringkasan status permainan yang konsisten di setiap aktivitas.
class GameStatusBar extends StatelessWidget {
  final int hearts;
  final int xp;

  const GameStatusBar({super.key, required this.hearts, required this.xp});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _StatusChip(
          icon: Icons.favorite_rounded,
          label: '$hearts nyawa',
          color: const Color(0xFFD94B4B),
        ),
        _StatusChip(
          icon: Icons.stars_rounded,
          label: '$xp XP',
          color: const Color(0xFFE09218),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
