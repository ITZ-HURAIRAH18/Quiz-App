import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final bool trigger;
  final Duration duration;
  final int particleCount;
  final List<Color>? colors;

  const ConfettiOverlay({
    super.key,
    required this.child,
    this.trigger = false,
    this.duration = const Duration(seconds: 3),
    this.particleCount = 40,
    this.colors,
  });

  static Future<void> show(BuildContext context, {Duration? duration}) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (_) => PopScope(
        canPop: false,
        child: _ConfettiDialog(duration: duration ?? const Duration(seconds: 3)),
      ),
    );
  }

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _particles = _generateParticles();

    if (widget.trigger) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _particles = _generateParticles();
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_ConfettiParticle> _generateParticles() {
    final colors = widget.colors ??
        [
          AppColors.primary,
          AppColors.gold,
          AppColors.info,
          AppColors.warning,
          AppColors.error,
          AppColors.successLight,
          const Color(0xFF8B5CF6),
          const Color(0xFFEC4899),
        ];

    return List.generate(widget.particleCount, (i) {
      return _ConfettiParticle(
        x: _random.nextDouble(),
        y: -0.1 - _random.nextDouble() * 0.3,
        speed: 0.008 + _random.nextDouble() * 0.012,
        wobble: _random.nextDouble() * 2 * pi,
        wobbleSpeed: 0.02 + _random.nextDouble() * 0.03,
        wobbleAmount: 20 + _random.nextDouble() * 40,
        size: 6 + _random.nextDouble() * 8,
        rotation: _random.nextDouble() * 2 * pi,
        rotationSpeed: 0.03 + _random.nextDouble() * 0.04,
        color: colors[i % colors.length],
        shape: _random.nextInt(3),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.trigger)
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              return CustomPaint(
                size: Size.infinite,
                painter: _ConfettiPainter(
                  particles: _particles,
                  progress: _controller.value,
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ConfettiDialog extends StatefulWidget {
  final Duration duration;

  const _ConfettiDialog({required this.duration});

  @override
  State<_ConfettiDialog> createState() => _ConfettiDialogState();
}

class _ConfettiDialogState extends State<_ConfettiDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward();
    _particles = _generateParticles();

    Future.delayed(widget.duration + const Duration(milliseconds: 500), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_ConfettiParticle> _generateParticles() {
    final colors = [
      AppColors.primary,
      AppColors.gold,
      AppColors.info,
      AppColors.warning,
      AppColors.error,
      AppColors.successLight,
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];

    return List.generate(60, (i) {
      return _ConfettiParticle(
        x: _random.nextDouble(),
        y: -0.1 - _random.nextDouble() * 0.3,
        speed: 0.008 + _random.nextDouble() * 0.012,
        wobble: _random.nextDouble() * 2 * pi,
        wobbleSpeed: 0.02 + _random.nextDouble() * 0.03,
        wobbleAmount: 20 + _random.nextDouble() * 40,
        size: 6 + _random.nextDouble() * 8,
        rotation: _random.nextDouble() * 2 * pi,
        rotationSpeed: 0.03 + _random.nextDouble() * 0.04,
        color: colors[i % colors.length],
        shape: _random.nextInt(3),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 48,
                      color: AppColors.gold,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Congratulations!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You earned a new achievement!',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _ConfettiPainter(
                    particles: _particles,
                    progress: _controller.value,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  final double x;
  final double y;
  final double speed;
  final double wobble;
  final double wobbleSpeed;
  final double wobbleAmount;
  final double size;
  final double rotation;
  final double rotationSpeed;
  final Color color;
  final int shape;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.speed,
    required this.wobble,
    required this.wobbleSpeed,
    required this.wobbleAmount,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.shape,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final currentX = p.x * size.width +
          sin(p.wobble + p.wobbleSpeed * progress * 100) * p.wobbleAmount;
      final currentY = (p.y + p.speed * progress * 100) * size.height;
      final currentRotation = p.rotation + p.rotationSpeed * progress * 100;

      if (currentY > size.height + 20) continue;

      canvas.save();
      canvas.translate(currentX, currentY);
      canvas.rotate(currentRotation);

      final paint = Paint()..color = p.color;

      if (p.shape == 0) {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          paint,
        );
      } else if (p.shape == 1) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        final path = Path()
          ..moveTo(0, -p.size / 2)
          ..lineTo(p.size / 2, p.size / 2)
          ..lineTo(-p.size / 2, p.size / 2)
          ..close();
        canvas.drawPath(path, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
