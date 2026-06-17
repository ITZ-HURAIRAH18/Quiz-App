import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'animated_counter.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final num value;
  final String label;
  final Color? iconColor;
  final Color? backgroundColor;
  final TrendDirection? trend;
  final double? trendValue;
  final VoidCallback? onTap;
  final bool animateValue;
  final String? prefix;
  final String? suffix;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor,
    this.backgroundColor,
    this.trend,
    this.trendValue,
    this.onTap,
    this.animateValue = true,
    this.prefix,
    this.suffix,
  });

  Color get _trendColor {
    if (trend == null) return AppColors.textSecondary;
    switch (trend!) {
      case TrendDirection.up:
        return AppColors.success;
      case TrendDirection.down:
        return AppColors.error;
      case TrendDirection.flat:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? AppColors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (iconColor ?? AppColors.primary).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: iconColor ?? AppColors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (trend != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          trend == TrendDirection.up
                              ? Icons.trending_up
                              : (trend == TrendDirection.down
                                  ? Icons.trending_down
                                  : Icons.remove),
                          size: 16,
                          color: _trendColor,
                        ),
                        if (trendValue != null) ...[
                          const SizedBox(width: 2),
                          Text(
                            '${trendValue!.abs().toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _trendColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              animateValue
                  ? AnimatedCounter(
                      value: value,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      prefix: prefix,
                      suffix: suffix,
                    )
                  : Text(
                      '${prefix ?? ''}${_formatValue(value)}${suffix ?? ''}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatValue(num val) {
    if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(1)}M';
    }
    if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(1)}K';
    }
    if (val is double) {
      return val.toStringAsFixed(val == val.roundToDouble() ? 0 : 1);
    }
    return val.toString();
  }
}

enum TrendDirection { up, down, flat }
