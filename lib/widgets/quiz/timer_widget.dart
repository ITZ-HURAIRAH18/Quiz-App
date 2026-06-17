import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class TimerWidget extends StatefulWidget {
  final int totalSeconds;
  final VoidCallback? onTimeUp;
  final bool autoStart;
  final bool showProgress;

  const TimerWidget({
    super.key,
    required this.totalSeconds,
    this.onTimeUp,
    this.autoStart = true,
    this.showProgress = true,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget>
    with SingleTickerProviderStateMixin {
  late int _remainingSeconds;
  late Timer _timer;
  late AnimationController _pulseController;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.totalSeconds;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    if (widget.autoStart) {
      start();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void start() {
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remainingSeconds--;
      });
      if (_remainingSeconds <= 0) {
        _timer.cancel();
        _isRunning = false;
        widget.onTimeUp?.call();
      }
      if (_remainingSeconds <= 10 && _remainingSeconds > 0) {
        if (!_pulseController.isAnimating) {
          _pulseController.repeat(reverse: true);
        }
      } else {
        if (_pulseController.isAnimating) {
          _pulseController.stop();
          _pulseController.reset();
        }
      }
    });
  }

  void pause() {
    _isRunning = false;
    _timer.cancel();
    if (_pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  void resume() {
    if (!_isRunning && _remainingSeconds > 0) {
      start();
    }
  }

  void reset() {
    _timer.cancel();
    if (_pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
    setState(() {
      _remainingSeconds = widget.totalSeconds;
      _isRunning = false;
    });
  }

  double get _progress {
    if (widget.totalSeconds <= 0) return 1.0;
    return _remainingSeconds / widget.totalSeconds;
  }

  String get _timeText {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Color get _timerColor {
    if (_remainingSeconds <= 10) return AppColors.error;
    if (_remainingSeconds <= 30) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final display = AnimatedBuilder(
      animation: _pulseController,
      builder: (_, __) {
        final scale = _remainingSeconds <= 10 && _pulseController.isAnimating
            ? (1.0 + _pulseController.value * 0.08)
            : 1.0;

        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _timerColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _timerColor.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 18,
                  color: _timerColor,
                ),
                const SizedBox(width: 6),
                Text(
                  _timeText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _timerColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!widget.showProgress) return display;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        display,
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: _progress, end: _progress),
            duration: const Duration(milliseconds: 300),
            builder: (_, value, __) {
              return LinearProgressIndicator(
                value: value,
                backgroundColor: AppColors.outlineVariant,
                valueColor: AlwaysStoppedAnimation<Color>(_timerColor),
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              );
            },
          ),
        ),
      ],
    );
  }
}


