import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:petualangansiagabumi/core/constants/app_colors.dart';

class LevelBubble extends StatelessWidget {
  final String title;
  final bool unlocked;
  final bool isCurrent;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const LevelBubble({
    super.key,
    required this.title,
    required this.unlocked,
    required this.isCurrent,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color topColor = unlocked ? AppColors.primary : AppColors.grey;
    final Color bottomColor =
        unlocked ? AppColors.primaryDark : const Color(0xFF98A28E);

    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: const Offset(0, 8),
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: bottomColor,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: isCurrent ? 108 : 102,
                height: isCurrent ? 108 : 102,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      unlocked
                          ? const Color(0xFF7BEA1F)
                          : const Color(0xFFD3DACB),
                      topColor,
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: unlocked
                          ? const Color(0x4058CC02)
                          : const Color(0x1A000000),
                      blurRadius: 14,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  unlocked ? icon : Icons.lock_rounded,
                  color: Colors.white,
                  size: 38,
                ),
              ),
              if (isCurrent)
                Positioned(
                  right: 4,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33FFC800),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Text(
                      'MAIN',
                      style: TextStyle(
                        color: Color(0xFF7A5600),
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
            ],
          )
              .animate()
              .scale(duration: 400.ms)
              .then(delay: 100.ms)
              .shimmer(
                duration: 1200.ms,
                color: unlocked && isCurrent
                    ? Colors.white.withOpacity(0.25)
                    : Colors.transparent,
              ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(unlocked ? 0.95 : 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.border,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
