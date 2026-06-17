import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final bool safeArea;

  const GradientBackground({
    super.key,
    required this.child,
    this.colors,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
    this.safeArea = true,
  });

  static List<Color> get splashColors => [
        AppColors.secondary,
        const Color(0xFF1A2A4A),
        AppColors.secondary,
      ];

  static List<Color> get authColors => [
        AppColors.background,
        AppColors.surfaceVariant,
      ];

  static List<Color> get quizColors => [
        AppColors.secondary,
        AppColors.secondaryLight,
      ];

  static List<Color> get resultColors => [
        AppColors.primaryContainer,
        AppColors.background,
      ];

  static List<Color> get profileColors => [
        AppColors.secondary,
        const Color(0xFF1E293B),
      ];

  @override
  Widget build(BuildContext context) {
    final gradient = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ??
              [
                AppColors.background,
                AppColors.surfaceVariant,
              ],
          begin: begin,
          end: end,
        ),
      ),
      child: child,
    );

    if (safeArea) {
      return SafeArea(child: gradient);
    }
    return gradient;
  }
}
