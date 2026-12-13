import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Bursts confetti over [child] when [active] turns true: the moment the
/// last habit of the day is ticked off, not when an already finished day is
/// opened. Skipped when the system asks for reduced motion.
class Celebration extends StatefulWidget {
  const new({required this.active, required this.colors, required this.child, super.key});

  final bool active;
  final List<Color> colors;
  final Widget child;

  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  var _pieces = const <_Piece>[];

  @override
  void didUpdateWidget(Celebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !MediaQuery.disableAnimationsOf(context)) {
      final random = math.Random();
      _pieces = List.generate(70, (_) => _Piece.random(random, widget.colors));
      _controller.forward(from: 0);
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => _controller.isAnimating
                ? CustomPaint(painter: _ConfettiPainter(_pieces, _controller.value))
                : const SizedBox.shrink(),
          ),
        ),
      ),
    ],
  );
}

final class _Piece {
  const new(this.x, this.vx, this.vy, this.spin, this.size, this.color);

  factory random(math.Random random, List<Color> colors) {
    final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 0.9;
    final speed = 0.9 + random.nextDouble() * 0.8;
    return _Piece(
      0.5 + (random.nextDouble() - 0.5) * 0.3,
      math.cos(angle) * speed * 0.6,
      math.sin(angle) * speed * 1.4,
      (random.nextDouble() - 0.5) * 20,
      6 + random.nextDouble() * 6,
      colors[random.nextInt(colors.length)],
    );
  }

  /// Start x as a share of the width; velocities in screen sizes per second.
  final double x;
  final double vx;
  final double vy;
  final double spin;
  final double size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  const new(this.pieces, this.t);

  static const _gravity = 2.4;
  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = t * 1.6;
    final paint = Paint();
    for (final piece in pieces) {
      final x = (piece.x + piece.vx * seconds) * size.width;
      final y = (0.62 + piece.vy * seconds + _gravity * seconds * seconds / 2) * size.height;
      paint.color = piece.color.withValues(alpha: (1 - t).clamp(0, 1));
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * seconds)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: piece.size, height: piece.size * 0.5),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
