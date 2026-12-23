import 'package:flutter/material.dart';

import 'motion_gate.dart';

/// Mechanical odometer for money values.
///
/// - Digits roll up when [value] rises and down when it falls.
/// - Digits are matched by place (units with units), so gaining or losing a
///   digit, as in 999 to 1,000, stays smooth.
/// - Tabular figures prevent sideways jitter.
/// - Privacy masks and format-only changes swap at once, without rolling.
/// - Screen readers get the whole amount instead of separate digits.
class RollingTicker extends StatefulWidget {
  /// The formatted amount, such as `$1,250.00`.
  final String text;

  /// The number behind [text]. Decides the rolling direction.
  final double value;
  final TextStyle style;
  final Duration duration;

  const RollingTicker({
    super.key,
    required this.text,
    required this.value,
    required this.style,
    this.duration = const Duration(milliseconds: 720),
  });

  @override
  State<RollingTicker> createState() => _RollingTickerState();
}

class _RollingTickerState extends State<RollingTicker>
    with SingleTickerProviderStateMixin, MotionGate<RollingTicker> {
  static final RegExp _digit = RegExp(r'\d');

  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.duration, value: 1);

  late String _text = widget.text;
  late double _value = widget.value;
  late String _previousText = widget.text;
  bool _rising = true;

  void _sync() {
    // Always read the gate, so this state is told when it opens.
    final ready = motionReady;
    if (widget.text == _text && widget.value == _value) return;

    final canRoll = widget.value != _value && _digit.hasMatch(widget.text) && _digit.hasMatch(_text);
    if (!canRoll) {
      // Hiding a balance must never wait for an animation.
      _previousText = _text = widget.text;
      _value = widget.value;
      _controller.value = 1;
      return;
    }
    if (!ready) return;

    _previousText = _text;
    _rising = widget.value > _value;
    _text = widget.text;
    _value = widget.value;
    _controller.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(RollingTicker oldWidget) {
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
    final style = widget.style.copyWith(
      fontFeatures: [
        ...?widget.style.fontFeatures,
        const FontFeature.tabularFigures(),
      ],
    );

    return Semantics(
      label: _text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final now = _Amount.parse(_text);
          final before = _controller.isCompleted ? now : _Amount.parse(_previousText);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (now.prefix.isNotEmpty) Text(now.prefix, style: style),
              ..._slots(before, now, style),
              if (now.suffix.isNotEmpty) Text(now.suffix, style: style),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _slots(_Amount before, _Amount now, TextStyle style) {
    String? at(String s, int i) => i >= 0 && i < s.length ? s[i] : null;
    final whole = now.whole.length > before.whole.length ? now.whole.length : before.whole.length;
    final fraction = now.fraction.length > before.fraction.length ? now.fraction.length : before.fraction.length;

    return [
      // Whole part, matched from the decimal point outwards.
      for (int place = whole - 1; place >= 0; place--)
        _slot(
          at(before.whole, before.whole.length - 1 - place),
          at(now.whole, now.whole.length - 1 - place),
          place + fraction,
          style,
        ),
      // Decimal point and cents, matched from the left.
      for (int i = 0; i < fraction; i++)
        _slot(at(before.fraction, i), at(now.fraction, i), fraction - 1 - i, style),
    ];
  }

  Widget _slot(String? before, String? now, int placesFromRight, TextStyle style) {
    if (before == now) return Text(now!, style: style);

    // The smallest digit leads and each larger one follows a moment later.
    final start = 0.1 + (placesFromRight * 0.03).clamp(0.0, 0.3);
    final t = Interval(start, start + 0.6, curve: Curves.easeOutCubic).transform(_controller.value);

    if (before == null || now == null) {
      // A place that appears or goes away: grow or shrink its width.
      final shown = now == null ? 1 - t : t;
      return ClipRect(
        child: Align(
          widthFactor: shown,
          child: Opacity(opacity: shown, child: Text(now ?? before!, style: style)),
        ),
      );
    }

    if (!_digit.hasMatch(before) || !_digit.hasMatch(now)) return Text(now, style: style);

    final direction = _rising ? 1.0 : -1.0;
    return ClipRect(
      child: Stack(
        children: [
          FractionalTranslation(
            translation: Offset(0, direction * (1 - t)),
            child: Text(now, style: style),
          ),
          FractionalTranslation(
            translation: Offset(0, -direction * t),
            child: Text(before, style: style),
          ),
        ],
      ),
    );
  }
}

/// A formatted amount split into the parts that roll and the parts that don't.
class _Amount {
  final String prefix;
  final String whole;

  /// The decimal point and the cents, or empty.
  final String fraction;
  final String suffix;

  const _Amount(this.prefix, this.whole, this.fraction, this.suffix);

  factory _Amount.parse(String text) {
    final first = text.indexOf(_RollingTickerState._digit);
    if (first < 0) return _Amount(text, '', '', '');
    final last = text.lastIndexOf(_RollingTickerState._digit);
    final number = text.substring(first, last + 1);
    // CurrencyFormatter always uses '.' for decimals and ',' for grouping.
    final point = number.lastIndexOf('.');
    return _Amount(
      text.substring(0, first),
      point < 0 ? number : number.substring(0, point),
      point < 0 ? '' : number.substring(point),
      text.substring(last + 1),
    );
  }
}
