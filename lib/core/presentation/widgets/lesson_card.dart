import 'package:flutter/material.dart';
import 'package:petualangansiagabumi/core/constants/app_colors.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final IconData icon;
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
  });

  @override
  Widget build(BuildContext context) {
    final Color topColor = opened
        ? AppColors.primaryLight
        : isAnimating
            ? const Color(0xFFEFFFF1)
            : Colors.white;
    final Color borderColor =
        opened || isAnimating ? AppColors.primary : AppColors.border;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isAnimating ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Stack(
            children: [
              Positioned.fill(
                top: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: opened
                        ? AppColors.primaryDark
                        : const Color(0xFFD5DCCB),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: topColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: borderColor,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: opened || isAnimating
                          ? const Color(0x2258CC02)
                          : const Color(0x12000000),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: opened ? AppColors.primary : AppColors.accent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        icon,
                        size: 28,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opened ? 'SELESAI' : 'MISI BELAJAR',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      opened
                          ? Icons.check_circle
                          : Icons.arrow_forward_rounded,
                      color: opened
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                      size: 28,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
