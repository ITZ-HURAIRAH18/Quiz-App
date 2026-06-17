import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class BadgeWidget extends StatefulWidget {
  final IconData icon;
  final String name;
  final String? requirement;
  final bool locked;
  final Color? color;
  final double size;
  final bool showAnimation;

  const BadgeWidget({
    super.key,
    required this.icon,
    required this.name,
    this.requirement,
    this.locked = false,
    this.color,
    this.size = 64,
    this.showAnimation = false,
  });

  @override
  State<BadgeWidget> createState() => _BadgeWidgetState();
}

class _BadgeWidgetState extends State<BadgeWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 0.9), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _rotateAnim = Tween<double>(begin: -0.3, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    if (widget.showAnimation && !widget.locked) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(BadgeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.showAnimation &&
        widget.showAnimation &&
        !widget.locked) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.gold;

    final badge = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: widget.locked
              ? (widget.requirement ?? 'Keep playing to unlock this badge')
              : widget.name,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 12,
            color: AppColors.darkTextPrimary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Stack(
            children: [
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.locked
                      ? AppColors.surfaceVariant
                      : color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: widget.size * 0.45,
                  color: widget.locked
                      ? AppColors.textTertiary
                      : color,
                ),
              ),
              if (widget.locked)
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.scrim,
                    ),
                  ),
                ),
              if (!widget.locked)
                Positioned(
                  top: 2,
                  right: 0,
                  child: Icon(
                    Icons.check_circle,
                    size: widget.size * 0.22,
                    color: color,
                  ),
                ),
              if (widget.locked)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Icon(
                    Icons.lock,
                    size: widget.size * 0.2,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          widget.name,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color:
                widget.locked ? AppColors.textTertiary : AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    if (widget.showAnimation && !widget.locked) {
      return AnimatedBuilder(
        animation: _controller,
        builder: (_, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Transform.rotate(
              angle: _rotateAnim.value,
              child: child,
            ),
          );
        },
        child: badge,
      );
    }

    return badge;
  }
}


