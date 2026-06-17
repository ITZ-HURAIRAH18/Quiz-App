import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/app_colors.dart';

class AppLoading {
  AppLoading._();

  static Widget shimmer({
    double width = double.infinity,
    double height = 16,
    double borderRadius = 4,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? AppColors.outlineVariant,
      highlightColor: highlightColor ?? AppColors.surfaceVariant,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.outlineVariant,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  static Widget shimmerWidget({
    required Widget child,
    Color? baseColor,
    Color? highlightColor,
  }) {
    return Shimmer.fromColors(
      baseColor: baseColor ?? AppColors.outlineVariant,
      highlightColor: highlightColor ?? AppColors.surfaceVariant,
      child: child,
    );
  }

  static OverlayEntry overlay({String? message}) {
    final entry = OverlayEntry(
      builder: (_) => _FullScreenLoading(message: message),
    );
    return entry;
  }

  static void show(BuildContext context, {String? message}) {
    final entry = overlay(message: message);
    Overlay.of(context).insert(entry);
  }

  static void hide(OverlayEntry entry) {
    entry.remove();
  }

  static Widget button({double size = 20, Color? color}) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(
          color ?? AppColors.textOnPrimary,
        ),
      ),
    );
  }

  static Widget quizSkeleton() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) => _QuizSkeletonItem(),
    );
  }

  static Widget leaderboardSkeleton({int itemCount = 5}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) => _LeaderboardSkeletonItem(rank: index + 1),
    );
  }
}

class _FullScreenLoading extends StatelessWidget {
  final String? message;

  const _FullScreenLoading({this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scrim,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(
                  message!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _QuizSkeletonItem extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Shimmer.fromColors(
            baseColor: AppColors.outlineVariant,
            highlightColor: AppColors.surfaceVariant,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: AppColors.outlineVariant,
                  highlightColor: AppColors.surfaceVariant,
                  child: Container(
                    width: double.infinity,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Shimmer.fromColors(
                  baseColor: AppColors.outlineVariant,
                  highlightColor: AppColors.surfaceVariant,
                  child: Container(
                    width: 140,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Shimmer.fromColors(
            baseColor: AppColors.outlineVariant,
            highlightColor: AppColors.surfaceVariant,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardSkeletonItem extends StatelessWidget {
  final int rank;

  const _LeaderboardSkeletonItem({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Shimmer.fromColors(
            baseColor: AppColors.outlineVariant,
            highlightColor: AppColors.surfaceVariant,
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Shimmer.fromColors(
            baseColor: AppColors.outlineVariant,
            highlightColor: AppColors.surfaceVariant,
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.outlineVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: AppColors.outlineVariant,
                  highlightColor: AppColors.surfaceVariant,
                  child: Container(
                    width: 120,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Shimmer.fromColors(
                  baseColor: AppColors.outlineVariant,
                  highlightColor: AppColors.surfaceVariant,
                  child: Container(
                    width: 80,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Shimmer.fromColors(
            baseColor: AppColors.outlineVariant,
            highlightColor: AppColors.surfaceVariant,
            child: Container(
              width: 50,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
