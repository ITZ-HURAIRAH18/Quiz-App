import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final bool showOnlineDot;
  final double borderWidth;
  final Color? borderColor;
  final Color? fallbackColor;
  final Color? onlineDotColor;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 40,
    this.showOnlineDot = false,
    this.borderWidth = 0,
    this.borderColor,
    this.fallbackColor,
    this.onlineDotColor,
  });

  String get _initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name![0].toUpperCase();
  }

  Color _getFallbackColor() {
    if (fallbackColor != null) return fallbackColor!;
    if (name == null || name!.isEmpty) return AppColors.outline;
    final hash = name!.hashCode;
    final colors = [
      AppColors.primary,
      AppColors.info,
      AppColors.warning,
      AppColors.success,
      AppColors.bronze,
      AppColors.gold,
    ];
    return colors[hash.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final avatar = SizedBox(
      width: size,
      height: size,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(size / 2),
              child: CachedNetworkImage(
                imageUrl: imageUrl!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (_, __) => _FallbackAvatar(
                  size: size,
                  initials: _initials,
                  color: _getFallbackColor(),
                ),
                errorWidget: (_, __, ___) => _FallbackAvatar(
                  size: size,
                  initials: _initials,
                  color: _getFallbackColor(),
                ),
              ),
            )
          : _FallbackAvatar(
              size: size,
              initials: _initials,
              color: _getFallbackColor(),
            ),
    );

    if (!showOnlineDot && borderWidth == 0) return avatar;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (borderWidth > 0)
          Container(
            width: size + borderWidth * 2 + 4,
            height: size + borderWidth * 2 + 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: borderColor ?? AppColors.primary,
            ),
            child: Center(child: avatar),
          )
        else
          avatar,
        if (showOnlineDot)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: onlineDotColor ?? AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.background,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  final double size;
  final String initials;
  final Color color;

  const _FallbackAvatar({
    required this.size,
    required this.initials,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnPrimary,
        ),
      ),
    );
  }
}
