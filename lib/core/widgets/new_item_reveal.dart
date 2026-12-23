import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'motion_gate.dart';

/// Opens space for a newly added list row, then tints it briefly.
///
/// With [isNew] false the child is shown as is. A new row stays closed while
/// it is hidden (behind the add sheet, say) and opens when it can be seen.
class NewItemReveal extends StatefulWidget {
  final bool isNew;

  /// Called when the reveal starts, so the owner can stop marking it as new.
  final VoidCallback? onRevealed;
  final BorderRadius borderRadius;
  final Widget child;

  const NewItemReveal({
    super.key,
    required this.isNew,
    this.onRevealed,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    required this.child,
  });

  @override
  State<NewItemReveal> createState() => _NewItemRevealState();
}

class _NewItemRevealState extends State<NewItemReveal>
    with SingleTickerProviderStateMixin, MotionGate<NewItemReveal> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: widget.isNew ? 0 : 1,
  );
  late bool _waiting = widget.isNew;

  late final Animation<double> _open =
      CurvedAnimation(parent: _controller, curve: const Interval(0.06, 0.3, curve: Curves.easeOutCubic));
  late final Animation<double> _tint =
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 1, curve: Curves.easeOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ready = motionReady;
    if (_waiting && ready) {
      _waiting = false;
      widget.onRevealed?.call();
      _controller.forward();
    }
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
      child: widget.child,
      builder: (context, child) {
        final open = _open.value;
        final tint = 1 - _tint.value;
        // Same tree in every state, so the row keeps its own state (a swipe,
        // a press) when the animation ends.
        return ClipRect(
          clipBehavior: open < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: open,
            child: Opacity(
              opacity: open,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: widget.borderRadius,
                  color: AppColors.income.withValues(alpha: 0.18 * tint),
                  border: Border.all(color: AppColors.income.withValues(alpha: tint)),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
