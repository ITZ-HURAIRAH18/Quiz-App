import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class XpProgressBar extends StatelessWidget {
  final int currentXp;
  final int xpForNextLevel;
  final int level;
  final double height;
  final bool showLevelBadge;

  const XpProgressBar({
    super.key,
    required this.currentXp,
    required this.xpForNextLevel,
    required this.level,
    this.height = 10,
    this.showLevelBadge = true,
  });

  double get _progress {
    if (xpForNextLevel <= 0) return 1.0;
    return (currentXp / xpForNextLevel).clamp(0.0, 1.0);
  }

  int get _remainingXp {
    return (xpForNextLevel - currentXp).clamp(0, xpForNextLevel);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (showLevelBadge)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryLight],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: AppColors.textOnPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Lv.$level',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            Text(
              '$currentXp / $xpForNextLevel XP',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _progress),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(height / 2),
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryLight],
                      ),
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (_remainingXp > 0) ...[
          const SizedBox(height: 4),
          Text(
            '$_remainingXp XP to next level',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
