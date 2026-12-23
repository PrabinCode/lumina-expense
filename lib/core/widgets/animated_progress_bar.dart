import 'package:flutter/material.dart';

import 'motion_gate.dart';

/// A determinate [LinearProgressIndicator] that glides to its new value and
/// colour instead of jumping.
///
/// The first value is shown as is. A change that happens while the bar is
/// hidden plays once it is visible. In lists, give it a key tied to the item,
/// so that a bar never animates from another item's value.
class AnimatedProgressBar extends StatefulWidget {
  final double value;
  final Color color;
  final Color backgroundColor;
  final double minHeight;
  final Duration duration;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.backgroundColor,
    this.minHeight = 8,
    this.duration = const Duration(milliseconds: 750),
  });

  @override
  State<AnimatedProgressBar> createState() => _AnimatedProgressBarState();
}

class _AnimatedProgressBarState extends State<AnimatedProgressBar>
    with SingleTickerProviderStateMixin, MotionGate<AnimatedProgressBar> {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration, value: 1);
  // Starts slightly late so a closing sheet is out of the way.
  late final Animation<double> _progress =
      CurvedAnimation(parent: _controller, curve: const Interval(0.12, 1, curve: Curves.easeOutCubic));

  late double _fromValue = widget.value;
  late double _toValue = widget.value;
  late Color _fromColor = widget.color;
  late Color _toColor = widget.color;

  double get _currentValue => _fromValue + (_toValue - _fromValue) * _progress.value;
  Color get _currentColor => Color.lerp(_fromColor, _toColor, _progress.value)!;

  void _sync() {
    // Always read the gate, so this state is told when it opens.
    final ready = motionReady;
    if (widget.value == _toValue && widget.color == _toColor) return;
    if (!ready) return;
    _fromValue = _currentValue;
    _fromColor = _currentColor;
    _toValue = widget.value;
    _toColor = widget.color;
    _controller.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AnimatedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => LinearProgressIndicator(
        value: _currentValue,
        minHeight: widget.minHeight,
        backgroundColor: widget.backgroundColor,
        valueColor: AlwaysStoppedAnimation<Color>(_currentColor),
      ),
    );
  }
}
