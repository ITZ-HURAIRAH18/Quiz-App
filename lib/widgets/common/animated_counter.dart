import 'package:flutter/material.dart';

class AnimatedCounter extends StatefulWidget {
  final num value;
  final TextStyle? style;
  final Duration duration;
  final String? prefix;
  final String? suffix;
  final Curve curve;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 800),
    this.prefix,
    this.suffix,
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  num _displayValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _animation.addListener(_updateValue);
    _startAnimation();
  }

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.reset();
      _startAnimation();
    }
  }

  void _startAnimation() {
    _displayValue = 0;
    _controller.forward();
  }

  void _updateValue() {
    setState(() {
      _displayValue =
          (widget.value * _animation.value).round().clamp(0, widget.value.toInt());
    });
  }

  @override
  void dispose() {
    _animation.removeListener(_updateValue);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${widget.prefix ?? ''}${_formatValue(_displayValue)}${widget.suffix ?? ''}',
      style: widget.style,
    );
  }

  String _formatValue(num val) {
    if (val >= 1000000) {
      return '${(val / 1000000).toStringAsFixed(1)}M';
    }
    if (val >= 1000) {
      return '${(val / 1000).toStringAsFixed(1)}K';
    }
    if (val is double && val != val.roundToDouble()) {
      return val.toStringAsFixed(1);
    }
    return val.toString();
  }
}

extension CurvesEaseOutCubic on Curve {
  static const easeOutCubic = Cubic(0.33, 1.0, 0.68, 1.0);
}
