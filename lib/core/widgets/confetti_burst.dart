import 'dart:math';

import 'package:flutter/material.dart';

/// One short burst of confetti, drawn in code above everything else.
///
/// It ignores touches, removes itself when done, and does nothing when the
/// phone is set to remove animations.
class ConfettiBurst extends StatefulWidget {
  final Offset origin;
  final List<Color> colors;
  final VoidCallback onDone;

  const ConfettiBurst._({required this.origin, required this.colors, required this.onDone});

  /// Fires a burst from the centre of the widget that owns [context].
  static void fireFrom(BuildContext context, {required List<Color> colors}) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final box = context.findRenderObject();
    final overlay = Overlay.maybeOf(context);
    final overlayBox = overlay?.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || overlay == null || overlayBox is! RenderBox) return;

    final origin = box.localToGlobal(box.size.center(Offset.zero), ancestor: overlayBox);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: ConfettiBurst._(
          origin: origin,
          colors: colors,
          onDone: () {
            entry.remove();
            entry.dispose();
          },
        ),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  static const int _count = 28;

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = Random();
    _pieces = List.generate(_count, (i) {
      return _Piece(
        // Spread evenly from left to right, with a little noise.
        velocityX: (i / (_count - 1) - 0.5) * 420 + random.nextDouble() * 60 - 30,
        velocityY: -(260 + random.nextDouble() * 260),
        spin: random.nextDouble() * 14 - 7,
        size: Size(5 + random.nextDouble() * 5, 5 + random.nextDouble() * 7),
        color: widget.colors[i % widget.colors.length],
      );
    });
    _controller.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(painter: _ConfettiPainter(_controller, _pieces, widget.origin)),
        ),
      ),
    );
  }
}

class _Piece {
  final double velocityX;
  final double velocityY;
  final double spin;
  final Size size;
  final Color color;

  const _Piece({
    required this.velocityX,
    required this.velocityY,
    required this.spin,
    required this.size,
    required this.color,
  });
}

class _ConfettiPainter extends CustomPainter {
  static const double _gravity = 720;
  static const double _seconds = 1.4;

  final Animation<double> progress;
  final List<_Piece> pieces;
  final Offset origin;

  _ConfettiPainter(this.progress, this.pieces, this.origin) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value * _seconds;
    final opacity = ((1 - progress.value) / 0.3).clamp(0.0, 1.0);
    final paint = Paint();
    for (final piece in pieces) {
      final drag = (1 - exp(-1.6 * t)) / 1.6; // slows sideways, like paper in air
      canvas
        ..save()
        ..translate(
          origin.dx + piece.velocityX * drag,
          origin.dy + piece.velocityY * t + _gravity * t * t / 2,
        )
        ..rotate(piece.spin * t);
      paint.color = piece.color.withValues(alpha: opacity);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: piece.size.width, height: piece.size.height),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.origin != origin || oldDelegate.pieces != pieces;
}
